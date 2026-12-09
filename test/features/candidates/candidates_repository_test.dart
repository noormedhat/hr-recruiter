import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_application_3/core/database/app_database.dart';
import 'package:flutter_application_3/core/database/enums.dart';
import 'package:flutter_application_3/features/candidates/data/candidates_repository.dart';
import 'package:flutter_application_3/features/pipeline/data/pipeline_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late LocalCandidatesRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LocalCandidatesRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> addCandidate(
    String name,
    String email, {
    String skills = '',
    CandidateSource source = CandidateSource.linkedin,
  }) =>
      repo.create(fullName: name, email: email, skills: skills, source: source);

  Future<int> addJob(String title) async {
    final userId = await db
        .into(db.users)
        .insert(
          UsersCompanion.insert(
            fullName: 'Recruiter',
            email: 'r${DateTime.now().microsecondsSinceEpoch}@test.com',
            passwordHash: 'hash',
          ),
        );
    return db
        .into(db.jobs)
        .insert(
          JobsCompanion.insert(
            createdBy: userId,
            title: title,
            department: 'Engineering',
            workType: WorkType.remote,
            description: 'desc',
          ),
        );
  }

  test('normalizeSkills trims and removes empty and duplicate entries', () {
    expect(normalizeSkills(' Flutter , dart,Flutter ,,'), 'Flutter,dart');
    expect(normalizeSkills(''), '');
  });

  test('create stores a lower-case email and cleaned skills', () async {
    final id = await addCandidate(
      '  Ahmed Ali ',
      'Ahmed@Test.com',
      skills: 'Flutter, Dart',
    );

    final candidate = await repo.findById(id);

    expect(candidate!.fullName, 'Ahmed Ali');
    expect(candidate.email, 'ahmed@test.com');
    expect(candidate.skills, 'Flutter,Dart');
    expect(candidate.phone, isNull);
  });

  test('a duplicate email is rejected', () async {
    await addCandidate('Ahmed', 'ahmed@test.com');

    await expectLater(
      addCandidate('Other', 'AHMED@test.com'),
      throwsA(isA<CandidateException>()),
    );
  });

  test('update can keep its own email but not take another one', () async {
    final first = await addCandidate('First', 'first@test.com');
    await addCandidate('Second', 'second@test.com');

    await repo.update(
      first,
      fullName: 'First Renamed',
      email: 'first@test.com',
      skills: '',
      source: CandidateSource.referral,
    );
    expect((await repo.findById(first))!.fullName, 'First Renamed');

    await expectLater(
      repo.update(
        first,
        fullName: 'First',
        email: 'second@test.com',
        skills: '',
        source: CandidateSource.referral,
      ),
      throwsA(isA<CandidateException>()),
    );
  });

  test('search matches the name or a skill', () async {
    await addCandidate('Ahmed Ali', 'a@test.com', skills: 'Flutter, Dart');
    await addCandidate('Sara Hassan', 's@test.com', skills: 'Marketing');

    final byName = await repo.watchCandidates(query: 'sara').first;
    final bySkill = await repo.watchCandidates(query: 'flutter').first;
    final none = await repo.watchCandidates(query: 'python').first;

    expect(byName.single.fullName, 'Sara Hassan');
    expect(bySkill.single.fullName, 'Ahmed Ali');
    expect(none, isEmpty);
  });

  test('the source filter keeps only that source', () async {
    await addCandidate('A', 'a@test.com', source: CandidateSource.linkedin);
    await addCandidate('B', 'b@test.com', source: CandidateSource.referral);

    final result = await repo
        .watchCandidates(source: CandidateSource.referral)
        .first;

    expect(result.single.fullName, 'B');
  });

  test('applying creates an Applied application, once per job', () async {
    final candidateId = await addCandidate('Ahmed', 'a@test.com');
    final jobId = await addJob('Flutter Developer');

    await repo.applyToJob(candidateId: candidateId, jobId: jobId);

    final applications = await repo.watchApplications(candidateId).first;
    expect(applications, hasLength(1));
    expect(applications.single.job.title, 'Flutter Developer');
    expect(applications.single.application.stage, ApplicationStage.applied);

    await expectLater(
      repo.applyToJob(candidateId: candidateId, jobId: jobId),
      throwsA(isA<CandidateException>()),
    );
  });

  test('job and stage filters match the same application', () async {
    final firstJob = await addJob('Engineer');
    final secondJob = await addJob('Designer');
    final candidate = await repo.create(
      fullName: 'Ahmed',
      email: 'ahmed@test.com',
      skills: 'Flutter',
      source: CandidateSource.referral,
      jobId: firstJob,
    );
    await repo.applyToJob(candidateId: candidate, jobId: secondJob);
    final pipeline = LocalPipelineRepository(db);
    final first = (await pipeline.watchJobPipeline(firstJob).first).single;
    final recruiter = (await db.select(db.users).get()).first;
    await pipeline.moveToStage(
      applicationId: first.application.id,
      stage: ApplicationStage.interview,
      recruiterId: recruiter.id,
    );
    expect(
      await repo
          .watchCandidates(jobId: firstJob, stage: ApplicationStage.interview)
          .first,
      hasLength(1),
    );
    expect(
      await repo
          .watchCandidates(jobId: secondJob, stage: ApplicationStage.interview)
          .first,
      isEmpty,
    );
    expect(
      (await pipeline.watchJobPipeline(secondJob).first)
          .single
          .application
          .stage,
      ApplicationStage.applied,
    );
  });

  test('creating for a closed job rolls back candidate creation', () async {
    final job = await addJob('Engineer');
    await (db.update(db.jobs)..where((row) => row.id.equals(job))).write(
      const JobsCompanion(status: Value(JobStatus.closed)),
    );
    await expectLater(
      repo.create(
        fullName: 'Ahmed',
        email: 'ahmed@test.com',
        skills: '',
        source: CandidateSource.referral,
        jobId: job,
      ),
      throwsA(isA<CandidateException>()),
    );
    expect(await repo.watchCandidates().first, isEmpty);
  });
}
