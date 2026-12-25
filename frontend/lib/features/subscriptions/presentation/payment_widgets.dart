import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_radius.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/payment.dart';
import '../domain/subscription.dart';

/// "1,250 ج.م" — piastres shown only when there are any.
String paymentMoney(AppLocalizations l10n, int minor) => l10n.moneyEgp(
  NumberFormat(
    minor % 100 == 0 ? '#,##0' : '#,##0.00',
    'en',
  ).format(minor / 100),
);

String paymentMethodLabel(AppLocalizations l10n, PaymentMethod method) =>
    switch (method) {
      PaymentMethod.cash => l10n.paymentMethodCash,
      PaymentMethod.instapay => l10n.paymentMethodInstapay,
      PaymentMethod.vodafoneCash => l10n.paymentMethodVodafone,
      PaymentMethod.bankTransfer => l10n.paymentMethodBank,
    };

String cancelReasonLabel(AppLocalizations l10n, PaymentCancelReason reason) =>
    switch (reason) {
      PaymentCancelReason.duplicate => l10n.paymentReasonDuplicate,
      PaymentCancelReason.wrongAmount => l10n.paymentReasonAmount,
      PaymentCancelReason.refunded => l10n.paymentReasonRefunded,
      PaymentCancelReason.other => l10n.paymentReasonOther,
    };

/// Money still owed, readable as text in either theme.
Color owedColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFFFBBF24)
    : const Color(0xFFB45309);

Future<void> openWhatsApp(String phone, String message) => launchUrl(
  Uri.parse('https://wa.me/$phone?text=${Uri.encodeComponent(message)}'),
  mode: LaunchMode.externalApplication,
);

/// How much of a subscription is paid.
class PaidProgress extends StatelessWidget {
  const PaidProgress({super.key, required this.subscription});

  final PlayerSubscription subscription;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadius.pill),
    child: LinearProgressIndicator(
      minHeight: 8,
      value: subscription.amountMinor == 0
          ? 1
          : (subscription.paidMinor / subscription.amountMinor).clamp(0, 1),
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
    ),
  );
}

/// Every payment of [subscription], newest first, then the balance from
/// before payments were recorded. [onCancel] is given only to the club.
class PaymentRows extends StatelessWidget {
  const PaymentRows({
    super.key,
    required this.subscription,
    required this.onReceipt,
    this.onCancel,
  });

  final PlayerSubscription subscription;
  final ValueChanged<SubscriptionPayment> onReceipt;
  final ValueChanged<SubscriptionPayment>? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final payments = subscription.payments;
    if (payments.isEmpty && subscription.openingMinor <= 0) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(l10n.paymentsListEmpty),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final payment in payments) ...[
          const Divider(height: 24),
          _PaymentRow(
            payment: payment,
            onReceipt: () => onReceipt(payment),
            onCancel: onCancel == null || payment.cancelled
                ? null
                : () => onCancel!(payment),
          ),
        ],
        if (subscription.openingMinor > 0) ...[
          const Divider(height: 24),
          _AmountLine(
            amount: paymentMoney(l10n, subscription.openingMinor),
            label: l10n.paymentOpening,
          ),
          Text(
            l10n.paymentOpeningHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

class _AmountLine extends StatelessWidget {
  const _AmountLine({
    required this.amount,
    required this.label,
    this.struck = false,
  });

  final String amount;
  final String label;
  final bool struck;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: amount,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        TextSpan(text: '  $label'),
      ],
    ),
    style: struck
        ? TextStyle(
            decoration: TextDecoration.lineThrough,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          )
        : null,
  );
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({
    required this.payment,
    required this.onReceipt,
    required this.onCancel,
  });

  final SubscriptionPayment payment;
  final VoidCallback onReceipt;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final reason = payment.cancelReason;
    final receiver = payment.receivedByName;
    final note = payment.note;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AmountLine(
          amount: paymentMoney(l10n, payment.amountMinor),
          label: paymentMethodLabel(l10n, payment.method),
          struck: payment.cancelled,
        ),
        Text(
          [
            displayDate(payment.paidOn),
            if (receiver != null) l10n.paymentReceivedBy(receiver),
          ].join(' · '),
          style: theme.textTheme.bodySmall,
        ),
        if (note != null && note.isNotEmpty)
          Text(note, style: theme.textTheme.bodySmall),
        if (reason != null)
          Text(
            l10n.paymentCancelledBecause(cancelReasonLabel(l10n, reason)),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            OutlinedButton.icon(
              onPressed: onReceipt,
              icon: const Icon(Icons.receipt_long_outlined, size: 18),
              label: Text(l10n.paymentReceiptNo(payment.receiptNumber)),
            ),
            if (onCancel != null)
              TextButton(
                onPressed: onCancel,
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                child: Text(l10n.paymentCancel),
              ),
          ],
        ),
      ],
    );
  }
}
