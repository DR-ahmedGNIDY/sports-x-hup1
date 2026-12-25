import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../subscriptions/presentation/payment_widgets.dart';
import '../domain/treasury.dart';

String treasuryKindLabel(AppLocalizations l10n, TreasuryKind kind) =>
    switch (kind) {
      TreasuryKind.expense => l10n.treasuryExpense,
      TreasuryKind.income => l10n.treasuryIncome,
    };

String treasuryCategoryLabel(
  AppLocalizations l10n,
  TreasuryCategory category,
) => switch (category) {
  TreasuryCategory.rent => l10n.treasuryCatRent,
  TreasuryCategory.salaries => l10n.treasuryCatSalaries,
  TreasuryCategory.kit => l10n.treasuryCatKit,
  TreasuryCategory.referees => l10n.treasuryCatReferees,
  TreasuryCategory.transport => l10n.treasuryCatTransport,
  TreasuryCategory.sponsorship => l10n.treasuryCatSponsorship,
  TreasuryCategory.kitSales => l10n.treasuryCatKitSales,
  TreasuryCategory.tournaments => l10n.tournamentsTitle,
  TreasuryCategory.donations => l10n.treasuryCatDonations,
  TreasuryCategory.other => l10n.treasuryCatOther,
};

/// With its sign. A left-to-right mark keeps the sign before the digits in
/// Arabic, where it would otherwise drift to the far side of the number.
String signedMoney(AppLocalizations l10n, int minor) {
  final money = paymentMoney(l10n, minor.abs());
  if (minor == 0) return money;
  final digits = RegExp(r'[0-9][0-9,.]*').firstMatch(money)![0]!;
  final sign = minor < 0 ? '−' : '+';
  return money.replaceFirst(digits, '\u2066$sign$digits\u2069');
}

/// Money in or out, readable as text in either theme.
Color flowColor(BuildContext context, {required bool out}) {
  final theme = Theme.of(context);
  if (out) return theme.colorScheme.error;
  return theme.brightness == Brightness.dark
      ? AppColors.mint
      : AppColors.mintDark;
}

/// A label with a sum under it.
class TreasuryFigure extends StatelessWidget {
  const TreasuryFigure(
    this.label,
    this.value, {
    super.key,
    required this.out,
    this.large = false,
  });

  final String label;
  final String value;
  final bool out;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.bodySmall),
        Text(
          value,
          style: (large ? text.headlineMedium : text.titleMedium)?.copyWith(
            fontWeight: FontWeight.w700,
            color: flowColor(context, out: out),
          ),
        ),
      ],
    );
  }
}
