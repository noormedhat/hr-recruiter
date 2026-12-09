import 'package:drift/native.dart';
import 'package:flutter_application_3/core/database/app_database.dart';
import 'package:flutter_application_3/core/database/enums.dart';
import 'package:flutter_application_3/features/jobs/data/jobs_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late LocalJobsRepository repo;
  late int userId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = LocalJobsRepository(db);
    userId = await db.into(db.users).insert(
          UsersCompanion.insert(
            fullName: 'Recruiter',
            email: 'recruiter@test.com',
            passwordHash: 'hash',
          ),
        );
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> createJob(String title) => repo.create(
        createdBy: userId,
        title: title,
        department: 'Engineering',
        workType: WorkType.remote,
        description: 'Build things',
      );

  test('a new job starts open', () async {
    await createJob('Flutter Developer');

    final list = await repo.watchJobs().first;

    expect(list, hasLength(1));
    expect(list.single.job.status, JobStatus.open);
    expect(list.single.applicantsCount, 0);
  });

  test('counts the applicants of each job separately', () async {
    final busyJob = await createJob('Busy job');
    final emptyJob = await createJob('Empty job');

    final candidateId = await db.into(db.candidates).insert(
          CandidatesCompanion.insert(
            fullName: 'Ahmed Ali',
            email: 'ahmed@test.com',
            source: CandidateSource.other,
          ),
        );
    await db.into(db.applications).insert(
          ApplicationsCompanion.insert(
            jobId: busyJob,
            candidateId: candidateId,
          ),
        );

    final list = await repo.watchJobs().first;
    int countOf(int id) =>
        list.firstWhere((item) => item.job.id == id).applicantsCount;

    expect(countOf(busyJob), 1);
    expect(countOf(emptyJob), 0);
  });

  test('closing a job removes it from the open filter', () async {
    final first = await createJob('First');
    await createJob('Second');

    await repo.setStatus(first, JobStatus.closed);

    final open = await repo.watchJobs(status: JobStatus.open).first;
    final closed = await repo.watchJobs(status: JobStatus.closed).first;

    expect(open, hasLength(1));
    expect(open.single.job.title, 'Second');
    expect(closed.single.job.title, 'First');
  });

  test('update changes the job fields', () async {
    final id = await createJob('Old title');

    await repo.update(
      id,
      title: '  New title ',
      department: 'Marketing',
      workType: WorkType.hybrid,
      description: 'New description',
    );

    final job = await repo.findById(id);
    expect(job!.title, 'New title');
    expect(job.department, 'Marketing');
    expect(job.workType, WorkType.hybrid);
  });
}