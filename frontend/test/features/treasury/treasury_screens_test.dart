// The month, the year, recording and cancelling — on phone and desktop, in
// both languages and themes.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_x_hub/core/errors/app_exception.dart';
import 'package:sport_x_hub/core/theme/app_theme.dart';
import 'package:sport_x_hub/features/treasury/data/treasury_repository.dart';
import 'package:sport_x_hub/features/treasury/domain/treasury.dart';
import 'package:sport_x_hub/features/treasury/presentation/treasury_pages.dart';
import 'package:sport_x_hub/l10n/generated/app_localizations.dart';

Map<String, dynamic> entry(
  String id,
  String kind,
  String category,
  int amount, {
  bool cancelled = false,
}) => {
  'id': id,
  'kind': kind,
  'category': category,
  'amountMinor': amount,
  'method': 'BANK_TRANSFER',
  'date': '2026-12-20',
  'note': 'ملعب شهر ديسمبر',
  'cancelled': cancelled,
  if (cancelled) 'cancelReason': 'اتسجلت مرتين',
};

class FakeRepository implements TreasuryRepository {
  bool failNext = false;
  final List<String> months = [];
  final List<Map<String, dynamic>> recorded = [];
  final List<(String, String)> cancelled = [];

  @override
  Future<TreasuryMonth> month(String month) async {
    months.add(month);
    return TreasuryMonth.fromJson({
      'incomeMinor': 1045000,
      'expenseMinor': 520000,
      'subscriptions': {'totalMinor': 845000, 'count': 14},
      'expensesByCategory': [
        {'category': 'RENT', 'totalMinor': 400000},
        {'category': 'KIT', 'totalMinor': 120000},
      ],
      'entries': [
        entry('e1', 'EXPENSE', 'RENT', 400000),
        entry('e2', 'INCOME', 'SPONSORSHIP', 200000),
        entry('e3', 'EXPENSE', 'KIT', 120000),
        entry('e4', 'EXPENSE', 'REFEREES', 45000, cancelled: true),
      ],
    });
  }

  @override
  Future<TreasuryYear> year(int year) async => TreasuryYear.fromJson({
    'incomeMinor': 1865000,
    'expenseMinor': 1420000,
    'months': [
      {'month': '$year-12', 'incomeMinor': 1045000, 'expenseMinor': 520000},
      {'month': '$year-10', 'incomeMinor': 820000, 'expenseMinor': 900000},
    ],
  });

  @override
  Future<void> record(Map<String, dynamic> body) async {
    recorded.add(body);
    if (failNext) {
      failNext = false;
      throw const AppException('offline');
    }
  }

  @override
  Future<void> cancel(String id, String reason) async =>
      cancelled.add((id, reason));
}

Widget app(
  Widget page,
  FakeRepository repository, {
  String language = 'ar',
  bool dark = true,
  double textScale = 1,
}) => ProviderScope(
  overrides: [treasuryRepositoryProvider.overrideWithValue(repository)],
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: dark ? AppTheme.dark : AppTheme.light,
    locale: Locale(language),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: Scaffold(body: page),
  ),
);

void size(WidgetTester tester, Size value) {
  tester.view.physicalSize = value;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> tapIn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  const phone = Size(390, 844);

  for (final (name, page) in [
    ('month', const ClubTreasuryPage()),
    ('year', const TreasuryMonthsPage()),
  ]) {
    for (final language in ['ar', 'en']) {
      for (final (screen, scale) in [
        (const Size(320, 640), 1.0),
        (const Size(320, 640), 2.0),
        (const Size(1280, 800), 1.0),
      ]) {
        testWidgets('$name fits $language $screen x$scale', (tester) async {
          size(tester, screen);
          await tester.pumpWidget(
            app(
              page,
              FakeRepository(),
              language: language,
              dark: language == 'ar',
              textScale: scale,
            ),
          );
          await tester.pumpAndSettle();
          await tester.drag(find.byType(ListView), const Offset(0, -3000));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('the sheets fit 320px x$scale', (tester) async {
      size(tester, const Size(320, 640));
      await tester.pumpWidget(
        app(const ClubTreasuryPage(), FakeRepository(), textScale: scale),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('سجّل مصروف أو إيراد'));
      await tester.pumpAndSettle();
      expect(find.text('حركة جديدة'), findsOneWidget);
      expect(tester.takeException(), isNull);
      Navigator.of(tester.element(find.text('حركة جديدة'))).pop();
      await tester.pumpAndSettle();
      await tapOn(tester, find.text('رعاية'));
      expect(find.text('إلغاء الحركة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('shows the net, the sign of each entry, and the asked month', (
    tester,
  ) async {
    size(tester, const Size(390, 2000));
    final repository = FakeRepository();
    await tester.pumpWidget(
      app(const ClubTreasuryPage(initialMonth: '2026-03'), repository),
    );
    await tester.pumpAndSettle();
    expect(repository.months, ['2026-03']);
    expect(find.text('5,250 ج.م'), findsOneWidget);
    expect(find.text('\u2066−4,000\u2069 ج.م'), findsOneWidget);
    expect(find.text('\u2066+8,450\u2069 ج.م'), findsOneWidget);
    expect(find.text('14 دفعة، بتتسجل لوحدها'), findsOneWidget);
    expect(find.textContaining('ملغي'), findsOneWidget);
  });

  testWidgets('a month that is not one opens the current month', (
    tester,
  ) async {
    final repository = FakeRepository();
    await tester.pumpWidget(
      app(const ClubTreasuryPage(initialMonth: 'nope'), repository),
    );
    await tester.pumpAndSettle();
    final now = DateTime.now();
    expect(repository.months, [
      '${now.year}-${now.month.toString().padLeft(2, '0')}',
    ]);
  });

  testWidgets('records an income once, even after a failure', (tester) async {
    size(tester, phone);
    final repository = FakeRepository()..failNext = true;
    await tester.pumpWidget(app(const ClubTreasuryPage(), repository));
    await tester.pumpAndSettle();
    await tester.tap(find.text('سجّل مصروف أو إيراد'));
    await tester.pumpAndSettle();

    Finder chip(String label) => find.widgetWithText(ChoiceChip, label);
    await tapIn(tester, chip('حكام'));
    await tester.enterText(find.byType(TextField).first, '450.5');
    await tester.pumpAndSettle();
    // Switching the kind drops a category that no longer applies.
    await tapIn(tester, chip('إيراد'));
    expect(chip('حكام'), findsNothing);
    final save = find.widgetWithText(FilledButton, 'احفظ الإيراد');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    await tapIn(tester, chip('رعاية'));
    await tapIn(tester, save);
    expect(find.text('offline'), findsOneWidget);
    await tapIn(tester, save);
    expect(find.text('حركة جديدة'), findsNothing);
    expect(repository.recorded, hasLength(2));
    expect(repository.recorded.first, repository.recorded.last);
    expect(
      repository.recorded.last,
      allOf(
        containsPair('kind', 'INCOME'),
        containsPair('category', 'SPONSORSHIP'),
        containsPair('amountMinor', 45050),
      ),
    );
    // The page asked the server again.
    expect(repository.months, hasLength(2));
  });

  testWidgets('cancelling needs a reason; a cancelled entry shows it', (
    tester,
  ) async {
    size(tester, const Size(390, 2000));
    final repository = FakeRepository();
    await tester.pumpWidget(app(const ClubTreasuryPage(), repository));
    await tester.pumpAndSettle();
    await tapIn(tester, find.text('رعاية'));
    final confirm = find.widgetWithText(FilledButton, 'إلغاء الحركة');
    await tester.enterText(find.byType(TextField), '  ');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'المبلغ غلط');
    await tester.pumpAndSettle();
    await tapIn(tester, confirm);
    expect(repository.cancelled, [('e2', 'المبلغ غلط')]);

    await tapIn(tester, find.text('حكام'));
    expect(confirm, findsNothing);
    expect(find.textContaining('اتسجلت مرتين'), findsOneWidget);
  });
}
