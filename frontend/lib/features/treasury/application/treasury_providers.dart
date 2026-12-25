import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/treasury_repository.dart';
import '../domain/treasury.dart';

/// Keyed by month, 'YYYY-MM'.
final treasuryMonthProvider = FutureProvider.autoDispose
    .family<TreasuryMonth, String>(
      (ref, month) => ref.watch(treasuryRepositoryProvider).month(month),
    );

final treasuryYearProvider = FutureProvider.autoDispose
    .family<TreasuryYear, int>(
      (ref, year) => ref.watch(treasuryRepositoryProvider).year(year),
    );

/// After any money moves, subscription payments included.
void refreshTreasury(WidgetRef ref) {
  ref.invalidate(treasuryMonthProvider);
  ref.invalidate(treasuryYearProvider);
}
