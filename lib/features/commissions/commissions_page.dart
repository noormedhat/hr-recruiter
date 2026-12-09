import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/database/app_database.dart';
import 'commission_editor.dart';
import 'commissions_repository.dart';

class CommissionTotals extends StatelessWidget {
  const CommissionTotals({super.key, required this.applications});

  final Iterable<Application> applications;

  @override
  Widget build(BuildContext context) {
    final totals = <(String, String), int>{};
    for (final application in applications) {
      final currency = application.commissionCurrency;
      final amount = application.commissionMinor;
      final status = commissionStatus(application);
      if (currency == null || amount == null || status == 'Rejected') continue;
      totals.update(
        (currency, status),
        (total) => total + amount,
        ifAbsent: () => amount,
      );
    }
    if (totals.isEmpty)
      return const Text('No commission totals for this selection.');
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final entry in totals.entries)
          Chip(
            label: Text(
              '${entry.key.$2} ${commissionMoney(entry.value, entry.key.$1)}',
            ),
          ),
      ],
    );
  }
}

class CommissionsPage extends ConsumerStatefulWidget {
  const CommissionsPage({super.key});

  @override
  ConsumerState<CommissionsPage> createState() => _CommissionsPageState();
}

class _CommissionsPageState extends ConsumerState<CommissionsPage> {
  DateTimeRange<DateTime>? _range;

  Future<void> _pickRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      initialDateRange: _range,
      helpText: 'Filter by application date',
    );
    if (mounted && range != null) setState(() => _range = range);
  }

  @override
  Widget build(BuildContext context) {
    final range = _range;
    final end = range?.end;
    final rows = ref.watch(
      commissionsProvider((
        from: range?.start,
        before: end == null ? null : DateTime(end.year, end.month, end.day + 1),
      )),
    );
    final format = DateFormat.yMMMd();
    return Scaffold(
      appBar: AppBar(title: const Text('Commissions')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _pickRange,
                  icon: const Icon(Icons.date_range),
                  label: Text(
                    range == null
                        ? 'Applied date: All time'
                        : '${format.format(range.start)} – ${format.format(range.end)}',
                  ),
                ),
                if (range != null)
                  TextButton(
                    onPressed: () => setState(() => _range = null),
                    child: const Text('Clear'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: rows.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) =>
                  const Center(child: Text('Could not load commissions.')),
              data: (items) => items.isEmpty
                  ? const Center(child: Text('No applications in this period.'))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: items.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return CommissionTotals(
                            applications: items.map((item) => item.application),
                          );
                        }
                        final row = items[index - 1];
                        final application = row.application;
                        return Card(
                          child: ListTile(
                            title: Text(
                              '${row.candidate.fullName} · ${row.job.title}',
                            ),
                            subtitle: Text(
                              [
                                if (application.commissionMinor
                                    case final int amount)
                                  '${commissionStatus(application)} · ${commissionMoney(amount, application.commissionCurrency!)}'
                                else
                                  'No commission recorded',
                                applicationTiming(application),
                                if (application.hiredAt
                                    case final DateTime hired)
                                  'Hired ${format.format(hired.toLocal())}',
                                if (application.commissionPaidAt
                                    case final DateTime paid)
                                  'Paid ${format.format(paid.toLocal())}',
                              ].join('\n'),
                            ),
                            trailing: const Icon(Icons.edit_outlined),
                            onTap: () => editCommission(context, application),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
