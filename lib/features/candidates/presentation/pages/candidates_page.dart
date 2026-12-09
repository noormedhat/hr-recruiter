import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/enums.dart';
import '../../../../app/theme/design_components.dart';
import '../../../jobs/presentation/jobs_controller.dart';
import '../../data/candidates_repository.dart';
import '../candidate_labels.dart';
import '../candidates_controller.dart';

class CandidatesPage extends ConsumerWidget {
  const CandidatesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final candidates = ref.watch(candidatesListProvider);
    final query = ref.watch(candidatesSearchProvider);
    final source = ref.watch(candidatesSourceFilterProvider);
    final filters = ref.watch(activeCandidateApplicationFilterProvider);
    final jobs = ref.watch(candidateFilterJobsProvider);
    final filtering =
        query.trim().isNotEmpty ||
        source != null ||
        filters.jobId != null ||
        filters.stage != null;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Text('Candidates'),
        actions: [
          PillButton(
            '+ Add candidate',
            onPressed: () => context.push('/candidates/new'),
          ),
          const SizedBox(width: 20),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: (value) =>
                  ref.read(candidatesSearchProvider.notifier).update(value),
              decoration: const InputDecoration(
                hintText: 'Search by name or skill',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All sources'),
                  selected: source == null,
                  onSelected: (_) => ref
                      .read(candidatesSourceFilterProvider.notifier)
                      .select(null),
                ),
                for (final item in CandidateSource.values)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 8),
                    child: ChoiceChip(
                      label: Text(item.label),
                      selected: source == item,
                      onSelected: (_) => ref
                          .read(candidatesSourceFilterProvider.notifier)
                          .select(item),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    value: jobs.hasValue ? filters.jobId ?? 0 : 0,
                    items: [
                      const DropdownMenuItem(value: 0, child: Text('All jobs')),
                      for (final item in jobs.value ?? const [])
                        DropdownMenuItem(
                          value: item.job.id,
                          child: Text(
                            item.job.title,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: jobs.hasValue
                        ? (id) => ref
                              .read(candidateApplicationFilterProvider.notifier)
                              .selectJob(id == 0 ? null : id)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButton<ApplicationStage>(
                    isExpanded: true,
                    value: filters.stage,
                    hint: const Text('All stages'),
                    items: [
                      const DropdownMenuItem(child: Text('All stages')),
                      for (final stage in ApplicationStage.values)
                        DropdownMenuItem(
                          value: stage,
                          child: Text(stage.label),
                        ),
                    ],
                    onChanged: ref
                        .read(candidateApplicationFilterProvider.notifier)
                        .selectStage,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: candidates.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) =>
                  const Center(child: Text('Could not load candidates.')),
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Text(
                      filtering
                          ? 'No matching candidates'
                          : 'No candidates yet',
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final candidate = items[index];
                    final skills = splitSkills(candidate.skills);

                    return Card(
                      child: ListTile(
                        onTap: () =>
                            context.push('/candidates/${candidate.id}'),
                        isThreeLine: skills.isNotEmpty,
                        leading: InitialsAvatar(candidate.fullName),
                        title: Text(
                          candidate.fullName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          skills.isEmpty
                              ? candidate.email
                              : '${candidate.email}\n${skills.join(' · ')}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
