import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_application_3/core/database/app_database.dart';
import 'package:flutter_application_3/core/database/database_provider.dart';
import 'package:flutter_application_3/core/database/enums.dart';
import 'package:flutter_application_3/features/activities/activities_repository.dart';
import 'package:flutter_application_3/features/dashboard/dashboard_page.dart';
import 'package:flutter_application_3/features/pipeline/data/pipeline_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late LocalPipelineRepository repo;
  late int userId;
  late int jobId;
  late int applicationId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = LocalPipelineRepository(db);

    userId = await db
        .into(db.users)
        .insert(
          UsersCompanion.insert(
            fullName: 'Recruiter',
            email: 'recruiter@test.com',
            passwordHash: 'hash',
          ),
        );
    jobId = await db
        .into(db.jobs)
        .insert(
          JobsCompanion.insert(
            createdBy: userId,
            title: 'Flutter Developer',
            department: 'Engineering',
            workType: WorkType.remote,
            description: 'desc',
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
    applicationId = await db
        .into(db.applications)
        .insert(
          ApplicationsCompanion.insert(jobId: jobId, candidateId: candidateId),
        );
  });

  tearDown(() async {
    await db.close();
  });

  test('moving a candidate changes the stage and logs the change', () async {
    await repo.moveToStage(
      applicationId: applicationId,
      stage: ApplicationStage.interview,
      recruiterId: userId,
    );

    final entries = await repo.watchJobPipeline(jobId).first;
    expect(entries.single.application.stage, ApplicationStage.interview);

    final log = await db.select(db.activities).get();
    expect(log, hasLength(1));
    expect(log.single.type, ActivityType.stageChange);
    expect(log.single.content, 'Applied → Interview');
    expect(log.single.applicationId, applicationId);
  });

  test('moving to the same stage does nothing', () async {
    await repo.moveToStage(
      applicationId: applicationId,
      stage: ApplicationStage.applied,
      recruiterId: userId,
    );

    expect(await db.select(db.activities).get(), isEmpty);
  });

  test(
    'acceptance counts reflect stage changes and month boundaries',
    () async {
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);
      final now = DateTime.now();
      final month = DateTime(now.year, now.month);
      Future<int> accepted(DateTime start) async {
        final provider = dashboardCountsProvider(start);
        final sub = container.listen(provider, (_, _) {});
        try {
          return (await container.read(provider.future)).last;
        } finally {
          sub.close();
        }
      }

      await repo.moveToStage(
        applicationId: applicationId,
        stage: ApplicationStage.hired,
        recruiterId: userId,
      );
      expect(await accepted(month), 1);
      expect(await accepted(DateTime(now.year, now.month - 1)), 0);
      expect(await accepted(DateTime(now.year, now.month + 1)), 0);

      final cleared = Completer<int>();
      final subscription = container.listen(dashboardCountsProvider(month), (
        _,
        next,
      ) {
        final count = next.value?.last;
        if (count == 0 && !cleared.isCompleted) cleared.complete(count);
      });
      addTearDown(subscription.close);
      await repo.moveToStage(
        applicationId: applicationId,
        stage: ApplicationStage.rejected,
        recruiterId: userId,
      );
      expect((await db.select(db.applications).getSingle()).hiredAt, isNull);
      expect(await cleared.future.timeout(const Duration(seconds: 5)), 0);
    },
  );

  test('notes and interviews appear in the candidate timeline', () async {
    final activities = ActivitiesRepository(db);
    final candidate = await db.select(db.candidates).getSingle();
    final time = DateTime(2026, 12, 9, 10);
    await activities.scheduleInterview(
      applicationId: applicationId,
      recruiterId: userId,
      scheduledAt: time,
      mode: InterviewMode.online,
      content: 'Technical interview',
    );
    await activities.addNote(
      applicationId: applicationId,
      recruiterId: userId,
      content: '  Strong Flutter skills  ',
    );
    final timeline = await activities.watch(candidateId: candidate.id).first;
    expect(
      timeline.map((item) => item.activity.type),
      containsAll([ActivityType.interview, ActivityType.note]),
    );
    final interviews = await activities.watch(interviewsFrom: time).first;
    expect(interviews.single.activity.scheduledAt, time);
    expect(interviews.single.job.id, jobId);
    expect(interviews.single.recruiter.id, userId);
    expect(
      timeline
          .singleWhere((item) => item.activity.type == ActivityType.note)
          .activity
          .content,
      'Strong Flutter skills',
    );
  });

  test('the rating can be set and cleared', () async {
    await repo.setRating(applicationId, 4);
    var entries = await repo.watchJobPipeline(jobId).first;
    expect(entries.single.application.rating, 4);

    await repo.setRating(applicationId, null);
    entries = await repo.watchJobPipeline(jobId).first;
    expect(entries.single.application.rating, isNull);
  });

  test('the pipeline lists only the candidates of its own job', () async {
    final otherJob = await db
        .into(db.jobs)
        .insert(
          JobsCompanion.insert(
            createdBy: userId,
            title: 'Designer',
            department: 'Design',
            workType: WorkType.hybrid,
            description: 'desc',
          ),
        );

    expect(await repo.watchJobPipeline(otherJob).first, isEmpty);
    expect(await repo.watchJobPipeline(jobId).first, hasLength(1));
  });
}
