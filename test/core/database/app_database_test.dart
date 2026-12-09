import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_application_3/core/database/app_database.dart';
import 'package:flutter_application_3/core/database/enums.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<({int jobId, int candidateId})> seed() async {
    final userId = await db
        .into(db.users)
        .insert(
          UsersCompanion.insert(
            fullName: 'Recruiter',
            email: 'recruiter@test.com',
            passwordHash: 'hash',
          ),
        );
    final jobId = await db
        .into(db.jobs)
        .insert(
          JobsCompanion.insert(
            createdBy: userId,
            title: 'Flutter Developer',
            department: 'Engineering',
            workType: WorkType.remote,
            description: 'Build mobile apps',
          ),
        );
    final candidateId = await db
        .into(db.candidates)
        .insert(
          CandidatesCompanion.insert(
            fullName: 'Ahmed Ali',
            email: 'ahmed@test.com',
            source: CandidateSource.linkedin,
          ),
        );
    return (jobId: jobId, candidateId: candidateId);
  }

  test('new application starts at the Applied stage', () async {
    final ids = await seed();
    final appId = await db
        .into(db.applications)
        .insert(
          ApplicationsCompanion.insert(
            jobId: ids.jobId,
            candidateId: ids.candidateId,
          ),
        );

    final app = await (db.select(
      db.applications,
    )..where((a) => a.id.equals(appId))).getSingle();

    expect(app.stage, ApplicationStage.applied);
  });

  test('same candidate cannot apply twice to the same job', () async {
    final ids = await seed();
    final companion = ApplicationsCompanion.insert(
      jobId: ids.jobId,
      candidateId: ids.candidateId,
    );
    await db.into(db.applications).insert(companion);

    expect(
      () => db.into(db.applications).insert(companion),
      throwsA(isA<Exception>()),
    );
  });

  test('deleting a job also deletes its applications', () async {
    final ids = await seed();
    await db
        .into(db.applications)
        .insert(
          ApplicationsCompanion.insert(
            jobId: ids.jobId,
            candidateId: ids.candidateId,
          ),
        );

    await (db.delete(db.jobs)..where((j) => j.id.equals(ids.jobId))).go();

    final remaining = await db.select(db.applications).get();
    expect(remaining, isEmpty);
  });

  test(
    'version 1 upgrade keeps candidates and restores known acceptance dates',
    () async {
      await db.close();
      final directory = await Directory.systemTemp.createTemp('ats-migration');
      addTearDown(() async {
        await db.close();
        await directory.delete(recursive: true);
      });
      final file = File('${directory.path}/ats.sqlite');
      db = AppDatabase(NativeDatabase(file));
      final ids = await seed();
      final appId = await db
          .into(db.applications)
          .insert(
            ApplicationsCompanion.insert(
              jobId: ids.jobId,
              candidateId: ids.candidateId,
              stage: const Value(ApplicationStage.hired),
            ),
          );
      final date = DateTime(2026, 12, 3);
      await db
          .into(db.activities)
          .insert(
            ActivitiesCompanion.insert(
              applicationId: appId,
              recruiterId: (await db.select(db.users).getSingle()).id,
              type: ActivityType.stageChange,
              content: 'Offer → Hired',
              createdAt: Value(date),
            ),
          );
      await db.customStatement(
        "UPDATE candidates SET resume_url = 'https://example.com/cv.pdf'",
      );
      await db.customStatement(
        'ALTER TABLE candidates DROP COLUMN current_title',
      );
      await db.customStatement(
        'ALTER TABLE candidates DROP COLUMN resume_file',
      );
      await db.customStatement('ALTER TABLE applications DROP COLUMN hired_at');
      await db.customStatement('PRAGMA user_version = 1');
      await db.close();

      db = AppDatabase(NativeDatabase(file));
      final candidate = await db.select(db.candidates).getSingle();
      expect(candidate.resumeUrl, 'https://example.com/cv.pdf');
      expect(candidate.currentTitle, isNull);
      expect(candidate.resumeFile, isNull);
      expect((await db.select(db.applications).getSingle()).hiredAt, date);
    },
  );
}
