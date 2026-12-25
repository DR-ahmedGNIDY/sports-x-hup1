import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../training_groups/presentation/training_widgets.dart'
    show MonthPicker, constrainedPage, monthKey;
import '../application/subscriptions_controllers.dart';
import '../domain/payment.dart';
import '../domain/subscription.dart';
import 'payment_forms.dart';
import 'payment_receipt.dart';
import 'payment_widgets.dart';
import 'subscription_widgets.dart';

/// `/club/payments` — the month's takings (for the club) and everyone who
/// still owes.
class ClubPaymentsPage extends ConsumerStatefulWidget {
  const ClubPaymentsPage({super.key});

  @override
  ConsumerState<ClubPaymentsPage> createState() => _ClubPaymentsPageState();
}

class _ClubPaymentsPageState extends ConsumerState<ClubPaymentsPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final provider = clubPaymentsProvider(monthKey(_month));

    return RefreshIndicator(
      onRefresh: () => ref.refresh(provider.future),
      child: SubscriptionAsyncBody<ClubPayments>(
        value: ref.watch(provider),
        onRetry: () => ref.invalidate(provider),
        builder: (data) {
          final collected = data.collected;
          return constrainedPage(
            ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: data.dues.length + 1,
              itemBuilder: (context, index) {
                if (index > 0) {
                  return _DueCard(due: data.dues[index - 1], data: data);
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (collected != null) ...[
                      MonthPicker(
                        month: _month,
                        onChanged: (month) => setState(() => _month = month),
                      ),
                      _CollectedCard(
                        collected: collected,
                        remainingMinor: data.remainingMinor,
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (data.dues.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Text(
                          l10n.paymentsNoneOwing,
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          Text(
                            l10n.paymentsOwing(data.dues.length),
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            l10n.paymentsLargestFirst,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    const SizedBox(height: 8),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// A label with a sum under it.
class _Figure extends StatelessWidget {
  const _Figure(this.label, this.value, {this.style, this.color});

  final String label;
  final String value;
  final TextStyle? style;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.bodySmall),
        Text(
          value,
          style: (style ?? theme.textTheme.titleMedium)?.copyWith(
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _CollectedCard extends StatelessWidget {
  const _CollectedCard({required this.collected, required this.remainingMinor});

  final CollectedMoney collected;
  final int remainingMinor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 16,
              runSpacing: 8,
              children: [
                _Figure(
                  l10n.paymentsCollected,
                  paymentMoney(l10n, collected.totalMinor),
                  style: theme.textTheme.headlineMedium,
                ),
                _Figure(
                  l10n.paymentsRemaining,
                  paymentMoney(l10n, remainingMinor),
                  color: remainingMinor > 0 ? owedColor(context) : null,
                ),
              ],
            ),
            const Divider(height: 24),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 16,
              runSpacing: 8,
              children: [
                for (final method in PaymentMethod.values)
                  _Figure(
                    paymentMethodLabel(l10n, method),
                    paymentMoney(l10n, collected.byMethod[method] ?? 0),
                    style: theme.textTheme.titleSmall,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DueCard extends StatelessWidget {
  const _DueCard({required this.due, required this.data});

  final PaymentDue due;
  final ClubPayments data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final name = due.name.isEmpty ? l10n.unnamedPlayer : due.name;
    final phone = due.whatsAppPhone;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/club/payments/${due.playerUserId}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SubscriptionAvatar(name: name, photoUrl: due.photoUrl),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: theme.textTheme.titleSmall),
                        Text(
                          subscriptionEndLabel(l10n, due.status, due.endDate),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 130),
                    child: _Figure(
                      l10n.paymentsOwes,
                      paymentMoney(l10n, due.remainingMinor),
                      color: owedColor(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => recordPayment(
                        context,
                        subscriptionId: due.subscriptionId,
                        playerUserId: due.playerUserId,
                        playerName: name,
                        remainingMinor: due.remainingMinor,
                        club: data.club,
                        recordingAs: data.recordingAs,
                        whatsAppPhone: phone,
                      ),
                      child: Text(
                        l10n.paymentRecord,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  if (phone != null) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => openWhatsApp(
                          phone,
                          l10n.paymentRemindMessage(
                            name,
                            paymentMoney(l10n, due.remainingMinor),
                            data.club.name,
                          ),
                        ),
                        child: Text(
                          l10n.paymentRemind,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `/club/payments/:playerUserId` — each of the player's subscriptions with
/// its payments and receipts.
class PlayerPaymentsPage extends ConsumerWidget {
  const PlayerPaymentsPage({super.key, required this.playerUserId});

  final String playerUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final provider = playerPaymentsProvider(playerUserId);
    return SubscriptionAsyncBody<PlayerPayments>(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      builder: (data) {
        final detail = data.detail;
        final name = detail.name.isEmpty ? l10n.unnamedPlayer : detail.name;
        final anyCancelled = detail.history.any(
          (s) => s.payments.any((p) => p.cancelled),
        );
        return constrainedPage(
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  SubscriptionAvatar(name: name, photoUrl: detail.photoUrl),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(name, style: theme.textTheme.titleMedium),
                  ),
                  SubscriptionStatusChip(status: detail.status),
                ],
              ),
              const SizedBox(height: 16),
              if (detail.history.isEmpty) Text(l10n.paymentsNoSubscription),
              for (final subscription in detail.history)
                _SubscriptionCard(
                  subscription: subscription,
                  onRecord: () => recordPayment(
                    context,
                    subscriptionId: subscription.id,
                    playerUserId: playerUserId,
                    playerName: name,
                    remainingMinor: subscription.remainingMinor,
                    club: data.club,
                    recordingAs: data.recordingAs,
                    whatsAppPhone: detail.whatsAppPhone,
                  ),
                  onReceipt: (payment) => showReceipt(
                    context,
                    ReceiptData(
                      club: data.club,
                      playerName: name,
                      subscription: subscription,
                      payment: payment,
                      whatsAppPhone: detail.whatsAppPhone,
                    ),
                  ),
                  onCancel: data.canCancel
                      ? (payment) => cancelPayment(
                          context,
                          subscription: subscription,
                          payment: payment,
                          playerUserId: playerUserId,
                        )
                      : null,
                ),
              if (anyCancelled)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    l10n.paymentsCancelledNote,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _SubscriptionCard extends StatelessWidget {
  const _SubscriptionCard({
    required this.subscription,
    required this.onRecord,
    required this.onReceipt,
    required this.onCancel,
  });

  final PlayerSubscription subscription;
  final VoidCallback onRecord;
  final ValueChanged<SubscriptionPayment> onReceipt;
  final ValueChanged<SubscriptionPayment>? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final left = subscription.remainingMinor;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              subscriptionPlanLabel(l10n, subscription.plan),
              style: theme.textTheme.titleSmall,
            ),
            Text(
              l10n.subscriptionPeriod(
                displayDate(subscription.startDate),
                displayDate(subscription.endDate),
              ),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 16,
              runSpacing: 8,
              children: [
                _Figure(
                  l10n.paymentsTotal,
                  paymentMoney(l10n, subscription.amountMinor),
                ),
                _Figure(
                  l10n.paymentsPaid,
                  paymentMoney(l10n, subscription.paidMinor),
                ),
                _Figure(
                  l10n.paymentsLeft,
                  paymentMoney(l10n, left),
                  color: left > 0 ? owedColor(context) : null,
                ),
              ],
            ),
            const SizedBox(height: 12),
            PaidProgress(subscription: subscription),
            if (left > 0) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: onRecord,
                icon: const Icon(Icons.add),
                label: Text(l10n.paymentRecord),
              ),
            ],
            const SizedBox(height: 16),
            Text(l10n.paymentsList, style: theme.textTheme.titleSmall),
            PaymentRows(
              subscription: subscription,
              onReceipt: onReceipt,
              onCancel: onCancel,
            ),
          ],
        ),
      ),
    );
  }
}
