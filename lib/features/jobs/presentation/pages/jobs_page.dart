import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/design_components.dart';
import '../../../../core/database/enums.dart';
import '../../../../core/widgets/confirm_deletion.dart';
import '../../../recruitment/recruitment_deletion.dart';
import '../../data/jobs_repository.dart';
import '../job_labels.dart';
import '../jobs_controller.dart';

class JobsPage extends ConsumerStatefulWidget {
  const JobsPage({super.key});

  @override
  ConsumerState<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends ConsumerState<JobsPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final jobs = ref.watch(jobsListProvider);
    final filter = ref.watch(jobsFilterProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Text('Jobs'),
        actions: [
          PillButton('+ New job', onPressed: () => context.push('/jobs/new')),
          const SizedBox(width: 20),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              decoration: const InputDecoration(hintText: 'Search jobs'),
              textInputAction: TextInputAction.search,
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                for (final (value, label) in [
                  (JobsFilter.all, 'All'),
                  (JobsFilter.open, 'Open'),
                  (JobsFilter.closed, 'Closed'),
                ])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      labelStyle: filter == value
                          ? TextStyle(
                              color: Theme.of(context).colorScheme.onPrimary,
                            )
                          : null,
                      selected: filter == value,
                      onSelected: (_) =>
                          ref.read(jobsFilterProvider.notifier).select(value),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: jobs.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) =>
                  const Center(child: Text('Could not load jobs.')),
              data: (items) {
                final visible = items
                    .where(
                      (item) =>
                          item.job.title.toLowerCase().contains(_query) ||
                          item.job.department.toLowerCase().contains(_query),
                    )
                    .toList();
                if (visible.isEmpty) {
                  return Center(
                    child: Text(
                      _query.isEmpty ? 'No jobs yet' : 'No matching jobs',
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 16),
                  itemCount: visible.length,
                  itemBuilder: (context, index) =>
                      _JobCard(item: visible[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _JobCard extends ConsumerWidget {
  const _JobCard({required this.item});

  final JobWithStats item;

  Future<void> _toggleStatus(BuildContext context, WidgetRef ref) async {
    final job = item.job;
    final repo = ref.read(jobsRepositoryProvider);

    if (job.status == JobStatus.open) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Close this job?'),
          content: Text('"${job.title}" will be marked as closed.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Close job'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      await repo.setStatus(job.id, JobStatus.closed);
    } else {
      await repo.setStatus(job.id, JobStatus.open);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final job = item.job;
    final isOpen = job.status == JobStatus.open;
    final count = item.applicantsCount;
    final applicants = count == 1 ? '1 applicant' : '$count applicants';

    return Card(
      child: ListTile(
        onTap: () => context.push('/jobs/${job.id}'),
        isThreeLine: true,
        title: Text(job.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${job.department} · ${job.workType.label}'),
            const SizedBox(height: 8),
            Text(
              '$applicants · Posted ${DateFormat('d MMM').format(job.createdAt.toLocal())}',
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DesignBadge(
              job.status.label,
              tone: isOpen ? BadgeTone.green : BadgeTone.amber,
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  context.push('/jobs/${job.id}/edit');
                } else if (value == 'delete') {
                  final deletion = ref.read(recruitmentDeletionProvider);
                  confirmDeletion(
                    context,
                    title: 'Archive job?',
                    action: 'Archive',
                    details:
                        '“${job.title}” and its applications will be hidden until the job is restored.',
                    delete: () => deletion.job(job.id),
                  );
                } else {
                  _toggleStatus(context, ref);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(
                  value: 'toggle',
                  child: Text(isOpen ? 'Close job' : 'Reopen job'),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Archive job'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
