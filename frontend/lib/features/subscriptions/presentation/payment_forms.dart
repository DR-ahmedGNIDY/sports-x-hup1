import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_radius.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/subscriptions_controllers.dart';
import '../data/subscriptions_repository.dart';
import '../domain/payment.dart';
import '../domain/subscription.dart';
import 'payment_receipt.dart';
import 'payment_widgets.dart';
import 'subscription_form.dart';

/// Records a payment against one subscription, then opens its receipt.
Future<void> recordPayment(
  BuildContext context, {
  required String subscriptionId,
  required String playerUserId,
  required String playerName,
  required int remainingMinor,
  required ReceiptClub club,
  String? recordingAs,
  String? whatsAppPhone,
}) async {
  final recorded = await showModalBottomSheet<RecordedPayment>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _PaymentForm(
      subscriptionId: subscriptionId,
      playerUserId: playerUserId,
      playerName: playerName,
      remainingMinor: remainingMinor,
      recordingAs: recordingAs,
    ),
  );
  if (recorded == null || !context.mounted) return;
  await showReceipt(
    context,
    ReceiptData(
      club: club,
      playerName: playerName,
      subscription: recorded.subscription,
      payment: recorded.payment,
      whatsAppPhone: whatsAppPhone,
    ),
  );
}

class _PaymentForm extends ConsumerStatefulWidget {
  const _PaymentForm({
    required this.subscriptionId,
    required this.playerUserId,
    required this.playerName,
    required this.remainingMinor,
    this.recordingAs,
  });

  final String subscriptionId;
  final String playerUserId;
  final String playerName;
  final int remainingMinor;
  final String? recordingAs;

  @override
  ConsumerState<_PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends ConsumerState<_PaymentForm> {
  late final _amount = TextEditingController(
    text: majorFrom(widget.remainingMinor),
  );
  final _note = TextEditingController();
  PaymentMethod _method = PaymentMethod.cash;
  DateTime _paidOn = DateTime.now();
  bool _saving = false;
  String? _error;

  /// One per opened form: saving again after a lost connection sends the
  /// same one, and the server answers with the payment it already has.
  final _requestId = List.generate(
    32,
    (_) => Random.secure().nextInt(16).toRadixString(16),
  ).join();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  int get _minor => minorFrom(_amount.text) ?? 0;
  bool get _valid => _minor > 0 && _minor <= widget.remainingMinor;

  void _setAmount(int minor) => setState(() => _amount.text = majorFrom(minor));

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _paidOn,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _paidOn = picked);
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final note = _note.text.trim();
    try {
      final recorded = await ref
          .read(subscriptionsRepositoryProvider)
          .recordPayment(widget.subscriptionId, {
            'amountMinor': _minor,
            'method': _method.wireValue,
            'paidOn': isoDateOf(_paidOn),
            if (note.isNotEmpty) 'note': note,
            'requestId': _requestId,
          });
      if (!mounted) return;
      refreshPlayerSubscriptions(ref, widget.playerUserId);
      Navigator.of(context).pop(recorded);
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
    final due = widget.remainingMinor;
    final date = displayDate(isoDateOf(_paidOn));
    final recordingAs = widget.recordingAs;
    final hint = _minor > due
        ? l10n.paymentHintTooMuch(paymentMoney(l10n, due))
        : _minor <= 0
        ? l10n.paymentHintEmpty
        : _minor == due
        ? l10n.paymentHintSettles
        : l10n.paymentHintLeaves(paymentMoney(l10n, due - _minor));

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.paymentFormTitle, style: theme.textTheme.titleLarge),
          Text(
            l10n.paymentFormOwes(widget.playerName, paymentMoney(l10n, due)),
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amount,
            onChanged: (_) => setState(() {}),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            style: theme.textTheme.headlineSmall,
            decoration: InputDecoration(
              labelText: l10n.paymentAmount,
              helperText: _valid ? hint : null,
              errorText: _valid ? null : hint,
              helperMaxLines: 3,
              errorMaxLines: 3,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                label: Text(l10n.paymentAllLeft),
                onPressed: () => _setAmount(due),
              ),
              if (due >= 2)
                ActionChip(
                  label: Text(l10n.paymentHalfLeft),
                  onPressed: () => _setAmount(due ~/ 2),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(l10n.paymentMethodLabel, style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final method in PaymentMethod.values)
                ChoiceChip(
                  label: Text(paymentMethodLabel(l10n, method)),
                  selected: _method == method,
                  onSelected: (_) => setState(() => _method = method),
                ),
            ],
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: _pickDate,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.paymentDate,
                suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
              ),
              child: Text(
                DateUtils.isSameDay(_paidOn, DateTime.now())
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
              hintText: l10n.paymentNoteHint,
            ),
          ),
          if (recordingAs != null)
            Text(
              l10n.paymentRecordingAs(recordingAs),
              style: theme.textTheme.bodySmall,
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _saving || !_valid ? null : _save,
            child: _saving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.paymentSave),
          ),
        ],
      ),
    );
  }
}

/// Asks why, shows what it does to the totals, then cancels.
Future<void> cancelPayment(
  BuildContext context, {
  required PlayerSubscription subscription,
  required SubscriptionPayment payment,
  required String playerUserId,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _CancelForm(
    subscription: subscription,
    payment: payment,
    playerUserId: playerUserId,
  ),
);

class _CancelForm extends ConsumerStatefulWidget {
  const _CancelForm({
    required this.subscription,
    required this.payment,
    required this.playerUserId,
  });

  final PlayerSubscription subscription;
  final SubscriptionPayment payment;
  final String playerUserId;

  @override
  ConsumerState<_CancelForm> createState() => _CancelFormState();
}

class _CancelFormState extends ConsumerState<_CancelForm> {
  PaymentCancelReason? _reason;
  bool _saving = false;
  String? _error;

  Future<void> _cancel(PaymentCancelReason reason) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(subscriptionsRepositoryProvider)
          .cancelPayment(widget.subscription.id, widget.payment.id, reason);
      if (!mounted) return;
      refreshPlayerSubscriptions(ref, widget.playerUserId);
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
    final _CancelForm(:payment, :subscription) = widget;
    final reason = _reason;
    final paid = subscription.paidMinor;
    final left = subscription.remainingMinor;

    Widget change(String label, int from, int to, Color? color) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('$label:'),
          Text(paymentMoney(l10n, from)),
          // Mirrors itself in Arabic, so it always points at the new value.
          Icon(
            Icons.arrow_forward,
            size: 16,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          Text(
            paymentMoney(l10n, to),
            style: TextStyle(fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.paymentCancel, style: theme.textTheme.titleLarge),
          Text(
            [
              paymentMoney(l10n, payment.amountMinor),
              paymentMethodLabel(l10n, payment.method),
              displayDate(payment.paidOn),
              l10n.paymentReceiptNo(payment.receiptNumber),
            ].join(' · '),
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          Text(l10n.paymentCancelReason, style: theme.textTheme.labelLarge),
          RadioGroup<PaymentCancelReason>(
            groupValue: reason,
            onChanged: (value) => setState(() => _reason = value),
            child: Column(
              children: [
                for (final option in PaymentCancelReason.values)
                  RadioListTile<PaymentCancelReason>(
                    contentPadding: EdgeInsets.zero,
                    value: option,
                    title: Text(cancelReasonLabel(l10n, option)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.paymentAfterCancel,
                  style: theme.textTheme.titleSmall,
                ),
                change(
                  l10n.paymentsPaid,
                  paid,
                  paid - payment.amountMinor,
                  null,
                ),
                change(
                  l10n.paymentsOwes,
                  left,
                  left + payment.amountMinor,
                  owedColor(context),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.paymentCancelNote(payment.receiptNumber),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _saving || reason == null ? null : () => _cancel(reason),
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            child: Text(l10n.paymentCancel),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            child: Text(l10n.paymentBack),
          ),
        ],
      ),
    );
  }
}
