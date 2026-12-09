import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';

final interviewEvaluationProvider = StreamProvider.autoDispose
    .family<InterviewEvaluation?, int>((ref, id) {
      final db = ref.watch(databaseProvider);
      return (db.select(
        db.interviewEvaluations,
      )..where((row) => row.interviewId.equals(id))).watchSingleOrNull();
    });

Future<void> openEvaluation(BuildContext context, int id) => showDialog<void>(
  context: context,
  builder: (_) => Consumer(
    builder: (context, ref, _) => ref
        .watch(interviewEvaluationProvider(id))
        .when(
          loading: () => const AlertDialog(content: LinearProgressIndicator()),
          error: (_, _) => const AlertDialog(
            content: Text('Could not load the evaluation.'),
          ),
          data: (evaluation) => _EvaluationForm(id: id, evaluation: evaluation),
        ),
  ),
);

class _EvaluationForm extends ConsumerStatefulWidget {
  const _EvaluationForm({required this.id, this.evaluation});

  final int id;
  final InterviewEvaluation? evaluation;

  @override
  ConsumerState<_EvaluationForm> createState() => _EvaluationFormState();
}

class _EvaluationFormState extends ConsumerState<_EvaluationForm> {
  static const _recommendations = ['Advance', 'Hold', 'Reject'];
  late final _skills = TextEditingController(text: widget.evaluation?.skills);
  late final _strengths = TextEditingController(
    text: widget.evaluation?.strengths,
  );
  late final _notes = TextEditingController(text: widget.evaluation?.notes);
  late String _recommendation =
      widget.evaluation?.recommendation ?? _recommendations.first;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _skills.dispose();
    _strengths.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_skills.text.trim().isEmpty) {
      setState(
        () => _error = 'Enter the skills assessed during the interview.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final db = ref.read(databaseProvider);
    try {
      await db
          .into(db.interviewEvaluations)
          .insertOnConflictUpdate(
            InterviewEvaluationsCompanion.insert(
              interviewId: Value(widget.id),
              skills: _skills.text.trim(),
              strengths: _strengths.text.trim(),
              notes: _notes.text.trim(),
              recommendation: _recommendation,
            ),
          );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted)
        setState(() {
          _saving = false;
          _error = 'Could not save the evaluation.';
        });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Interview evaluation'),
    scrollable: true,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final field in [
          (label: 'Skills assessed', controller: _skills),
          (label: 'Strengths', controller: _strengths),
          (label: 'Notes', controller: _notes),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              controller: field.controller,
              enabled: !_saving,
              decoration: InputDecoration(labelText: field.label),
              maxLines: 3,
              minLines: 1,
            ),
          ),
        DropdownButtonFormField<String>(
          initialValue: _recommendation,
          decoration: const InputDecoration(labelText: 'Recommendation'),
          items: [
            for (final option in _recommendations)
              DropdownMenuItem(value: option, child: Text(option)),
          ],
          onChanged: _saving
              ? null
              : (value) => setState(() => _recommendation = value!),
        ),
        if (_error != null)
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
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
        child: const Text('Save evaluation'),
      ),
    ],
  );
}
