import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/enums.dart';

class JobWithStats {
  const JobWithStats({required this.job, required this.applicantsCount});

  final Job job;
  final int applicantsCount;
}

abstract class JobsRepository {
  Stream<List<JobWithStats>> watchJobs({JobStatus? status});

  Future<Job?> findById(int id);

  Future<int> create({
    required int createdBy,
    required String title,
    required String department,
    required WorkType workType,
    required String description,
  });

  Future<void> update(
    int id, {
    required String title,
    required String department,
    required WorkType workType,
    required String description,
  });

  Future<void> setStatus(int id, JobStatus status);
}

class LocalJobsRepository implements JobsRepository {
  LocalJobsRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<JobWithStats>> watchJobs({JobStatus? status}) {
    final jobs = _db.jobs;
    final applications = _db.applications;
    final candidates = _db.candidates;
    final applicants = candidates.id.count();

    final query =
        _db.select(jobs).join([
            leftOuterJoin(applications, applications.jobId.equalsExp(jobs.id)),
            leftOuterJoin(
              candidates,
              candidates.id.equalsExp(applications.candidateId) &
                  candidates.archivedAt.isNull(),
            ),
          ])
          ..addColumns([applicants])
          ..groupBy([jobs.id])
          ..orderBy([
            OrderingTerm.desc(jobs.createdAt),
            OrderingTerm.desc(jobs.id),
          ]);

    query.where(jobs.archivedAt.isNull());
    if (status != null) {
      query.where(jobs.status.equalsValue(status));
    }

    return query.watch().map(
      (rows) => rows
          .map(
            (row) => JobWithStats(
              job: row.readTable(jobs),
              applicantsCount: row.read(applicants) ?? 0,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<Job?> findById(int id) {
    return (_db.select(
      _db.jobs,
    )..where((j) => j.id.equals(id) & j.archivedAt.isNull())).getSingleOrNull();
  }

  @override
  Future<int> create({
    required int createdBy,
    required String title,
    required String department,
    required WorkType workType,
    required String description,
  }) {
    return _db
        .into(_db.jobs)
        .insert(
          JobsCompanion.insert(
            createdBy: createdBy,
            title: title.trim(),
            department: department.trim(),
            workType: workType,
            description: description.trim(),
          ),
        );
  }

  @override
  Future<void> update(
    int id, {
    required String title,
    required String department,
    required WorkType workType,
    required String description,
  }) async {
    await (_db.update(_db.jobs)..where((j) => j.id.equals(id))).write(
      JobsCompanion(
        title: Value(title.trim()),
        department: Value(department.trim()),
        workType: Value(workType),
        description: Value(description.trim()),
      ),
    );
  }

  @override
  Future<void> setStatus(int id, JobStatus status) async {
    await (_db.update(_db.jobs)..where((j) => j.id.equals(id))).write(
      JobsCompanion(status: Value(status)),
    );
  }
}
