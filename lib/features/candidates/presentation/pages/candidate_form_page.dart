import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/enums.dart';
import '../../data/candidates_repository.dart';
import '../../data/resume_storage.dart';
import '../candidate_labels.dart';
import '../candidates_controller.dart';

class CandidateFormPage extends ConsumerStatefulWidget {
  const CandidateFormPage({super.key, this.candidateId, this.jobId});

  /// Null means a new candidate; otherwise the candidate being edited.
  final int? candidateId;
  final int? jobId;

  @override
  ConsumerState<CandidateFormPage> createState() => _CandidateFormPageState();
}

class _CandidateFormPageState extends ConsumerState<CandidateFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _titleController = TextEditingController();
  final _skillsController = TextEditingController();
  final _resumeController = TextEditingController();
  final _resumeStorage = ResumeStorage();
  PlatformFile? _pickedPdf;
  String? _originalFile;
  bool _keepFile = false;

  CandidateSource _source = CandidateSource.linkedin;
  late bool _loading;
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.candidateId != null;

  @override
  void initState() {
    super.initState();
    _loading = _isEdit;
    if (_isEdit) _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _titleController.dispose();
    _skillsController.dispose();
    _resumeController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final candidate = await ref
        .read(candidatesRepositoryProvider)
        .findById(widget.candidateId!);
    if (!mounted) return;

    if (candidate == null) {
      context.pop();
      return;
    }

    setState(() {
      _nameController.text = candidate.fullName;
      _emailController.text = candidate.email;
      _phoneController.text = candidate.phone ?? '';
      _titleController.text = candidate.currentTitle ?? '';
      _originalFile = candidate.resumeFile;
      _keepFile = _originalFile != null;
      _skillsController.text = splitSkills(candidate.skills).join(', ');
      _resumeController.text = candidate.resumeUrl ?? '';
      _source = candidate.source;
      _loading = false;
    });
  }

  Future<void> _pickPdf() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (!mounted || files.isEmpty) return;
      if (files.single.path == null) throw const FormatException();
      setState(() {
        _pickedPdf = files.single;
        _keepFile = false;
        _resumeController.clear();
        _error = null;
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not select a PDF.');
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    final repo = ref.read(candidatesRepositoryProvider);
    String? imported;
    try {
      final selection = _pickedPdf;
      if (selection != null) {
        imported = await _resumeStorage.importPdf(selection.path!);
      }
      final resumeFile = imported ?? (_keepFile ? _originalFile : null);
      if (_isEdit) {
        await repo.update(
          widget.candidateId!,
          fullName: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          currentTitle: _titleController.text,
          resumeFile: resumeFile,
          skills: _skillsController.text,
          resumeUrl: _resumeController.text,
          source: _source,
        );
      } else {
        await repo.create(
          fullName: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          currentTitle: _titleController.text,
          resumeFile: resumeFile,
          jobId: widget.jobId,
          skills: _skillsController.text,
          resumeUrl: _resumeController.text,
          source: _source,
        );
      }
      if (_originalFile != resumeFile) {
        await _resumeStorage.remove(_originalFile);
      }
    } on CandidateException catch (e) {
      await _resumeStorage.remove(imported);
      if (mounted) {
        setState(() {
          _error = e.message;
          _saving = false;
        });
      }
      return;
    } catch (e) {
      await _resumeStorage.remove(imported);
      if (mounted) {
        setState(() {
          _error = e is FormatException
              ? e.message
              : 'Could not save the candidate. Please try again.';
          _saving = false;
        });
      }
      return;
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit candidate' : 'New candidate')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: AbsorbPointer(
                absorbing: _saving,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Full name',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter the name'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: (value) {
                          final v = value?.trim() ?? '';
                          final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(v);
                          return valid ? null : 'Enter a valid email';
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Phone (optional)',
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _skillsController,
                        minLines: 1,
                        maxLines: 3,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Skills',
                          hintText: 'Flutter, Dart, SQL',
                          helperText: 'Separate skills with commas',
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Current job title (optional)',
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_pickedPdf != null || _keepFile)
                        ListTile(
                          title: Text(_pickedPdf?.name ?? 'Saved PDF'),
                          trailing: IconButton(
                            tooltip: 'Remove PDF',
                            onPressed: () => setState(() {
                              _keepFile = false;
                              _pickedPdf = null;
                            }),
                            icon: const Icon(Icons.close),
                          ),
                        ),
                      OutlinedButton.icon(
                        onPressed: _pickPdf,
                        icon: const Icon(Icons.attach_file),
                        label: const Text('Choose PDF'),
                      ),
                      TextFormField(
                        controller: _resumeController,
                        enabled: _pickedPdf == null && !_keepFile,
                        keyboardType: TextInputType.url,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Resume link (optional)',
                          hintText: 'https://...',
                        ),
                        validator: (value) {
                          final v = value?.trim() ?? '';
                          if (v.isEmpty) return null;
                          return resumeLink(v) != null
                              ? null
                              : 'The link must start with http:// or https://';
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<CandidateSource>(
                        initialValue: _source,
                        decoration: const InputDecoration(labelText: 'Source'),
                        items: [
                          for (final item in CandidateSource.values)
                            DropdownMenuItem(
                              value: item,
                              child: Text(item.label),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _source = value);
                        },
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
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Save candidate'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
