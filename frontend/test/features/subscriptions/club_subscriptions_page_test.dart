// Every player on the roster must be reachable by scrolling, however long
// the list — it used to stop after one screenful.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_x_hub/features/subscriptions/data/subscriptions_repository.dart';
import 'package:sport_x_hub/features/subscriptions/domain/subscription.dart';
import 'package:sport_x_hub/features/subscriptions/presentation/subscriptions_pages.dart';
import 'package:sport_x_hub/l10n/generated/app_localizations.dart';

class _FakeRepository implements SubscriptionsRepository {
  @override
  Future<ClubSubscriptionsOverview> overview({
    SubscriptionStatus? status,
  }) async => ClubSubscriptionsOverview(
    counts: const {SubscriptionStatus.none: 40},
    unpaid: 0,
    items: [
      for (var i = 1; i <= 40; i++)
        RosterSubscription(
          playerUserId: '$i',
          firstName: 'Player $i',
          status: SubscriptionStatus.none,
        ),
    ],
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('the last of 40 players can be scrolled to', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          subscriptionsRepositoryProvider.overrideWithValue(_FakeRepository()),
        ],
        child: const MaterialApp(
          locale: Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ClubSubscriptionsPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Player 1'), findsOneWidget);
    for (var i = 0; i < 12; i++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
      await tester.pump();
    }
    expect(find.text('Player 40').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
