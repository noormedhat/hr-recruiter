import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import '../../core/widgets/confirm_deletion.dart';
import 'recruitment_deletion.dart';

typedef _Archived = ({int id, String name, bool job});

final _archivedJobs = StreamProvider.autoDispose<List<_Archived>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.jobs)
        ..where((row) => row.archivedAt.isNotNull())
        ..orderBy([(row) => OrderingTerm.desc(row.archivedAt)]))
      .watch()
      .map(
        (rows) => [
          for (final row in rows) (id: row.id, name: row.title, job: true),
        ],
      );
});

final _archivedCandidates = StreamProvider.autoDispose<List<_Archived>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.candidates)
        ..where((row) => row.archivedAt.isNotNull())
        ..orderBy([(row) => OrderingTerm.desc(row.archivedAt)]))
      .watch()
      .map(
        (rows) => [
          for (final row in rows) (id: row.id, name: row.fullName, job: false),
        ],
      );
});

class ArchivePage extends ConsumerWidget {
  const ArchivePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobs = ref.watch(_archivedJobs);
    final candidates = ref.watch(_archivedCandidates);
    return Scaffold(
      appBar: AppBar(title: const Text('Archive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final section in [
            (name: 'Jobs', rows: jobs),
            (name: 'Candidates', rows: candidates),
          ]) ...[
            Text(section.name, style: Theme.of(context).textTheme.titleLarge),
            section.rows.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const Text('Could not load the archive.'),
              data: (rows) => rows.isEmpty
                  ? const ListTile(title: Text('Nothing archived'))
                  : Column(
                      children: [
                        for (final row in rows)
                          ListTile(
                            title: Text(row.name),
                            trailing: PopupMenuButton<bool>(
                              tooltip: 'Archive options',
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: true,
                                  child: Text('Restore'),
                                ),
                                PopupMenuItem(
                                  value: false,
                                  child: Text('Delete permanently'),
                                ),
                              ],
                              onSelected: (restore) async {
                                final repository = ref.read(
                                  recruitmentDeletionProvider,
                                );
                                if (!restore) {
                                  await confirmDeletion(
                                    context,
                                    title: 'Delete permanently?',
                                    details:
                                        '“${row.name}” and its linked applications and activity will be deleted.',
                                    delete: () => row.job
                                        ? repository.purgeJob(row.id)
                                        : repository.purgeCandidate(row.id),
                                  );
                                  return;
                                }
                                try {
                                  if (row.job) {
                                    await repository.setJobArchived(
                                      row.id,
                                      false,
                                    );
                                  } else {
                                    await repository.setCandidateArchived(
                                      row.id,
                                      false,
                                    );
                                  }
                                } catch (_) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Could not restore this item.',
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                            ),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}
