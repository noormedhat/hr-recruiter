import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/database/app_database.dart';
import '../../core/database/enums.dart';
import '../auth/presentation/auth_controller.dart';
import 'activities_repository.dart';
import 'interview_reminders.dart';

class ActivityForm extends ConsumerStatefulWidget {
  const ActivityForm({
    super.key,
    required this.applicationId,
    required this.jobTitle,
    required this.interview,
    this.existing,
  });

  final int applicationId;
  final String jobTitle;
  final bool interview;
  final Activity? existing;

  @override
  ConsumerState<ActivityForm> createState() => _ActivityFormState();
}

class _ActivityFormState extends ConsumerState<ActivityForm> {
  final _content = TextEditingController();
  DateTime? _scheduled;
  InterviewMode _mode = InterviewMode.online;
  int? _reminder = 60;
  late Future<ReminderAvailability> _availability;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _content.text = existing?.content ?? '';
    _scheduled = existing?.scheduledAt?.toLocal();
    _mode = existing?.interviewMode ?? InterviewMode.online;
    _reminder = existing == null ? 60 : existing.reminderMinutes;
    if (widget.interview) {
      _availability = ref.read(interviewRemindersProvider).availability();
    }
  }

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduled ?? now,
      firstDate: DateTime((_scheduled?.year ?? now.year) - 1),
      lastDate: DateTime((_scheduled?.year ?? now.year) + 5),
    );
    if (!mounted || date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduled ?? now),
    );
    if (!mounted || time == null) return;
    setState(() {
      _scheduled = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _save() async {
    final scheduled = _scheduled;
    final content = _content.text.trim();
    if (widget.interview ? scheduled == null : content.isEmpty) {
      setState(
        () => _error = widget.interview
            ? 'Choose a date and time.'
            : 'Enter a note.',
      );
      return;
    }
    final user = ref.read(authControllerProvider).user;
    if (user == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final repository = ref.read(activitiesRepositoryProvider);
    final applicationId = widget.applicationId;
    try {
      if (widget.existing case final Activity existing) {
        await repository.update(
          existing,
          content: content,
          scheduledAt: scheduled,
          mode: _mode,
          reminderMinutes: _reminder,
        );
      } else if (widget.interview) {
        await repository.scheduleInterview(
          applicationId: applicationId,
          recruiterId: user.id,
          scheduledAt: scheduled!,
          mode: _mode,
          reminderMinutes: _reminder,
          content: content,
        );
      } else {
        await repository.addNote(
          applicationId: applicationId,
          recruiterId: user.id,
          content: content,
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Could not save the activity.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(switch ((widget.existing != null, widget.interview)) {
        (true, true) => 'Edit interview',
        (true, false) => 'Edit note',
        (false, true) => 'Schedule interview',
        (false, false) => 'Add note',
      }),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.jobTitle),
          if (widget.interview) ...[
            TextButton.icon(
              onPressed: _saving ? null : _pickDate,
              icon: const Icon(Icons.event),
              label: Text(
                _scheduled == null
                    ? 'Choose date and time'
                    : DateFormat.yMMMd().add_jm().format(_scheduled!),
              ),
            ),
            DropdownButtonFormField<InterviewMode>(
              initialValue: _mode,
              decoration: const InputDecoration(labelText: 'Interview type'),
              items: const [
                DropdownMenuItem(
                  value: InterviewMode.online,
                  child: Text('Online'),
                ),
                DropdownMenuItem(
                  value: InterviewMode.onsite,
                  child: Text('Onsite'),
                ),
              ],
              onChanged: _saving
                  ? null
                  : (mode) => setState(() => _mode = mode!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _reminder ?? 0,
              decoration: const InputDecoration(labelText: 'Remind me'),
              items: const [
                DropdownMenuItem(value: 0, child: Text('Off')),
                DropdownMenuItem(value: 15, child: Text('15 minutes before')),
                DropdownMenuItem(value: 60, child: Text('1 hour before')),
                DropdownMenuItem(value: 1440, child: Text('1 day before')),
              ],
              onChanged: _saving
                  ? null
                  : (value) =>
                        setState(() => _reminder = value == 0 ? null : value),
            ),
            if (_reminder != null)
              FutureBuilder<ReminderAvailability>(
                future: _availability,
                builder: (context, snapshot) {
                  final status = snapshot.data;
                  if (snapshot.hasError)
                    return const Text('Reminder status unavailable.');
                  if (status == null || status == ReminderAvailability.exact) {
                    return const SizedBox.shrink();
                  }
                  return TextButton(
                    onPressed: _saving
                        ? null
                        : () async {
                            final reminders = ref.read(
                              interviewRemindersProvider,
                            );
                            try {
                              await reminders.requestPermission(status);
                            } catch (_) {
                              // Saving the interview remains available.
                            }
                            if (mounted) {
                              ref.invalidate(reminderSyncProvider);
                              setState(
                                () => _availability = reminders.availability(),
                              );
                            }
                          },
                    child: Text(
                      status == ReminderAvailability.disabled
                          ? 'Enable interview notifications'
                          : 'Reminders may be delayed. Allow precise timing',
                    ),
                  );
                },
              ),
            if (_reminder case final int minutes)
              if (_scheduled
                      ?.subtract(Duration(minutes: minutes))
                      .isBefore(DateTime.now()) ??
                  false)
                const Text('The selected reminder time has already passed.'),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _content,
            enabled: !_saving,
            minLines: 2,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: widget.interview
                  ? 'Details (optional)'
                  : 'Note or evaluation',
              errorText: _error,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
