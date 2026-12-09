import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../auth/presentation/auth_controller.dart';
import 'recruitment_backup.dart';

class BackupPage extends ConsumerStatefulWidget {
  const BackupPage({super.key});

  @override
  ConsumerState<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends ConsumerState<BackupPage> {
  final _password = TextEditingController();
  bool _busy = false;
  String? _status;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _run({required bool restore}) async {
    final password = _password.text;
    if (password.length < 8) {
      setState(
        () => _status = 'Enter a backup password with at least 8 characters.',
      );
      return;
    }
    final backup = ref.read(recruitmentBackupProvider);
    final recruiter = ref.read(authControllerProvider).user;
    if (recruiter == null) return;
    final stamp = DateFormat('yyyyMMdd-HHmmss').format(DateTime.now());
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      if (!restore) {
        final saved = await FilePicker.saveFile(
          fileName: 'HR-Recruiter-$stamp.hrb',
          bytes: await backup.export(password),
        );
        if (mounted && saved != null)
          setState(() => _status = 'Encrypted backup saved.');
        return;
      }

      final files = await FilePicker.pickFiles(
        dialogTitle: 'Choose an HR Recruiter backup',
      );
      if (files.isEmpty) return;
      final path = files.single.path;
      if (path == null)
        throw const FormatException('Could not read the selected file.');
      final incoming = await backup.preview(path, password);
      if (!mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Replace recruitment data?'),
          content: Text(
            '${incoming.jobs.length} jobs · ${incoming.candidates.length} candidates\n'
            '${incoming.applications.length} applications · ${incoming.activities.length} activities\n'
            '${incoming.evaluations.length} evaluations · ${incoming.resumes.length} PDF files\n\n'
            'These records will replace this device’s recruitment data. Save an encrypted safety copy first.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Save copy & restore'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      final safetyCopy = await FilePicker.saveFile(
        fileName: 'HR-Recruiter-before-restore-$stamp.hrb',
        bytes: await backup.export(password),
      );
      if (safetyCopy == null || !mounted) return;
      await backup.replace(incoming, recruiter.id);
      if (mounted) {
        _password.clear();
        setState(
          () => _status =
              'Backup restored. The safety copy was saved separately.',
        );
      }
    } on FormatException catch (error) {
      if (mounted) setState(() => _status = error.message);
    } catch (_) {
      if (mounted)
        setState(
          () => _status = restore
              ? 'Could not restore the backup. Your current records are still available.'
              : 'Could not save the backup.',
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(title: const Text('Backup & Restore')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Save or restore recruitment data and stored PDF resumes. Keep the backup password to open the file later.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _password,
            enabled: !_busy,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            decoration: const InputDecoration(labelText: 'Backup password'),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _busy ? null : () => _run(restore: false),
            icon: const Icon(Icons.save_alt),
            label: const Text('Save backup'),
          ),
          OutlinedButton.icon(
            onPressed: _busy ? null : () => _run(restore: true),
            icon: const Icon(Icons.settings_backup_restore),
            label: const Text('Restore backup'),
          ),
          if (_busy) const LinearProgressIndicator(),
          if (_status != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_status!),
            ),
        ],
      ),
    ),
  );
}
