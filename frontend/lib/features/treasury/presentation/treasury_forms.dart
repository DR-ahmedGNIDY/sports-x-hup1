import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../subscriptions/domain/payment.dart';
import '../../subscriptions/domain/subscription.dart'
    show displayDate, isoDateOf;
import '../../subscriptions/presentation/payment_widgets.dart';
import '../../subscriptions/presentation/subscription_form.dart' show minorFrom;
import '../application/treasury_providers.dart';
import '../data/treasury_repository.dart';
import '../domain/treasury.dart';
import 'treasury_widgets.dart';

Future<void> _sheet(BuildContext context, Widget child) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => child,
    );

Future<void> recordTreasuryEntry(BuildContext context) =>
    _sheet(context, const _EntryForm());

Future<void> showTreasuryEntry(BuildContext context, TreasuryEntry entry) =>
    _sheet(context, _EntryDetails(entry: entry));

class _SheetBody extends StatelessWidget {
  const _SheetBody({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      MediaQuery.viewInsetsOf(context).bottom + 20,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class _ErrorLine extends StatelessWidget {
  const _ErrorLine(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(
      message,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );
}

class _EntryForm extends ConsumerStatefulWidget {
  const _EntryForm();

  @override
  ConsumerState<_EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends ConsumerState<_EntryForm> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  TreasuryKind _kind = TreasuryKind.expense;
  TreasuryCategory? _category;
  PaymentMethod _method = PaymentMethod.cash;
  DateTime _date = DateTime.now();
  bool _saving = false;
  String? _error;

  /// One per opened form, so saving again after a lost connection is safe.
  final _requestId = newRequestId();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  int get _minor => minorFrom(_amount.text) ?? 0;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save(TreasuryCategory category) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final note = _note.text.trim();
    try {
      await ref.read(treasuryRepositoryProvider).record({
        'kind': _kind.wireValue,
        'category': category.wireValue,
        'amountMinor': _minor,
        'method': _method.wireValue,
        'date': isoDateOf(_date),
        if (note.isNotEmpty) 'note': note,
        'requestId': _requestId,
      });
      if (!mounted) return;
      refreshTreasury(ref);
      Navigator.of(context).pop();
    } on AppException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final category = _category;
    final date = displayDate(isoDateOf(_date));

    Widget chips(List<Widget> children) =>
        Wrap(spacing: 8, runSpacing: 8, children: children);

    return _SheetBody(
      children: [
        Text(l10n.treasuryNewEntry, style: theme.textTheme.titleLarge),
        const SizedBox(height: 16),
        chips([
          for (final kind in TreasuryKind.values)
            ChoiceChip(
              label: Text(treasuryKindLabel(l10n, kind)),
              selected: _kind == kind,
              onSelected: (_) => setState(() {
                if (_kind != kind) _category = null;
                _kind = kind;
              }),
            ),
        ]),
        const SizedBox(height: 16),
        TextField(
          controller: _amount,
          onChanged: (_) => setState(() {}),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          style: theme.textTheme.headlineSmall,
          decoration: InputDecoration(labelText: l10n.paymentAmount),
        ),
        const SizedBox(height: 16),
        Text(l10n.treasuryCategory, style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        chips([
          for (final option in TreasuryCategory.of(_kind))
            ChoiceChip(
              label: Text(treasuryCategoryLabel(l10n, option)),
              selected: category == option,
              onSelected: (_) => setState(() => _category = option),
            ),
        ]),
        const SizedBox(height: 16),
        Text(l10n.treasuryMethod, style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        chips([
          for (final method in PaymentMethod.values)
            ChoiceChip(
              label: Text(paymentMethodLabel(l10n, method)),
              selected: _method == method,
              onSelected: (_) => setState(() => _method = method),
            ),
        ]),
        const SizedBox(height: 16),
        InkWell(
          onTap: _pickDate,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: l10n.receiptDate,
              suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
            ),
            child: Text(
              DateUtils.isSameDay(_date, DateTime.now())
                  ? l10n.paymentDateToday(date)
                  : date,
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _note,
          maxLength: 200,
          decoration: InputDecoration(
            labelText: l10n.paymentNote,
            hintText: l10n.treasuryNoteHint,
          ),
        ),
        if (_error != null) _ErrorLine(_error!),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _saving || _minor <= 0 || category == null
              ? null
              : () => _save(category),
          child: _saving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  _kind == TreasuryKind.expense
                      ? l10n.treasurySaveExpense
                      : l10n.treasurySaveIncome,
                ),
        ),
      ],
    );
  }
}

class _EntryDetails extends ConsumerStatefulWidget {
  const _EntryDetails({required this.entry});

  final TreasuryEntry entry;

  @override
  ConsumerState<_EntryDetails> createState() => _EntryDetailsState();
}

class _EntryDetailsState extends ConsumerState<_EntryDetails> {
  final _reason = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _cancel() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(treasuryRepositoryProvider)
          .cancel(widget.entry.id, _reason.text.trim());
      if (!mounted) return;
      refreshTreasury(ref);
      Navigator.of(context).pop();
    } on AppException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final entry = widget.entry;
    final note = entry.note;
    final out = entry.kind == TreasuryKind.expense;

    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(width: 16),
          Expanded(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );

    return _SheetBody(
      children: [
        Text(
          treasuryCategoryLabel(l10n, entry.category),
          style: theme.textTheme.titleLarge,
        ),
        Text(
          treasuryKindLabel(l10n, entry.kind),
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Text(
          signedMoney(l10n, out ? -entry.amountMinor : entry.amountMinor),
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: entry.cancelled
                ? theme.colorScheme.onSurfaceVariant
                : flowColor(context, out: out),
            decoration: entry.cancelled ? TextDecoration.lineThrough : null,
          ),
        ),
        const SizedBox(height: 8),
        row(l10n.receiptDate, displayDate(entry.date)),
        row(l10n.treasuryMethod, paymentMethodLabel(l10n, entry.method)),
        if (note != null && note.isNotEmpty) row(l10n.treasuryNote, note),
        if (entry.cancelled)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.paymentCancelledBecause(entry.cancelReason ?? ''),
              style: TextStyle(color: theme.colorScheme.error),
            ),
          )
        else ...[
          const Divider(height: 32),
          Text(l10n.treasuryWrongTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(l10n.treasuryWrongBody, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          TextField(
            controller: _reason,
            maxLength: 200,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.paymentCancelReason,
              hintText: l10n.treasuryCancelHint,
            ),
          ),
          if (_error != null) _ErrorLine(_error!),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _saving || _reason.text.trim().isEmpty ? null : _cancel,
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            child: Text(l10n.treasuryCancel),
          ),
        ],
      ],
    );
  }
}
