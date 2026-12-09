import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/database/enums.dart';

typedef ActivityEntry = ({
  Activity activity,
  Candidate candidate,
  Job job,
  User recruiter,
  InterviewEvaluation? evaluation,
});

final activitiesRepositoryProvider = Provider<ActivitiesRepository>(
  (ref) => ActivitiesRepository(ref.watch(databaseProvider)),
);

final candidateTimelineProvider = StreamProvider.autoDispose
    .family<List<ActivityEntry>, int>(
      (ref, id) =>
          ref.watch(activitiesRepositoryProvider).watch(candidateId: id),
    );

class ActivitiesRepository {
  ActivitiesRepository(this._db);

  final AppDatabase _db;

  Stream<List<ActivityEntry>> watch({
    int? candidateId,
    DateTime? interviewsFrom,
    DateTime? interviewsBefore,
    int? limit,
  }) {
    final activities = _db.activities;
    final applications = _db.applications;
    final candidates = _db.candidates;
    final jobs = _db.jobs;
    final users = _db.users;
    final evaluations = _db.interviewEvaluations;
    final query = _db.select(activities).join([
      innerJoin(
        applications,
        applications.id.equalsExp(activities.applicationId),
      ),
      innerJoin(candidates, candidates.id.equalsExp(applications.candidateId)),
      innerJoin(jobs, jobs.id.equalsExp(applications.jobId)),
      innerJoin(users, users.id.equalsExp(activities.recruiterId)),
      leftOuterJoin(
        evaluations,
        evaluations.interviewId.equalsExp(activities.id),
      ),
    ]);
    query.where(candidates.archivedAt.isNull() & jobs.archivedAt.isNull());
    if (candidateId != null) query.where(candidates.id.equals(candidateId));
    if (interviewsFrom != null) {
      query.where(
        activities.type.equalsValue(ActivityType.interview) &
            activities.scheduledAt.isBiggerOrEqualValue(interviewsFrom),
      );
    }
    if (interviewsBefore != null) {
      query.where(activities.scheduledAt.isSmallerThanValue(interviewsBefore));
    }
    query.orderBy([
      if (interviewsFrom != null)
        OrderingTerm.asc(activities.scheduledAt)
      else
        OrderingTerm.desc(activities.createdAt),
      OrderingTerm.desc(activities.id),
    ]);
    if (limit != null) query.limit(limit);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          (
            activity: row.readTable(activities),
            candidate: row.readTable(candidates),
            job: row.readTable(jobs),
            recruiter: row.readTable(users),
            evaluation: row.readTableOrNull(evaluations),
          ),
      ],
    );
  }

  Future<void> addNote({
    required int applicationId,
    required int recruiterId,
    required String content,
  }) async {
    if (content.trim().isEmpty) throw ArgumentError('Enter a note.');
    await _db
        .into(_db.activities)
        .insert(
          ActivitiesCompanion.insert(
            applicationId: applicationId,
            recruiterId: recruiterId,
            type: ActivityType.note,
            content: content.trim(),
          ),
        );
  }

  Future<void> scheduleInterview({
    required int applicationId,
    required int recruiterId,
    required DateTime scheduledAt,
    required InterviewMode mode,
    required String content,
    int? reminderMinutes = 60,
  }) async {
    await _db
        .into(_db.activities)
        .insert(
          ActivitiesCompanion.insert(
            applicationId: applicationId,
            recruiterId: recruiterId,
            type: ActivityType.interview,
            content: content.trim(),
            scheduledAt: Value(scheduledAt),
            interviewMode: Value(mode),
            reminderMinutes: Value(reminderMinutes),
          ),
        );
  }

  Future<void> update(
    Activity activity, {
    required String content,
    required DateTime? scheduledAt,
    required InterviewMode mode,
    int? reminderMinutes,
  }) async {
    final isInterview = activity.type == ActivityType.interview;
    if (activity.type == ActivityType.stageChange ||
        (isInterview ? scheduledAt == null : content.trim().isEmpty)) {
      throw ArgumentError('Invalid activity update.');
    }
    await (_db.update(
      _db.activities,
    )..where((row) => row.id.equals(activity.id))).write(
      ActivitiesCompanion(
        content: Value(content.trim()),
        scheduledAt: Value(isInterview ? scheduledAt : null),
        interviewMode: Value(isInterview ? mode : null),
        reminderMinutes: Value(isInterview ? reminderMinutes : null),
      ),
    );
  }

  Future<void> delete(int id) async {
    await (_db.delete(_db.activities)..where((row) => row.id.equals(id))).go();
  }
}
