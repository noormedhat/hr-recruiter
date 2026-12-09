import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/database/enums.dart';
import '../../core/widgets/confirm_deletion.dart';
import 'activity_form.dart';
import 'activities_repository.dart';
import 'interview_evaluation_form.dart';

class ActivityTile extends ConsumerWidget {
  const ActivityTile(
    this.entry, {
    super.key,
    this.onTap,
    this.manage = false,
    this.timeline = false,
  });

  final ActivityEntry entry;
  final VoidCallback? onTap;
  final bool manage;
  final bool timeline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activity = entry.activity;
    final evaluation = entry.evaluation;
    final label = switch (activity.type) {
      ActivityType.note => 'Note',
      ActivityType.interview =>
        activity.interviewMode == InterviewMode.online
            ? 'Online interview'
            : 'Onsite interview',
      ActivityType.stageChange => 'Stage change',
    };
    final date = DateFormat.yMMMd().add_jm().format(
      (activity.scheduledAt ?? activity.createdAt).toLocal(),
    );
    final scheme = Theme.of(context).colorScheme;
    final tile = ListTile(
      contentPadding: timeline ? EdgeInsets.zero : null,
      leading: timeline
          ? CircleAvatar(
              radius: 17,
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.onPrimaryContainer,
              child: Icon(switch (activity.type) {
                ActivityType.note => Icons.chat_bubble_outline,
                ActivityType.interview => Icons.calendar_today_outlined,
                ActivityType.stageChange => Icons.swap_horiz,
              }, size: 17),
            )
          : null,
      onTap: onTap,
      trailing: manage
          ? PopupMenuButton<String>(
              tooltip: 'Activity options',
              onSelected: (action) {
                if (action == 'evaluate') {
                  openEvaluation(context, activity.id);
                } else if (action == 'edit') {
                  showDialog<void>(
                    context: context,
                    builder: (_) => ActivityForm(
                      applicationId: activity.applicationId,
                      jobTitle: entry.job.title,
                      interview: activity.type == ActivityType.interview,
                      existing: activity,
                    ),
                  );
                } else {
                  final repository = ref.read(activitiesRepositoryProvider);
                  confirmDeletion(
                    context,
                    title: 'Delete activity?',
                    details: activity.type == ActivityType.stageChange
                        ? 'This removes the entry from the timeline. The application keeps its current stage.'
                        : 'This ${activity.type == ActivityType.interview ? 'interview' : 'note'} will be permanently deleted.',
                    delete: () => repository.delete(activity.id),
                  );
                }
              },
              itemBuilder: (_) => [
                if (activity.type != ActivityType.stageChange)
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                if (activity.type == ActivityType.interview)
                  PopupMenuItem(
                    value: 'evaluate',
                    child: Text(
                      evaluation == null
                          ? 'Add evaluation'
                          : 'View or edit evaluation',
                    ),
                  ),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            )
          : null,
      title: Text(
        onTap == null ? label : '${entry.candidate.fullName} · $label',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      subtitle: Text(
        [
          '${entry.job.title} · ${entry.recruiter.fullName}',
          date,
          if (evaluation != null)
            'Recommendation: ${evaluation.recommendation}',
          if (activity.content.isNotEmpty)
            activity.type == ActivityType.stageChange
                ? activity.content.replaceAll('Hired', 'Accepted')
                : activity.content,
        ].join('\n'),
      ),
    );
    return timeline ? tile : Card(child: tile);
  }
}
