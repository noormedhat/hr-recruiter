import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/app_database.dart';
import '../../../../app/theme/design_components.dart';
import '../../../../core/database/enums.dart';
import '../../../../core/widgets/confirm_deletion.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../../candidates/data/candidates_repository.dart';
import '../../../candidates/presentation/candidate_labels.dart';
import '../../../candidates/presentation/candidates_controller.dart';
import '../../../jobs/presentation/job_labels.dart';
import '../../../recruitment/recruitment_deletion.dart';
import '../../../commissions/commission_editor.dart';
import '../../../commissions/commissions_page.dart';
import '../../../commissions/commissions_repository.dart';
import '../../data/pipeline_repository.dart';
import '../pipeline_controller.dart';

class JobPipelinePage extends ConsumerWidget {
  const JobPipelinePage({
    super.key,
    required this.jobId,
    this.stageName,
    this.candidateId,
  });

  final int jobId;
  final String? stageName;
  final int? candidateId;

  void _message(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _addCandidate(
    BuildContext context,
    WidgetRef ref,
    List<PipelineEntry> entries,
  ) async {
    final repository = ref.read(candidatesRepositoryProvider);
    final inPipeline = entries.map((e) => e.candidate.id).toSet();
    final candidates = repository.watchCandidates();

    final chosen = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add candidate'),
        content: SizedBox(
          width: double.maxFinite,
          child: StreamBuilder<List<Candidate>>(
            stream: candidates,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Text('Could not load candidates.');
              }
              final all = snapshot.data;
              if (all == null) {
                return const Center(
                  heightFactor: 1,
                  child: CircularProgressIndicator(),
                );
              }
              final available = all
                  .where((candidate) => !inPipeline.contains(candidate.id))
                  .toList();
              if (available.isEmpty) {
                return const Text('No existing candidates available.');
              }
              return SizedBox(
                height: 240,
                child: ListView.builder(
                  itemCount: available.length,
                  itemBuilder: (context, index) {
                    final candidate = available[index];
                    return ListTile(
                      title: Text(candidate.fullName),
                      subtitle: Text(candidate.email),
                      onTap: () => Navigator.pop(dialogContext, candidate.id),
                    );
                  },
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 0),
            child: const Text('Create candidate'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
    if (chosen == null || !context.mounted) return;
    if (chosen == 0) {
      context.push('/jobs/$jobId/candidates/new');
      return;
    }

    try {
      await repository.applyToJob(candidateId: chosen, jobId: jobId);
    } on CandidateException catch (e) {
      if (context.mounted) _message(context, e.message);
    } catch (_) {
      if (context.mounted) _message(context, 'Could not add the candidate.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final job = ref.watch(jobDetailProvider(jobId));
    final scheme = Theme.of(context).colorScheme;
    final pipeline = ref.watch(jobPipelineProvider(jobId));
    final entries = pipeline.value ?? const <PipelineEntry>[];

    final byStage = {
      for (final stage in ApplicationStage.values) stage: <PipelineEntry>[],
    };
    for (final entry in entries) {
      byStage[entry.application.stage]!.add(entry);
    }
    final stages = ApplicationStage.values;
    final selected = stages.indexWhere((stage) => stage.name == stageName);
    if (candidateId != null) {
      for (final items in byStage.values) {
        final index = items.indexWhere(
          (entry) => entry.candidate.id == candidateId,
        );
        if (index > 0) items.insert(0, items.removeAt(index));
      }
    }

    return DefaultTabController(
      length: ApplicationStage.values.length,
      initialIndex: selected < 0 ? 0 : selected,
      child: Scaffold(
        appBar: AppBar(
          title: Text(job.value?.title ?? 'Pipeline'),
          actions: [
            if (job.value case final Job details)
              IconButton(
                icon: const Icon(Icons.archive_outlined),
                tooltip: 'Archive job',
                onPressed: () async {
                  final deletion = ref.read(recruitmentDeletionProvider);
                  final deleted = await confirmDeletion(
                    context,
                    title: 'Archive job?',
                    action: 'Archive',
                    details:
                        '“${details.title}” and its applications will be hidden until the job is restored.',
                    delete: () => deletion.job(jobId),
                  );
                  if (deleted && context.mounted) {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/jobs');
                    }
                  }
                },
              ),
            PillButton(
              'Edit',
              onPressed: () => context.push('/jobs/$jobId/edit'),
            ),
            const SizedBox(width: 20),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            dividerHeight: 0,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            labelPadding: const EdgeInsets.symmetric(horizontal: 12),
            labelColor: scheme.onPrimary,
            unselectedLabelColor: scheme.onSurfaceVariant,
            labelStyle: const TextStyle(fontWeight: FontWeight.w700),
            indicatorSize: TabBarIndicatorSize.tab,
            indicator: ShapeDecoration(
              color: scheme.primary,
              shape: const StadiumBorder(),
            ),
            indicatorPadding: const EdgeInsets.symmetric(vertical: 5),
            tabs: [
              for (final stage in ApplicationStage.values)
                Tab(text: '${stage.label} (${byStage[stage]!.length})'),
            ],
          ),
        ),
        bottomNavigationBar: job.value?.status != JobStatus.open
            ? null
            : SafeArea(
                minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: FilledButton.icon(
                  onPressed: () => _addCandidate(context, ref, entries),
                  icon: const Icon(Icons.add),
                  label: const Text('Add candidate'),
                ),
              ),
        body: pipeline.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) =>
              const Center(child: Text('Could not load the pipeline.')),
          data: (_) => Column(
            children: [
              if (job.value case final Job details)
                ListTile(
                  title: Text(
                    '${details.department} · ${details.workType.label} · ${details.status.label}',
                  ),
                  subtitle: Text(
                    details.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(details.title),
                      content: SingleChildScrollView(
                        child: Text(details.description),
                      ),
                    ),
                  ),
                ),
              if (entries.any(
                (entry) => entry.application.commissionMinor != null,
              ))
                ListTile(
                  leading: const Icon(Icons.payments_outlined),
                  title: const Text('Job commissions'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Job commissions'),
                      scrollable: true,
                      content: CommissionTotals(
                        applications: entries.map((entry) => entry.application),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: TabBarView(
                  children: [
                    for (final stage in ApplicationStage.values)
                      _StageList(
                        key: PageStorageKey(stage),
                        entries: byStage[stage]!,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StageList extends StatelessWidget {
  const _StageList({super.key, required this.entries});

  final List<PipelineEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Center(child: Text('No candidates in this stage'));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      itemCount: entries.length,
      itemBuilder: (context, index) => _PipelineCard(entry: entries[index]),
    );
  }
}

class _PipelineCard extends ConsumerWidget {
  const _PipelineCard({required this.entry});

  final PipelineEntry entry;

  Future<void> _move(
    BuildContext context,
    WidgetRef ref,
    ApplicationStage stage,
  ) async {
    final recruiter = ref.read(authControllerProvider).user;
    if (recruiter == null) return;
    try {
      await ref
          .read(pipelineRepositoryProvider)
          .moveToStage(
            applicationId: entry.application.id,
            stage: stage,
            recruiterId: recruiter.id,
          );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not change the stage.')),
        );
      }
      return;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${entry.candidate.fullName} moved to ${stage.label}'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final application = entry.application;
    final candidate = entry.candidate;
    final rating = application.rating ?? 0;

    return Card(
      child: ListTile(
        onTap: () => context.push('/candidates/${candidate.id}'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: InitialsAvatar(candidate.fullName),
        title: Text(
          candidate.fullName,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(candidate.email),
            Text(applicationTiming(application)),
            if (application.commissionMinor case final int amount)
              Text(
                '${commissionStatus(application)} · ${commissionMoney(amount, application.commissionCurrency!)}',
              ),
            const SizedBox(height: 4),
            Wrap(
              children: [
                for (var star = 1; star <= 5; star++)
                  InkWell(
                    onTap: () => ref
                        .read(pipelineRepositoryProvider)
                        .setRating(
                          application.id,
                          rating == star ? null : star,
                        ),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Icon(
                        star <= rating ? Icons.star : Icons.star_border,
                        size: 22,
                        color: Colors.amber,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<Object>(
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: DesignBadge('Move'),
          ),
          tooltip: 'Move to stage',
          onSelected: (value) {
            if (value is ApplicationStage) {
              _move(context, ref, value);
            } else if (value == 'edit') {
              context.push('/candidates/${candidate.id}/edit');
            } else if (value == 'commission') {
              editCommission(context, application);
            } else {
              final deletion = ref.read(recruitmentDeletionProvider);
              confirmDeletion(
                context,
                title: 'Remove application?',
                details:
                    'This application and its activity will be deleted. “${candidate.fullName}” will stay in the candidate directory.',
                delete: () => deletion.application(application.id),
              );
            }
          },
          itemBuilder: (context) => [
            for (final stage in ApplicationStage.values)
              if (stage != application.stage)
                PopupMenuItem(
                  value: stage,
                  child: Text('Move to ${stage.label}'),
                ),
            const PopupMenuDivider(),
            const PopupMenuItem(value: 'edit', child: Text('Edit candidate')),
            const PopupMenuItem(
              value: 'commission',
              child: Text('Application & commission'),
            ),
            const PopupMenuItem(
              value: 'remove',
              child: Text('Remove application'),
            ),
          ],
        ),
      ),
    );
  }
}
