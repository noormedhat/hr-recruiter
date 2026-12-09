import 'dart:async';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/theme/design_components.dart';

import '../../core/database/database_provider.dart';
import '../../core/database/enums.dart';
import '../activities/activities_repository.dart';
import '../activities/activity_tile.dart';
import '../activities/interview_reminders.dart';
import '../auth/presentation/auth_controller.dart';
import '../candidates/presentation/candidate_labels.dart';
import 'follow_up.dart';

final _stageCountsProvider =
    StreamProvider.autoDispose<Map<ApplicationStage, int>>((ref) {
      final db = ref.watch(databaseProvider);
      return db
          .customSelect(
            'SELECT a.stage, COUNT(*) AS total FROM applications a '
            'JOIN jobs j ON j.id = a.job_id JOIN candidates c ON c.id = a.candidate_id '
            'WHERE j.archived_at IS NULL AND c.archived_at IS NULL GROUP BY a.stage',
            readsFrom: {db.applications, db.jobs, db.candidates},
          )
          .watch()
          .map(
            (rows) => {
              for (final row in rows)
                ApplicationStage.values.byName(row.read<String>('stage')): row
                    .read<int>('total'),
            },
          );
    });

final dashboardCountsProvider = StreamProvider.autoDispose
    .family<List<int>, DateTime>((ref, monthStart) {
      final db = ref.watch(databaseProvider);
      return db
          .customSelect(
            '''
      WITH active AS (
        SELECT a.* FROM applications a JOIN jobs j ON j.id = a.job_id
        JOIN candidates c ON c.id = a.candidate_id
        WHERE j.archived_at IS NULL AND c.archived_at IS NULL
      )
      SELECT
        (SELECT COUNT(*) FROM jobs WHERE status = 'open' AND archived_at IS NULL) AS open_jobs,
        (SELECT COUNT(*) FROM candidates WHERE archived_at IS NULL) AS candidates_count,
        (SELECT COUNT(DISTINCT candidate_id) FROM active
         WHERE stage = 'interview') AS interviewing,
        (SELECT COUNT(DISTINCT candidate_id) FROM active
         WHERE stage = 'hired' AND hired_at >= ? AND hired_at < ?) AS accepted
      ''',
            variables: [
              Variable<DateTime>(monthStart),
              Variable<DateTime>(
                DateTime(monthStart.year, monthStart.month + 1),
              ),
            ],
            readsFrom: {db.jobs, db.candidates, db.applications},
          )
          .watchSingle()
          .map(
            (row) => [
              for (final key in [
                'open_jobs',
                'candidates_count',
                'interviewing',
                'accepted',
              ])
                row.read<int>(key),
            ],
          );
    });

final _interviewsProvider = StreamProvider.autoDispose
    .family<List<ActivityEntry>, ({DateTime from, DateTime? before})>(
      (ref, range) => ref
          .watch(activitiesRepositoryProvider)
          .watch(
            interviewsFrom: range.from,
            interviewsBefore: range.before,
            limit: range.before == null ? 10 : null,
          ),
    );
final _recentProvider = StreamProvider.autoDispose<List<ActivityEntry>>(
  (ref) => ref.watch(activitiesRepositoryProvider).watch(limit: 10),
);

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  late DateTime _day;
  late final Timer _timer;
  late final AppLifecycleListener _lifecycle;

  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  void _refreshDate() {
    final today = _today();
    if (today != _day) setState(() => _day = today);
    ref.invalidate(followUpProvider);
  }

  @override
  void initState() {
    super.initState();
    _day = _today();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _refreshDate());
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _refreshDate();
        ref.invalidate(reminderSyncProvider);
      },
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final user = ref.watch(authControllerProvider).user;
    final reminders = ref.watch(reminderSyncProvider);
    final counts = ref.watch(
      dashboardCountsProvider(DateTime(_day.year, _day.month)),
    );
    final stages = ref.watch(_stageCountsProvider);
    final recent = ref.watch(_recentProvider);
    final tomorrow = DateTime(_day.year, _day.month, _day.day + 1);
    final weekStart = DateTime(
      _day.year,
      _day.month,
      _day.day - (_day.weekday - 1),
    );
    final weekEnd = DateTime(
      weekStart.year,
      weekStart.month,
      weekStart.day + 7,
    );
    final thisWeek = ref.watch(
      _interviewsProvider((from: weekStart, before: weekEnd)),
    );
    final minute = DateTime(now.year, now.month, now.day, now.hour, now.minute);
    final upcoming = ref.watch(
      _interviewsProvider((from: minute, before: null)),
    );
    final greeting = now.hour < 12
        ? 'Good morning'
        : now.hour < 18
        ? 'Good afternoon'
        : 'Good evening';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(greeting),
                      Text('Dashboard', style: theme.textTheme.headlineSmall),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Recruitment tools',
                  onSelected: (path) {
                    if (path == 'logout') {
                      ref.read(authControllerProvider.notifier).logout();
                    } else {
                      context.push(path);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: '/commissions',
                      child: Text('Commissions'),
                    ),
                    PopupMenuItem(value: '/archive', child: Text('Archive')),
                    PopupMenuItem(
                      value: '/backup',
                      child: Text('Backup & Restore'),
                    ),
                    PopupMenuDivider(),
                    PopupMenuItem(value: 'logout', child: Text('Log out')),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: InitialsAvatar(user?.fullName ?? ''),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            counts.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const Text('Could not load statistics.'),
              data: (values) => LayoutBuilder(
                builder: (context, constraints) {
                  final labels = [
                    'Open jobs',
                    'Candidates',
                    'Interviews this week',
                    'Hired this month',
                  ];
                  final numbers = [
                    values[0],
                    values[1],
                    thisWeek.value?.length,
                    values[3],
                  ];
                  final columns = constraints.maxWidth >= 740 ? 4 : 2;
                  return Wrap(
                    spacing: 12,
                    children: [
                      for (var i = 0; i < labels.length; i++)
                        SizedBox(
                          width:
                              (constraints.maxWidth - (columns - 1) * 12) /
                              columns,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(labels[i]),
                                  Text(
                                    '${numbers[i] ?? '—'}',
                                    style: theme.textTheme.headlineSmall
                                        ?.copyWith(
                                          fontSize: 28,
                                          color: i == 3
                                              ? (theme.brightness ==
                                                        Brightness.light
                                                    ? const Color(0xFF0B694B)
                                                    : const Color(0xFFA3E8C9))
                                              : null,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            _DashboardPanel(
              title: 'Hiring funnel',
              child: stages.when(
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => const Text('Could not load the pipeline.'),
                data: (counts) => _StageChart(counts: counts),
              ),
            ),
            _DashboardPanel(
              title: 'Upcoming interviews',
              child: upcoming.when(
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => const Text('Could not load interviews.'),
                data: (rows) {
                  final future = rows
                      .where((row) => !row.activity.scheduledAt!.isBefore(now))
                      .toList();
                  if (future.isEmpty)
                    return const Text('No upcoming interviews.');
                  return Column(
                    children: [
                      for (final row in future)
                        _InterviewRow(
                          row: row,
                          today: _day,
                          tomorrow: tomorrow,
                        ),
                    ],
                  );
                },
              ),
            ),
            const FollowUpCard(),
            const SizedBox(height: 12),
            if (reminders.hasError)
              const ListTile(
                title: Text('Could not synchronize interview reminders.'),
              ),
            Text('Recent activity', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            recent.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const Text('Could not load recent activity.'),
              data: (rows) => rows.isEmpty
                  ? const Text('Nothing to show yet.')
                  : Column(
                      children: [
                        for (final row in rows)
                          ActivityTile(
                            row,
                            manage: true,
                            onTap: () =>
                                context.push('/candidates/${row.candidate.id}'),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardPanel extends StatelessWidget {
  const _DashboardPanel({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          child,
        ],
      ),
    ),
  );
}

class _InterviewRow extends StatelessWidget {
  const _InterviewRow({
    required this.row,
    required this.today,
    required this.tomorrow,
  });

  final ActivityEntry row;
  final DateTime today;
  final DateTime tomorrow;

  @override
  Widget build(BuildContext context) {
    final date = row.activity.scheduledAt!.toLocal();
    final day = date.isBefore(tomorrow)
        ? 'Today'
        : DateUtils.isSameDay(date, tomorrow)
        ? 'Tomorrow'
        : date.difference(today).inDays < 7
        ? DateFormat.E().format(date)
        : DateFormat.MMMd().format(date);
    final online = row.activity.interviewMode == InterviewMode.online;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: InitialsAvatar(row.candidate.fullName),
      title: Text(
        row.candidate.fullName,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      subtitle: Text(
        '${row.job.title} · $day, ${DateFormat.jm().format(date)}',
      ),
      trailing: DesignBadge(
        online ? 'Online' : 'On-site',
        tone: online ? BadgeTone.blue : BadgeTone.amber,
      ),
      onTap: () => context.push('/candidates/${row.candidate.id}'),
    );
  }
}

class _StageChart extends StatelessWidget {
  const _StageChart({required this.counts});
  final Map<ApplicationStage, int> counts;

  @override
  Widget build(BuildContext context) {
    const stages = [
      ApplicationStage.applied,
      ApplicationStage.screening,
      ApplicationStage.interview,
      ApplicationStage.offer,
    ];
    final peak = stages.fold(
      0,
      (highest, stage) =>
          (counts[stage] ?? 0) > highest ? counts[stage]! : highest,
    );
    final theme = Theme.of(context);
    return Column(
      children: [
        for (final stage in stages)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                SizedBox(width: 84, child: Text(stage.label)),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, bounds) {
                      final count = counts[stage] ?? 0;
                      final maxBar = (bounds.maxWidth - 52)
                          .clamp(0.0, double.infinity)
                          .toDouble();
                      return Row(
                        children: [
                          if (count > 0 && peak > 0)
                            Container(
                              width: maxBar * count / peak,
                              height: 10,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              '$count',
                              style: theme.textTheme.titleMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
