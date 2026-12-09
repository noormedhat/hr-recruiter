import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../candidates/data/resume_storage.dart';

final recruitmentDeletionProvider = Provider<RecruitmentDeletion>(
  (ref) => RecruitmentDeletion(ref.watch(databaseProvider)),
);

class RecruitmentDeletion {
  RecruitmentDeletion(this._db);

  final AppDatabase _db;

  Future<void> job(int id) async {
    await setJobArchived(id, true);
  }

  Future<void> setJobArchived(int id, bool archived) async {
    await (_db.update(_db.jobs)..where((row) => row.id.equals(id))).write(
      JobsCompanion(archivedAt: Value(archived ? DateTime.now() : null)),
    );
  }

  Future<void> purgeJob(int id) async {
    await (_db.delete(_db.jobs)..where((row) => row.id.equals(id))).go();
  }

  Future<void> application(int id) async {
    await (_db.delete(
      _db.applications,
    )..where((row) => row.id.equals(id))).go();
  }

  Future<void> candidate(int id) async {
    await setCandidateArchived(id, true);
  }

  Future<void> setCandidateArchived(int id, bool archived) async {
    await (_db.update(_db.candidates)..where((row) => row.id.equals(id))).write(
      CandidatesCompanion(archivedAt: Value(archived ? DateTime.now() : null)),
    );
  }

  Future<void> purgeCandidate(int id) async {
    final deleted = await (_db.delete(
      _db.candidates,
    )..where((row) => row.id.equals(id))).goAndReturn();
    await ResumeStorage().remove(deleted.singleOrNull?.resumeFile);
  }
}
