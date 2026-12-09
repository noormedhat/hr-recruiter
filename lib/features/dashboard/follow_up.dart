import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/database/database_provider.dart';
import '../../core/database/enums.dart';
import '../activities/interview_evaluation_form.dart';
import '../candidates/presentation/candidate_labels.dart';

typedef _FollowUp = ({
  int jobId,
  int candidateId,
  String name,
  String job,
  ApplicationStage stage,
  DateTime since,
  int? interviewId,
});

final followUpProvider = StreamProvider.autoDispose<List<_FollowUp>>((ref) {
  final db = ref.watch(databaseProvider);
  return db
      .customSelect(
        '''
    WITH active AS (
      SELECT a.id, a.job_id, a.candidate_id, a.stage, a.updated_at,
             j.title AS job, j.status, c.full_name AS name
      FROM applications a JOIN jobs j ON j.id = a.job_id
      JOIN candidates c ON c.id = a.candidate_id
      WHERE j.archived_at IS NULL AND c.archived_at IS NULL
    )
    SELECT job_id, candidate_id, stage, job, name, updated_at AS since, NULL AS interview_id
    FROM active
    WHERE status = 'open' AND stage NOT IN ('hired','rejected')
      AND updated_at <= CAST(strftime('%s','now') AS INTEGER) - 604800
    UNION ALL
    SELECT a.job_id, a.candidate_id, a.stage, a.job, a.name, i.scheduled_at AS since,
           i.id AS interview_id
    FROM active a JOIN activities i ON i.application_id = a.id
    LEFT JOIN interview_evaluations e ON e.interview_id = i.id
    WHERE i.type = 'interview' AND e.interview_id IS NULL
      AND i.scheduled_at <= CAST(strftime('%s','now') AS INTEGER)
    ORDER BY since ASC
    ''',
        readsFrom: {
          db.applications,
          db.jobs,
          db.candidates,
          db.activities,
          db.interviewEvaluations,
        },
      )
      .watch()
      .map(
        (rows) => [
          for (final row in rows)
            (
              jobId: row.read<int>('job_id'),
              candidateId: row.read<int>('candidate_id'),
              name: row.read<String>('name'),
              job: row.read<String>('job'),
              stage: ApplicationStage.values.byName(row.read<String>('stage')),
              since: row.read<DateTime>('since'),
              interviewId: row.readNullable<int>('interview_id'),
            ),
        ],
      );
});

class FollowUpCard extends ConsumerWidget {
  const FollowUpCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(followUpProvider);
    return Card(
      margin: EdgeInsets.zero,
      child: rows.when(
        loading: () => const LinearProgressIndicator(),
        error: (_, _) =>
            const ListTile(title: Text('Could not load follow-ups.')),
        data: (items) => items.isEmpty
            ? const ListTile(
                leading: Icon(Icons.task_alt),
                title: Text('Needs attention'),
                subtitle: Text('You’re caught up.'),
              )
            : ExpansionTile(
                leading: const Icon(Icons.pending_actions),
                initiallyExpanded: true,
                title: Text('Needs attention (${items.length})'),
                children: [
                  for (final group in [
                    (name: 'Waiting in stage', interview: false),
                    (name: 'Awaiting evaluation', interview: true),
                  ])
                    if (items.any(
                      (row) => (row.interviewId != null) == group.interview,
                    )) ...[
                      ListTile(
                        title: Text(
                          group.name,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      for (final row in items.where(
                        (row) => (row.interviewId != null) == group.interview,
                      ))
                        ListTile(
                          title: Text(row.name),
                          subtitle: Text(
                            [
                              row.job,
                              if (!group.interview) row.stage.label,
                              DateFormat.MMMd().format(row.since.toLocal()),
                            ].join(' · '),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            if (row.interviewId case final int id) {
                              openEvaluation(context, id);
                            } else {
                              context.push(
                                '/jobs/${row.jobId}?stage=${row.stage.name}&candidateId=${row.candidateId}',
                              );
                            }
                          },
                        ),
                    ],
                ],
              ),
      ),
    );
  }
}
