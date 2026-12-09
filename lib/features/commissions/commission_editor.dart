import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/database/app_database.dart';
import '../../core/database/enums.dart';
import 'commissions_repository.dart';

Future<void> editCommission(BuildContext context, Application application) =>
    showDialog<void>(
      context: context,
      builder: (_) => _CommissionEditor(application: application),
    );

enum _Method { none, fixed, percentage }

class _CommissionEditor extends ConsumerStatefulWidget {
  const _CommissionEditor({required this.application});

  final Application application;

  @override
  ConsumerState<_CommissionEditor> createState() => _CommissionEditorState();
}

class _CommissionEditorState extends ConsumerState<_CommissionEditor> {
  late final _fixed = TextEditingController(
    text: _decimal(widget.application.commissionMinor),
  );
  late final _salary = TextEditingController(
    text: _decimal(widget.application.offerSalaryMinor),
  );
  late final _percentage = TextEditingController(
    text: _decimal(widget.application.commissionBasisPoints),
  );
  late _Method _method = widget.application.commissionBasisPoints != null
      ? _Method.percentage
      : widget.application.commissionMinor != null
      ? _Method.fixed
      : _Method.none;
  late String _currency =
      widget.application.commissionCurrency ?? commissionCurrencies.first;
  late DateTime _applied = widget.application.appliedAt.toLocal();
  late bool _paid = widget.application.commissionPaidAt != null;
  bool _saving = false;
  String? _error;

  String _decimal(int? value) =>
      value == null ? '' : (value / 100).toStringAsFixed(2);

  int? _minor(String text) {
    final cleaned = text.trim().replaceAll(',', '.');
    if (!RegExp(r'^\d{1,10}(\.\d{1,2})?$').hasMatch(cleaned)) return null;
    final parts = cleaned.split('.');
    return int.parse(parts.first) * 100 +
        (parts.length == 1 ? 0 : int.parse(parts.last.padRight(2, '0')));
  }

  @override
  void dispose() {
    _fixed.dispose();
    _salary.dispose();
    _percentage.dispose();
    super.dispose();
  }

  Future<void> _editApplied() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _applied.isAfter(now) ? now : _applied,
      firstDate: DateTime(_applied.year < 1900 ? _applied.year : 1900),
      lastDate: now,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_applied),
    );
    if (time != null && mounted) {
      setState(
        () => _applied = DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        ),
      );
    }
  }

  Future<void> _save() async {
    final fixed = _method == _Method.fixed ? _minor(_fixed.text) : null;
    final salary = _method == _Method.percentage ? _minor(_salary.text) : null;
    final rate = _method == _Method.percentage
        ? _minor(_percentage.text)
        : null;
    if ((_method == _Method.fixed && fixed == null) ||
        (_method == _Method.percentage &&
            (salary == null ||
                salary <= 0 ||
                rate == null ||
                rate <= 0 ||
                rate > 10000))) {
      setState(
        () => _error =
            'Enter a valid amount or a salary and percentage up to 100%.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(commissionsRepositoryProvider)
          .save(
            applicationId: widget.application.id,
            appliedAt: _applied,
            currency: _currency,
            fixedMinor: fixed,
            salaryMinor: salary,
            basisPoints: rate,
            paid: _paid && _method != _Method.none,
          );
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted)
        setState(() {
          _saving = false;
          _error = error is FormatException
              ? error.message
              : 'Could not save the application details.';
        });
    }
  }

  Widget _amountField(
    TextEditingController controller,
    String label,
    bool enabled,
  ) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
      onChanged: (_) => setState(() {}),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final lockAmounts =
        _saving || (_paid && widget.application.commissionPaidAt != null);
    final salary = _minor(_salary.text);
    final rate = _minor(_percentage.text);
    final amount = _method == _Method.fixed
        ? _minor(_fixed.text)
        : salary != null && rate != null && rate <= 10000
        ? ((salary * rate) + 5000) ~/ 10000
        : null;
    return AlertDialog(
      title: const Text('Application & commission'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextButton.icon(
            icon: const Icon(Icons.event_outlined),
            label: Text(
              'Applied ${DateFormat.yMMMd().add_jm().format(_applied)}',
            ),
            onPressed: _saving ? null : _editApplied,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<_Method>(
            initialValue: _method,
            decoration: const InputDecoration(labelText: 'Commission method'),
            items: const [
              DropdownMenuItem(
                value: _Method.none,
                child: Text('No commission'),
              ),
              DropdownMenuItem(
                value: _Method.fixed,
                child: Text('Fixed amount'),
              ),
              DropdownMenuItem(
                value: _Method.percentage,
                child: Text('Percentage of salary'),
              ),
            ],
            onChanged: lockAmounts
                ? null
                : (value) => setState(() => _method = value!),
          ),
          if (_method != _Method.none) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _currency,
              decoration: const InputDecoration(labelText: 'Currency'),
              items: [
                for (final currency in commissionCurrencies)
                  DropdownMenuItem(value: currency, child: Text(currency)),
              ],
              onChanged: lockAmounts
                  ? null
                  : (value) => setState(() => _currency = value!),
            ),
            if (_method == _Method.fixed)
              _amountField(_fixed, 'Commission amount', !lockAmounts),
            if (_method == _Method.percentage) ...[
              _amountField(
                _salary,
                'Offer salary used for commission',
                !lockAmounts,
              ),
              _amountField(_percentage, 'Commission percentage', !lockAmounts),
            ],
            if (amount != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(commissionMoney(amount, _currency)),
              ),
            if (widget.application.stage == ApplicationStage.hired ||
                widget.application.commissionPaidAt != null)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Payment received'),
                value: _paid,
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _paid = value),
              )
            else
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Commission becomes due once the candidate is hired.',
                ),
              ),
          ],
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
          child: const Text('Save'),
        ),
      ],
    );
  }
}
