import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/enums.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../job_labels.dart';
import '../jobs_controller.dart';

class JobFormPage extends ConsumerStatefulWidget {
  const JobFormPage({super.key, this.jobId});

  /// Null means a new job; otherwise the job being edited.
  final int? jobId;

  @override
  ConsumerState<JobFormPage> createState() => _JobFormPageState();
}

class _JobFormPageState extends ConsumerState<JobFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _departmentController = TextEditingController();
  final _descriptionController = TextEditingController();

  WorkType _workType = WorkType.fullTime;
  late bool _loading;
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.jobId != null;

  @override
  void initState() {
    super.initState();
    _loading = _isEdit;
    if (_isEdit) _load();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _departmentController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final job = await ref.read(jobsRepositoryProvider).findById(widget.jobId!);
    if (!mounted) return;

    if (job == null) {
      context.pop();
      return;
    }

    setState(() {
      _titleController.text = job.title;
      _departmentController.text = job.department;
      _descriptionController.text = job.description;
      _workType = job.workType;
      _loading = false;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    final repo = ref.read(jobsRepositoryProvider);
    try {
      if (_isEdit) {
        await repo.update(
          widget.jobId!,
          title: _titleController.text,
          department: _departmentController.text,
          workType: _workType,
          description: _descriptionController.text,
        );
      } else {
        final userId = ref.read(authControllerProvider).user!.id;
        await repo.create(
          createdBy: userId,
          title: _titleController.text,
          department: _departmentController.text,
          workType: _workType,
          description: _descriptionController.text,
        );
      }
      if (mounted) context.pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Could not save the job. Please try again.';
          _saving = false;
        });
      }
    }
  }

  String? _required(String? value, String message) =>
      (value == null || value.trim().isEmpty) ? message : null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit job' : 'New job')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Job title',
                        hintText: 'e.g. Frontend Developer',
                      ),
                      validator: (v) => _required(v, 'Enter the job title'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _departmentController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Department',
                        hintText: 'e.g. Engineering',
                      ),
                      validator: (v) => _required(v, 'Enter the department'),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<WorkType>(
                      initialValue: _workType,
                      decoration: const InputDecoration(labelText: 'Work type'),
                      items: [
                        for (final type in WorkType.values)
                          DropdownMenuItem(value: type, child: Text(type.label)),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _workType = value);
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      minLines: 5,
                      maxLines: 10,
                      keyboardType: TextInputType.multiline,
                      decoration: const InputDecoration(
                        labelText: 'Description and requirements',
                        alignLabelWithHint: true,
                      ),
                      validator: (v) => _required(v, 'Enter a description'),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        _error!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Save job'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}