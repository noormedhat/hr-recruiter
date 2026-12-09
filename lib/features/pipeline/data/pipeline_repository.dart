import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/enums.dart';

class PipelineEntry {
  const PipelineEntry({required this.application, required this.candidate});

  final Application application;
  final Candidate candidate;
}

/// "applied" becomes "Applied". Used for the activity log text.
String stageName(ApplicationStage stage) =>
    '${stage.name[0].toUpperCase()}${stage.name.substring(1)}';

abstract class PipelineRepository {
  Stream<List<PipelineEntry>> watchJobPipeline(int jobId);

  /// Moves an application to [stage] and records the change in the
  /// activity log. Does nothing when the stage is the same.
  Future<void> moveToStage({
    required int applicationId,
    required ApplicationStage stage,
    required int recruiterId,
  });

  Future<void> setRating(int applicationId, int? rating);
}

class LocalPipelineRepository implements PipelineRepository {
  LocalPipelineRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<PipelineEntry>> watchJobPipeline(int jobId) {
    final applications = _db.applications;
    final candidates = _db.candidates;
    final jobs = _db.jobs;

    final query =
        _db.select(applications).join([
            innerJoin(
              candidates,
              candidates.id.equalsExp(applications.candidateId),
            ),
            innerJoin(jobs, jobs.id.equalsExp(applications.jobId)),
          ])
          ..where(
            applications.jobId.equals(jobId) &
                candidates.archivedAt.isNull() &
                jobs.archivedAt.isNull(),
          )
          ..orderBy([
            OrderingTerm.desc(applications.updatedAt),
            OrderingTerm.desc(applications.id),
          ]);

    return query.watch().map(
      (rows) => rows
          .map(
            (row) => PipelineEntry(
              application: row.readTable(applications),
              candidate: row.readTable(candidates),
            ),
          )
          .toList(),
    );
  }

  @override
  Future<void> moveToStage({
    required int applicationId,
    required ApplicationStage stage,
    required int recruiterId,
  }) {
    return _db.transaction(() async {
      final current = await (_db.select(
        _db.applications,
      )..where((a) => a.id.equals(applicationId))).getSingleOrNull();

      if (current == null || current.stage == stage) return;
      final now = DateTime.now();

      await (_db.update(
        _db.applications,
      )..where((a) => a.id.equals(applicationId))).write(
        ApplicationsCompanion(
          stage: Value(stage),
          updatedAt: Value(now),
          hiredAt: Value(stage == ApplicationStage.hired ? now : null),
        ),
      );

      await _db
          .into(_db.activities)
          .insert(
            ActivitiesCompanion.insert(
              applicationId: applicationId,
              recruiterId: recruiterId,
              type: ActivityType.stageChange,
              content: '${stageName(current.stage)} → ${stageName(stage)}',
              createdAt: Value(now),
            ),
          );
    });
  }

  @override
  Future<void> setRating(int applicationId, int? rating) async {
    if (rating != null && (rating < 1 || rating > 5)) {
      throw RangeError.range(rating, 1, 5, 'rating');
    }
    await (_db.update(_db.applications)
          ..where((a) => a.id.equals(applicationId)))
        .write(ApplicationsCompanion(rating: Value(rating)));
  }
}
