import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'enums.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Users,
    Jobs,
    Candidates,
    Applications,
    Activities,
    InterviewEvaluations,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'recruitment_crm'));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await transaction(() async {
          await m.addColumn(candidates, candidates.currentTitle);
          await m.addColumn(candidates, candidates.resumeFile);
          await m.addColumn(applications, applications.hiredAt);
          await customStatement(
            "UPDATE applications SET hired_at = ("
            "SELECT MAX(created_at) FROM activities "
            "WHERE application_id = applications.id "
            "AND type = 'stageChange' AND content LIKE '% → Hired'"
            ") WHERE stage = 'hired'",
          );
        });
      }
      if (from < 3) {
        await transaction(() async {
          await m.addColumn(jobs, jobs.archivedAt);
          await m.addColumn(candidates, candidates.archivedAt);
          await m.addColumn(activities, activities.reminderMinutes);
          await m.createTable(interviewEvaluations);
          await customStatement(
            "UPDATE applications SET updated_at = COALESCE((SELECT MAX(created_at) "
            "FROM activities WHERE application_id = applications.id AND type = 'stageChange'), applied_at)",
          );
          await customStatement(
            "UPDATE activities SET reminder_minutes = 60 WHERE type = 'interview' "
            "AND scheduled_at > CAST(strftime('%s','now') AS INTEGER)",
          );
        });
      }
      if (from < 4) {
        await transaction(() async {
          await m.addColumn(applications, applications.commissionCurrency);
          await m.addColumn(applications, applications.commissionMinor);
          await m.addColumn(applications, applications.commissionBasisPoints);
          await m.addColumn(applications, applications.offerSalaryMinor);
          await m.addColumn(applications, applications.commissionPaidAt);
        });
      }
    },
    beforeOpen: (details) async {
      // SQLite ignores foreign keys unless this is switched on.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
