import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_radius.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../subscriptions/domain/subscription.dart' show displayDate;
import '../../subscriptions/presentation/payment_widgets.dart';
import '../../subscriptions/presentation/subscription_widgets.dart'
    show SubscriptionAsyncBody;
import '../../training_groups/presentation/training_widgets.dart'
    show MonthPicker, constrainedPage, monthKey;
import '../application/treasury_providers.dart';
import '../domain/treasury.dart';
import 'treasury_forms.dart';
import 'treasury_widgets.dart';

/// `/club/treasury` — one month's money in and out.
class ClubTreasuryPage extends ConsumerStatefulWidget {
  const ClubTreasuryPage({super.key, this.initialMonth});

  /// 'YYYY-MM'; anything else opens the current month.
  final String? initialMonth;

  @override
  ConsumerState<ClubTreasuryPage> createState() => _ClubTreasuryPageState();
}

class _ClubTreasuryPageState extends ConsumerState<ClubTreasuryPage> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final asked = DateTime.tryParse('${widget.initialMonth}-01');
    _month = asked == null || asked.isAfter(now)
        ? DateTime(now.year, now.month)
        : asked;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = treasuryMonthProvider(monthKey(_month));
    return constrainedPage(
      Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.refresh(provider.future),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 260),
                        child: MonthPicker(
                          month: _month,
                          onChanged: (month) => setState(() => _month = month),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go('/club/treasury/months'),
                        child: Text(l10n.treasuryAllMonths),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SubscriptionAsyncBody<TreasuryMonth>(
                    value: ref.watch(provider),
                    onRetry: () => ref.invalidate(provider),
                    builder: (data) => _MonthBody(data: data),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => recordTreasuryEntry(context),
                icon: const Icon(Icons.add),
                label: Text(l10n.treasuryRecord, textAlign: TextAlign.center),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthBody extends StatelessWidget {
  const _MonthBody({required this.data});

  final TreasuryMonth data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final totals = data.totals;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TreasuryFigure(
                  l10n.treasuryNet,
                  totals.netMinor < 0
                      ? signedMoney(l10n, totals.netMinor)
                      : paymentMoney(l10n, totals.netMinor),
                  out: totals.netMinor < 0,
                  large: true,
                ),
                const Divider(height: 24),
                Wrap(
                  spacing: 40,
                  runSpacing: 8,
                  children: [
                    TreasuryFigure(
                      l10n.treasuryIncomeTotal,
                      paymentMoney(l10n, totals.incomeMinor),
                      out: false,
                    ),
                    TreasuryFigure(
                      l10n.treasuryExpenseTotal,
                      paymentMoney(l10n, totals.expenseMinor),
                      out: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (data.spentOn.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.treasurySpentOn, style: theme.textTheme.titleSmall),
                  for (final (category, minor) in data.spentOn) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(treasuryCategoryLabel(l10n, category)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: Text(
                            paymentMoney(l10n, minor),
                            textAlign: TextAlign.end,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: LinearProgressIndicator(
                        minHeight: 8,
                        value: minor / totals.expenseMinor,
                        color: flowColor(context, out: true),
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text(l10n.treasuryEntries, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        if (data.entries.isEmpty && data.subscriptionsCount == 0)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(l10n.treasuryEmpty, textAlign: TextAlign.center),
          ),
        if (data.subscriptionsCount > 0)
          _MoneyRow(
            title: l10n.treasurySubscriptions,
            subtitle: l10n.treasurySubscriptionsHint(data.subscriptionsCount),
            minor: data.subscriptionsMinor,
            onTap: () => context.go('/club/payments'),
          ),
        for (final entry in data.entries)
          _MoneyRow(
            title: treasuryCategoryLabel(l10n, entry.category),
            subtitle: [
              displayDate(entry.date),
              paymentMethodLabel(l10n, entry.method),
              if (entry.cancelled) l10n.receiptCancelled,
            ].join(' · '),
            minor: entry.kind == TreasuryKind.expense
                ? -entry.amountMinor
                : entry.amountMinor,
            cancelled: entry.cancelled,
            onTap: () => showTreasuryEntry(context, entry),
          ),
      ],
    );
  }
}

/// What it was on one side, the signed sum on the other.
class _MoneyRow extends StatelessWidget {
  const _MoneyRow({
    required this.title,
    required this.subtitle,
    required this.minor,
    required this.onTap,
    this.cancelled = false,
  });

  final String title;
  final String subtitle;
  final int minor;
  final VoidCallback onTap;
  final bool cancelled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    Text(subtitle, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Text(
                  signedMoney(l10n, minor),
                  textAlign: TextAlign.end,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cancelled
                        ? theme.colorScheme.onSurfaceVariant
                        : flowColor(context, out: minor < 0),
                    decoration: cancelled ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `/club/treasury/months` — a year, month by month.
class TreasuryMonthsPage extends ConsumerStatefulWidget {
  const TreasuryMonthsPage({super.key});

  @override
  ConsumerState<TreasuryMonthsPage> createState() => _TreasuryMonthsPageState();
}

class _TreasuryMonthsPageState extends ConsumerState<TreasuryMonthsPage> {
  int _year = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final provider = treasuryYearProvider(_year);
    return constrainedPage(
      ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: l10n.treasuryYearPrevious,
                onPressed: () => setState(() => _year--),
                icon: const Icon(Icons.chevron_left),
              ),
              Text('$_year', style: theme.textTheme.titleSmall),
              IconButton(
                tooltip: l10n.treasuryYearNext,
                onPressed: _year >= DateTime.now().year
                    ? null
                    : () => setState(() => _year++),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SubscriptionAsyncBody<TreasuryYear>(
            value: ref.watch(provider),
            onRetry: () => ref.invalidate(provider),
            builder: (data) => data.months.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      l10n.treasuryYearEmpty,
                      textAlign: TextAlign.center,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: 16,
                            runSpacing: 8,
                            children: [
                              TreasuryFigure(
                                l10n.treasuryIncomeTotal,
                                paymentMoney(l10n, data.totals.incomeMinor),
                                out: false,
                              ),
                              TreasuryFigure(
                                l10n.treasuryExpenseTotal,
                                paymentMoney(l10n, data.totals.expenseMinor),
                                out: true,
                              ),
                              TreasuryFigure(
                                l10n.treasuryYearNet,
                                signedMoney(l10n, data.totals.netMinor),
                                out: data.totals.netMinor < 0,
                              ),
                            ],
                          ),
                        ),
                      ),
                      for (final (month, totals) in data.months)
                        _MoneyRow(
                          title: DateFormat.MMMM(
                            locale,
                          ).format(DateTime.parse('$month-01')),
                          subtitle: l10n.treasuryInOut(
                            paymentMoney(l10n, totals.incomeMinor),
                            paymentMoney(l10n, totals.expenseMinor),
                          ),
                          minor: totals.netMinor,
                          onTap: () =>
                              context.go('/club/treasury?month=$month'),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
