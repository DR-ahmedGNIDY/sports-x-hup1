/// Mirrors `/club-treasury` on the backend (`backend/src/club-treasury/`).
library;

import '../../subscriptions/domain/payment.dart' show PaymentMethod;

int _int(Object? value) => (value as num?)?.toInt() ?? 0;

enum TreasuryKind {
  expense('EXPENSE'),
  income('INCOME');

  const TreasuryKind(this.wireValue);
  final String wireValue;

  static TreasuryKind fromWire(String? value) =>
      value == income.wireValue ? income : expense;
}

enum TreasuryCategory {
  rent('RENT', {TreasuryKind.expense}),
  salaries('SALARIES', {TreasuryKind.expense}),
  kit('KIT', {TreasuryKind.expense}),
  referees('REFEREES', {TreasuryKind.expense}),
  transport('TRANSPORT', {TreasuryKind.expense}),
  sponsorship('SPONSORSHIP', {TreasuryKind.income}),
  kitSales('KIT_SALES', {TreasuryKind.income}),
  tournaments('TOURNAMENTS', {TreasuryKind.income}),
  donations('DONATIONS', {TreasuryKind.income}),
  other('OTHER', {TreasuryKind.expense, TreasuryKind.income});

  const TreasuryCategory(this.wireValue, this.kinds);
  final String wireValue;
  final Set<TreasuryKind> kinds;

  static TreasuryCategory fromWire(String? value) => values.firstWhere(
    (category) => category.wireValue == value,
    orElse: () => other,
  );

  static List<TreasuryCategory> of(TreasuryKind kind) => [
    for (final category in values)
      if (category.kinds.contains(kind)) category,
  ];
}

class TreasuryEntry {
  const TreasuryEntry({
    required this.id,
    required this.kind,
    required this.category,
    required this.amountMinor,
    required this.method,
    required this.date,
    this.note,
    this.cancelled = false,
    this.cancelReason,
  });

  final String id;
  final TreasuryKind kind;
  final TreasuryCategory category;
  final int amountMinor;
  final PaymentMethod method;
  final String date;
  final String? note;
  final bool cancelled;
  final String? cancelReason;

  static TreasuryEntry fromJson(Map<String, dynamic> json) => TreasuryEntry(
    id: json['id'] as String,
    kind: TreasuryKind.fromWire(json['kind'] as String?),
    category: TreasuryCategory.fromWire(json['category'] as String?),
    amountMinor: _int(json['amountMinor']),
    method: PaymentMethod.fromWire(json['method'] as String?),
    date: json['date'] as String,
    note: json['note'] as String?,
    cancelled: json['cancelled'] == true,
    cancelReason: json['cancelReason'] as String?,
  );
}

/// In, out and what is left of it.
class TreasuryTotals {
  const TreasuryTotals({required this.incomeMinor, required this.expenseMinor});

  final int incomeMinor;
  final int expenseMinor;
  int get netMinor => incomeMinor - expenseMinor;

  static TreasuryTotals fromJson(Map<String, dynamic> json) => TreasuryTotals(
    incomeMinor: _int(json['incomeMinor']),
    expenseMinor: _int(json['expenseMinor']),
  );
}

class TreasuryMonth {
  const TreasuryMonth({
    required this.totals,
    required this.subscriptionsMinor,
    required this.subscriptionsCount,
    required this.spentOn,
    required this.entries,
  });

  final TreasuryTotals totals;

  /// Counted by the server from the payments themselves.
  final int subscriptionsMinor;
  final int subscriptionsCount;

  /// Largest first.
  final List<(TreasuryCategory, int)> spentOn;
  final List<TreasuryEntry> entries;

  static TreasuryMonth fromJson(Map<String, dynamic> json) {
    final subscriptions =
        json['subscriptions'] as Map<String, dynamic>? ?? const {};
    return TreasuryMonth(
      totals: TreasuryTotals.fromJson(json),
      subscriptionsMinor: _int(subscriptions['totalMinor']),
      subscriptionsCount: _int(subscriptions['count']),
      spentOn: [
        for (final row
            in (json['expensesByCategory'] as List<dynamic>? ?? const [])
                .cast<Map<String, dynamic>>())
          (
            TreasuryCategory.fromWire(row['category'] as String?),
            _int(row['totalMinor']),
          ),
      ],
      entries: [
        for (final row in json['entries'] as List<dynamic>? ?? const [])
          TreasuryEntry.fromJson(row as Map<String, dynamic>),
      ],
    );
  }
}

class TreasuryYear {
  const TreasuryYear({required this.totals, required this.months});

  final TreasuryTotals totals;

  /// 'YYYY-MM' and its totals, latest first; quiet months are left out.
  final List<(String, TreasuryTotals)> months;

  static TreasuryYear fromJson(Map<String, dynamic> json) => TreasuryYear(
    totals: TreasuryTotals.fromJson(json),
    months: [
      for (final row
          in (json['months'] as List<dynamic>? ?? const [])
              .cast<Map<String, dynamic>>())
        (row['month'] as String, TreasuryTotals.fromJson(row)),
    ],
  );
}
