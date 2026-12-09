import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/database/app_database.dart';
import '../../../../app/theme/design_components.dart';
import '../../../../core/database/enums.dart';
import '../../../../core/widgets/confirm_deletion.dart';
import '../../../recruitment/recruitment_deletion.dart';
import '../../../commissions/commission_editor.dart';
import '../../../commissions/commissions_page.dart';
import '../../../commissions/commissions_repository.dart';
import '../../../jobs/presentation/jobs_controller.dart';
import '../../../activities/activities_repository.dart';
import '../../../activities/activity_form.dart';
import '../../../activities/activity_tile.dart';
import '../../data/candidates_repository.dart';
import '../../data/resume_storage.dart';
import '../candidate_labels.dart';
import '../candidates_controller.dart';

class CandidateProfilePage extends ConsumerWidget {
  const CandidateProfilePage({super.key, required this.candidateId});

  final int candidateId;

  Future<void> _addActivity(
    BuildContext context,
    List<CandidateApplication> applications,
    bool interview,
  ) async {
    if (applications.isEmpty) return;
    final selected = applications.length == 1
        ? applications.first
        : await showDialog<CandidateApplication>(
            context: context,
            builder: (dialog) => SimpleDialog(
              title: const Text('Choose application'),
              children: [
                for (final item in applications)
                  SimpleDialogOption(
                    onPressed: () => Navigator.pop(dialog, item),
                    child: Text(item.job.title),
                  ),
              ],
            ),
          );
    if (selected == null || !context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => ActivityForm(
        applicationId: selected.application.id,
        jobTitle: selected.job.title,
        interview: interview,
      ),
    );
  }

  Uri? _whatsApp(String phone) {
    final compact = phone.trim().replaceAll(RegExp(r'[\s()\-]'), '');
    final digits = switch (compact) {
      final value when value.startsWith('+') => value.substring(1),
      final value when value.startsWith('00') => value.substring(2),
      final value when RegExp(r'^01\d{9}$').hasMatch(value) =>
        '20${value.substring(1)}',
      _ => '',
    };
    return RegExp(r'^[1-9]\d{6,14}$').hasMatch(digits)
        ? Uri.https('wa.me', '/$digits')
        : null;
  }

  Future<void> _open(
    BuildContext context,
    Future<bool> Function() action,
    String unavailable,
  ) async {
    try {
      if (await action()) return;
    } catch (_) {
      // Surface platform handler errors in the same way as a missing handler.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(unavailable)));
    }
  }

  Future<void> _applyToJob(
    BuildContext context,
    WidgetRef ref,
    List<CandidateApplication> existing,
  ) async {
    final openJobs = await ref
        .read(jobsRepositoryProvider)
        .watchJobs(status: JobStatus.open)
        .first;
    final appliedIds = existing.map((a) => a.job.id).toSet();
    final available = openJobs
        .where((item) => !appliedIds.contains(item.job.id))
        .toList();

    if (!context.mounted) return;

    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No open jobs available to apply to.')),
      );
      return;
    }

    final chosen = await showDialog<Job>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Apply to job'),
        children: [
          for (final item in available)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, item.job),
              child: Text('${item.job.title} · ${item.job.department}'),
            ),
        ],
      ),
    );
    if (chosen == null) return;

    try {
      await ref
          .read(candidatesRepositoryProvider)
          .applyToJob(candidateId: candidateId, jobId: chosen.id);
    } on CandidateException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final candidate = ref.watch(candidateDetailProvider(candidateId));
    final applications = ref.watch(candidateApplicationsProvider(candidateId));
    final timeline = ref.watch(candidateTimelineProvider(candidateId));

    return candidate.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Could not load the candidate.')),
      ),
      data: (c) {
        if (c == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Candidate not found')),
          );
        }

        final skills = splitSkills(c.skills);
        final appliedList = applications.value ?? const [];
        final theme = Theme.of(context);

        return Scaffold(
          appBar: AppBar(
            title: Text(c.fullName),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit',
                onPressed: () => context.push('/candidates/${c.id}/edit'),
              ),
              IconButton(
                icon: const Icon(Icons.archive_outlined),
                tooltip: 'Archive candidate',
                onPressed: () async {
                  final deletion = ref.read(recruitmentDeletionProvider);
                  final deleted = await confirmDeletion(
                    context,
                    title: 'Archive candidate?',
                    action: 'Archive',
                    details:
                        '“${c.fullName}”, their applications and activity will be hidden until the candidate is restored.',
                    delete: () => deletion.candidate(c.id),
                  );
                  if (deleted && context.mounted) {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/candidates');
                    }
                  }
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          InitialsAvatar(c.fullName, radius: 28),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c.fullName,
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text('Source: ${c.source.label}'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        c.email,
                        style: TextStyle(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      if (c.currentTitle != null)
                        _InfoRow(
                          icon: Icons.badge_outlined,
                          text: c.currentTitle!,
                        ),
                      Wrap(
                        children: [
                          TextButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: c.email),
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Email copied.'),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.copy),
                            label: const Text('Copy email'),
                          ),
                          TextButton.icon(
                            onPressed: () => _open(
                              context,
                              () => launchUrl(
                                Uri(scheme: 'mailto', path: c.email),
                                mode: LaunchMode.externalApplication,
                              ),
                              'Could not open an email app.',
                            ),
                            icon: const Icon(Icons.mail_outline),
                            label: const Text('Open email'),
                          ),
                        ],
                      ),
                      if (c.phone != null)
                        Text(
                          c.phone!,
                          style: TextStyle(
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      if (c.resumeUrl != null || c.resumeFile != null)
                        OutlinedButton.icon(
                          icon: const Icon(Icons.description_outlined),
                          label: const Text('Open resume'),
                          onPressed: () => _open(
                            context,
                            () => ResumeStorage().open(
                              file: c.resumeFile,
                              link: c.resumeUrl,
                            ),
                            'Could not open the resume.',
                          ),
                        ),
                      if (skills.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final skill in skills) DesignBadge(skill),
                          ],
                        ),
                      ],
                      if (c.phone case final String phone) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.tonal(
                                onPressed: () => _open(
                                  context,
                                  () => launchUrl(
                                    Uri(scheme: 'tel', path: phone),
                                    mode: LaunchMode.externalApplication,
                                  ),
                                  'Could not open the phone app.',
                                ),
                                child: const Text('Call'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton.tonal(
                                onPressed: () {
                                  final uri = _whatsApp(phone);
                                  _open(
                                    context,
                                    () async =>
                                        uri != null &&
                                        await launchUrl(
                                          uri,
                                          mode: LaunchMode.externalApplication,
                                        ),
                                    'Enter a phone number with its country code.',
                                  );
                                },
                                child: const Text('WhatsApp'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Applications',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              applications.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) =>
                    const Text('Could not load the applications.'),
                data: (items) {
                  if (items.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('Not applied to any job yet.'),
                    );
                  }
                  return Column(
                    children: [
                      if (items.any(
                        (item) => item.application.commissionMinor != null,
                      ))
                        CommissionTotals(
                          applications: items.map((item) => item.application),
                        ),
                      for (final item in items)
                        Card(
                          child: Column(
                            children: [
                              ListTile(
                                onTap: () =>
                                    context.push('/jobs/${item.job.id}'),
                                title: Text(item.job.title),
                                subtitle: Text(
                                  [
                                    item.job.department,
                                    if (item.application.rating
                                        case final int rating)
                                      'Rating $rating/5',
                                  ].join(' · '),
                                ),
                                trailing: DesignBadge(
                                  item.application.stage.label,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Text(
                                    [
                                      applicationTiming(item.application),
                                      if (item.application.commissionMinor
                                          case final int amount)
                                        '${commissionStatus(item.application)} · ${commissionMoney(amount, item.application.commissionCurrency!)}',
                                    ].join('\n'),
                                  ),
                                ),
                              ),
                              Wrap(
                                children: [
                                  TextButton(
                                    onPressed: () => editCommission(
                                      context,
                                      item.application,
                                    ),
                                    child: const Text(
                                      'Application & commission',
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      final deletion = ref.read(
                                        recruitmentDeletionProvider,
                                      );
                                      confirmDeletion(
                                        context,
                                        title: 'Remove application?',
                                        details:
                                            'The application for “${item.job.title}” and its activity will be deleted. The candidate profile will stay in the directory.',
                                        delete: () => deletion.application(
                                          item.application.id,
                                        ),
                                      );
                                    },
                                    child: const Text('Remove application'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                onPressed: () => _applyToJob(context, ref, appliedList),
                icon: const Icon(Icons.work_outline),
                label: const Text('Apply to a job'),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Timeline', style: theme.textTheme.titleMedium),
                  if (appliedList.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      children: [
                        PillButton(
                          '+ Note',
                          onPressed: () =>
                              _addActivity(context, appliedList, false),
                        ),
                        PillButton(
                          '+ Interview',
                          onPressed: () =>
                              _addActivity(context, appliedList, true),
                        ),
                      ],
                    ),
                ],
              ),
              timeline.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => const Text('Could not load activity.'),
                data: (items) => items.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('No activity yet.'),
                      )
                    : Column(
                        children: [
                          for (final item in items)
                            ActivityTile(item, manage: true, timeline: true),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
