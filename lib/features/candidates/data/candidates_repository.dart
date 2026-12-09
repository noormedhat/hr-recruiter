import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/enums.dart';

class CandidateException implements Exception {
  const CandidateException(this.message);

  final String message;

  @override
  String toString() => message;
}

class CandidateApplication {
  const CandidateApplication({required this.application, required this.job});

  final Application application;
  final Job job;
}

/// Cleans a free-text skills list: trims, removes empty and duplicate
/// entries, and joins with commas. Accepts "," "،" ";" and new lines.
String normalizeSkills(String raw) {
  final seen = <String>{};
  final result = <String>[];
  for (final part in raw.split(RegExp('[,،;\n]'))) {
    final skill = part.trim();
    if (skill.isNotEmpty && seen.add(skill.toLowerCase())) {
      result.add(skill);
    }
  }
  return result.join(',');
}

List<String> splitSkills(String stored) =>
    stored.isEmpty ? const [] : stored.split(',');

abstract class CandidatesRepository {
  Stream<List<Candidate>> watchCandidates({
    String query = '',
    CandidateSource? source,
    int? jobId,
    ApplicationStage? stage,
  });

  Stream<Candidate?> watchById(int id);

  Stream<List<CandidateApplication>> watchApplications(int candidateId);

  Future<Candidate?> findById(int id);

  Future<int> create({
    required String fullName,
    required String email,
    String? phone,
    required String skills,
    String? resumeUrl,
    String? currentTitle,
    String? resumeFile,
    int? jobId,
    required CandidateSource source,
  });

  Future<void> update(
    int id, {
    required String fullName,
    required String email,
    String? phone,
    required String skills,
    String? resumeUrl,
    String? currentTitle,
    String? resumeFile,
    required CandidateSource source,
  });

  Future<void> applyToJob({required int candidateId, required int jobId});
}

class LocalCandidatesRepository implements CandidatesRepository {
  LocalCandidatesRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Candidate>> watchCandidates({
    String query = '',
    CandidateSource? source,
    int? jobId,
    ApplicationStage? stage,
  }) {
    final text = query.trim();
    final select = _db.select(_db.candidates);

    select.where((c) {
      Expression<bool> condition = c.archivedAt.isNull();
      if (text.isNotEmpty) {
        condition =
            condition & (c.fullName.like('%$text%') | c.skills.like('%$text%'));
      }
      if (source != null) {
        condition = condition & c.source.equalsValue(source);
      }
      if (jobId != null || stage != null) {
        final applications = _db.applications;
        final jobs = _db.jobs;
        final activeJobs = _db.selectOnly(jobs)
          ..addColumns([jobs.id])
          ..where(jobs.archivedAt.isNull());
        final matching = _db.selectOnly(applications)
          ..addColumns([applications.candidateId])
          ..where(
            applications.jobId.isInQuery(activeJobs) &
                (jobId == null
                    ? const Constant(true)
                    : applications.jobId.equals(jobId)) &
                (stage == null
                    ? const Constant(true)
                    : applications.stage.equalsValue(stage)),
          );
        condition = condition & c.id.isInQuery(matching);
      }
      return condition;
    });
    select.orderBy([(c) => OrderingTerm.asc(c.fullName)]);

    return select.watch();
  }

  @override
  Stream<Candidate?> watchById(int id) {
    return (_db.select(_db.candidates)
          ..where((c) => c.id.equals(id) & c.archivedAt.isNull()))
        .watchSingleOrNull();
  }

  @override
  Stream<List<CandidateApplication>> watchApplications(int candidateId) {
    final applications = _db.applications;
    final jobs = _db.jobs;

    final query =
        _db.select(applications).join([
            innerJoin(jobs, jobs.id.equalsExp(applications.jobId)),
          ])
          ..where(
            applications.candidateId.equals(candidateId) &
                jobs.archivedAt.isNull(),
          )
          ..orderBy([
            OrderingTerm.desc(applications.appliedAt),
            OrderingTerm.desc(applications.id),
          ]);

    return query.watch().map(
      (rows) => rows
          .map(
            (row) => CandidateApplication(
              application: row.readTable(applications),
              job: row.readTable(jobs),
            ),
          )
          .toList(),
    );
  }

  @override
  Future<Candidate?> findById(int id) {
    return (_db.select(
      _db.candidates,
    )..where((c) => c.id.equals(id))).getSingleOrNull();
  }

  @override
  Future<int> create({
    required String fullName,
    required String email,
    String? phone,
    required String skills,
    String? resumeUrl,
    String? currentTitle,
    String? resumeFile,
    int? jobId,
    required CandidateSource source,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    return _db.transaction(() async {
      await _ensureEmailIsFree(normalizedEmail);
      final id = await _db
          .into(_db.candidates)
          .insert(
            CandidatesCompanion.insert(
              fullName: fullName.trim(),
              email: normalizedEmail,
              source: source,
              phone: Value(_clean(phone)),
              skills: Value(normalizeSkills(skills)),
              resumeUrl: Value(_clean(resumeUrl)),
              currentTitle: Value(_clean(currentTitle)),
              resumeFile: Value(resumeFile),
            ),
          );
      if (jobId != null) await applyToJob(candidateId: id, jobId: jobId);
      return id;
    });
  }

  @override
  Future<void> update(
    int id, {
    required String fullName,
    required String email,
    String? phone,
    required String skills,
    String? resumeUrl,
    String? currentTitle,
    String? resumeFile,
    required CandidateSource source,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    await _ensureEmailIsFree(normalizedEmail, exceptId: id);

    final updated =
        await (_db.update(_db.candidates)..where((c) => c.id.equals(id))).write(
          CandidatesCompanion(
            fullName: Value(fullName.trim()),
            email: Value(normalizedEmail),
            phone: Value(_clean(phone)),
            skills: Value(normalizeSkills(skills)),
            resumeUrl: Value(_clean(resumeUrl)),
            currentTitle: Value(_clean(currentTitle)),
            resumeFile: Value(resumeFile),
            source: Value(source),
          ),
        );
    if (updated == 0) throw const CandidateException('Candidate not found.');
  }

  @override
  Future<void> applyToJob({required int candidateId, required int jobId}) =>
      _db.transaction(() async {
        final job = await (_db.select(
          _db.jobs,
        )..where((j) => j.id.equals(jobId))).getSingleOrNull();
        if (job?.status != JobStatus.open || job?.archivedAt != null) {
          throw const CandidateException('Choose an open job.');
        }
        final candidate = await findById(candidateId);
        if (candidate == null || candidate.archivedAt != null) {
          throw const CandidateException('Choose an active candidate.');
        }
        final existing =
            await (_db.select(_db.applications)..where(
                  (a) =>
                      a.candidateId.equals(candidateId) & a.jobId.equals(jobId),
                ))
                .getSingleOrNull();

        if (existing != null) {
          throw const CandidateException(
            'This candidate already applied to this job.',
          );
        }

        await _db
            .into(_db.applications)
            .insert(
              ApplicationsCompanion.insert(
                jobId: jobId,
                candidateId: candidateId,
              ),
            );
      });

  Future<void> _ensureEmailIsFree(String email, {int? exceptId}) async {
    final existing =
        await (_db.select(_db.candidates)..where((c) {
              final sameEmail = c.email.equals(email);
              return exceptId == null
                  ? sameEmail
                  : sameEmail & c.id.equals(exceptId).not();
            }))
            .getSingleOrNull();

    if (existing != null) {
      throw const CandidateException('A candidate with this email exists.');
    }
  }

  String? _clean(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}
