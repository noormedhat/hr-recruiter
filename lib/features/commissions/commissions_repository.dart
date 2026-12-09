import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/database/enums.dart';

const commissionCurrencies = ['EGP', 'USD', 'EUR', 'GBP', 'SAR', 'AED'];
const maxCommissionMinor = 999999999999;

String commissionMoney(int minor, String currency) =>
    '$currency ${NumberFormat('#,##0.00').format(minor / 100)}';

String commissionStatus(Application application) {
  if (application.commissionPaidAt != null) return 'Paid';
  return switch (application.stage) {
    ApplicationStage.hired => 'Due',
    ApplicationStage.rejected => 'Rejected',
    _ => 'Expected',
  };
}

String applicationTiming(Application application) {
  final end = application.hiredAt ?? DateTime.now();
  final elapsed = end.difference(application.appliedAt);
  final duration = elapsed.isNegative
      ? '0 min'
      : elapsed.inDays > 0
      ? '${elapsed.inDays}d ${elapsed.inHours % 24}h'
      : '${elapsed.inHours}h ${elapsed.inMinutes % 60}m';
  final date = DateFormat.yMMMd().add_jm().format(
    application.appliedAt.toLocal(),
  );
  return 'Applied $date · ${application.hiredAt == null ? 'Elapsed' : 'Time to hire'} $duration';
}

typedef CommissionEntry = ({
  Application application,
  Job job,
  Candidate candidate,
});
typedef AppliedPeriod = ({DateTime? from, DateTime? before});

final commissionsRepositoryProvider = Provider(
  (ref) => CommissionsRepository(ref.watch(databaseProvider)),
);

final commissionsProvider = StreamProvider.autoDispose
    .family<List<CommissionEntry>, AppliedPeriod>(
      (ref, period) => ref.watch(commissionsRepositoryProvider).watch(period),
    );

class CommissionsRepository {
  CommissionsRepository(this._db);

  final AppDatabase _db;

  Stream<List<CommissionEntry>> watch(AppliedPeriod period) {
    final applications = _db.applications;
    final jobs = _db.jobs;
    final candidates = _db.candidates;
    final query = _db.select(applications).join([
      innerJoin(jobs, jobs.id.equalsExp(applications.jobId)),
      innerJoin(candidates, candidates.id.equalsExp(applications.candidateId)),
    ])..orderBy([OrderingTerm.desc(applications.appliedAt)]);
    if (period.from case final DateTime from) {
      query.where(applications.appliedAt.isBiggerOrEqualValue(from));
    }
    if (period.before case final DateTime before) {
      query.where(applications.appliedAt.isSmallerThanValue(before));
    }
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          (
            application: row.readTable(applications),
            job: row.readTable(jobs),
            candidate: row.readTable(candidates),
          ),
      ],
    );
  }

  Future<void> save({
    required int applicationId,
    required DateTime appliedAt,
    required String currency,
    int? fixedMinor,
    int? salaryMinor,
    int? basisPoints,
    required bool paid,
  }) async {
    final amount = basisPoints == null
        ? fixedMinor
        : ((salaryMinor! * basisPoints) + 5000) ~/ 10000;
    await _db.transaction(() async {
      final application = await (_db.select(
        _db.applications,
      )..where((row) => row.id.equals(applicationId))).getSingleOrNull();
      if (application == null)
        throw const FormatException('Application no longer exists.');
      if (appliedAt.isAfter(DateTime.now()) ||
          (application.hiredAt?.isBefore(appliedAt) ?? false) ||
          (application.commissionPaidAt?.isBefore(appliedAt) ?? false)) {
        throw const FormatException(
          'Applied date must be before hiring and payment.',
        );
      }
      if (!commissionCurrencies.contains(currency) ||
          (amount != null && (amount < 0 || amount > maxCommissionMinor))) {
        throw const FormatException('Enter a valid commission amount.');
      }
      if (paid &&
          (amount == null ||
              (application.stage != ApplicationStage.hired &&
                  application.commissionPaidAt == null))) {
        throw const FormatException(
          'Commission can be marked paid after hiring.',
        );
      }
      if (application.commissionPaidAt != null &&
          paid &&
          (amount != application.commissionMinor ||
              currency != application.commissionCurrency ||
              basisPoints != application.commissionBasisPoints ||
              salaryMinor != application.offerSalaryMinor)) {
        throw const FormatException(
          'Clear the payment before changing the commission.',
        );
      }
      await (_db.update(
        _db.applications,
      )..where((row) => row.id.equals(applicationId))).write(
        ApplicationsCompanion(
          appliedAt: Value(appliedAt),
          updatedAt: application.updatedAt == application.appliedAt
              ? Value(appliedAt)
              : const Value.absent(),
          commissionCurrency: Value(amount == null ? null : currency),
          commissionMinor: Value(amount),
          commissionBasisPoints: Value(basisPoints),
          offerSalaryMinor: Value(salaryMinor),
          commissionPaidAt: Value(
            paid ? application.commissionPaidAt ?? DateTime.now() : null,
          ),
        ),
      );
    });
  }
}
