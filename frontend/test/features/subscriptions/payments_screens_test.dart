// The collection page, a player's payments, recording, cancelling and the
// receipt — on phone and desktop, in both languages and themes.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_x_hub/core/errors/app_exception.dart';
import 'package:sport_x_hub/core/theme/app_theme.dart';
import 'package:sport_x_hub/features/subscriptions/data/subscriptions_repository.dart';
import 'package:sport_x_hub/features/subscriptions/domain/payment.dart';
import 'package:sport_x_hub/features/subscriptions/domain/subscription.dart';
import 'package:sport_x_hub/features/subscriptions/presentation/payment_receipt.dart';
import 'package:sport_x_hub/features/subscriptions/presentation/payments_pages.dart';
import 'package:sport_x_hub/features/subscriptions/presentation/subscriptions_pages.dart';
import 'package:sport_x_hub/l10n/generated/app_localizations.dart';

Map<String, dynamic> payment(
  int number,
  int amount, {
  bool cancelled = false,
}) => {
  'id': 'p$number',
  'amountMinor': amount,
  'method': number.isEven ? 'INSTAPAY' : 'CASH',
  'paidOn': '2026-12-12',
  'receiptNumber': number,
  'receivedByName': 'كابتن محمود',
  'cancelled': cancelled,
  if (cancelled) 'cancelReason': 'DUPLICATE',
};

Map<String, dynamic> subscription({int paid = 35000}) => {
  'id': 's1',
  'playerUserId': 'u1',
  'plan': 'MONTHLY',
  'startDate': '2026-12-01',
  'endDate': '2026-12-31',
  'amountMinor': 60000,
  'paidMinor': paid,
  'openingMinor': 20000,
  'payments': [payment(124, 15000), payment(123, 15000, cancelled: true)],
};

class FakeRepository implements SubscriptionsRepository {
  FakeRepository({this.coach = false});

  final bool coach;
  bool failNext = false;
  final List<Map<String, dynamic>> recorded = [];
  final List<(String, PaymentCancelReason)> cancelled = [];

  Map<String, dynamic> get _context => {
    'club': {'name': 'أكاديمية الأبطال'},
    'recordingAs': 'كابتن محمود',
    'canCancel': !coach,
  };

  @override
  Future<ClubPayments> payments(String month) async => ClubPayments.fromJson({
    ..._context,
    'collected': coach
        ? null
        : {
            'totalMinor': 845000,
            'byMethod': {
              'CASH': 420000,
              'INSTAPAY': 275000,
              'VODAFONE_CASH': 100000,
              'BANK_TRANSFER': 50000,
            },
          },
    'dues': [
      for (final (i, name, left) in [
        (1, 'زياد حسن', 60000),
        (2, 'مالك سامي', 40000),
        (3, 'عمر خالد', 25000),
      ])
        {
          'subscriptionId': 's$i',
          'playerUserId': 'u$i',
          'firstName': name,
          'whatsAppPhone': coach ? null : '201001234567',
          'status': i == 1 ? 'EXPIRED' : 'ACTIVE',
          'endDate': '2026-12-31',
          'remainingMinor': left,
        },
    ],
  });

  @override
  Future<PlayerPayments> playerPayments(String playerUserId) async =>
      PlayerPayments.fromJson({
        ..._context,
        'playerUserId': 'u1',
        'firstName': 'عمر',
        'lastName': 'خالد',
        'status': 'ACTIVE',
        'whatsAppPhone': '201001234567',
        'history': [subscription()],
      });

  @override
  Future<RecordedPayment> recordPayment(
    String subscriptionId,
    Map<String, dynamic> body,
  ) async {
    recorded.add(body);
    if (failNext) {
      failNext = false;
      throw const AppException('offline');
    }
    return RecordedPayment.fromJson({
      'subscription': subscription(paid: 60000),
      'payment': payment(125, body['amountMinor'] as int),
    });
  }

  @override
  Future<void> cancelPayment(
    String subscriptionId,
    String paymentId,
    PaymentCancelReason reason,
  ) async => cancelled.add((paymentId, reason));

  @override
  Future<MySubscription> mine() async => MySubscription.fromJson({
    'status': 'ACTIVE',
    'clubName': 'أكاديمية الأبطال',
    'playerName': 'عمر خالد',
    'current': subscription(),
  });

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget app(
  Widget page,
  FakeRepository repository, {
  String language = 'ar',
  bool dark = true,
  double textScale = 1,
}) => ProviderScope(
  overrides: [subscriptionsRepositoryProvider.overrideWithValue(repository)],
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

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).first;
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  const phone = Size(390, 844);

  for (final (name, page) in [
    ('collection', const ClubPaymentsPage()),
    ('player', const PlayerPaymentsPage(playerUserId: 'u1')),
    ('mine', const MySubscriptionPage()),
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
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('the forms and receipt fit 320px x$scale', (tester) async {
      size(tester, const Size(320, 640));
      await tester.pumpWidget(
        app(
          const PlayerPaymentsPage(playerUserId: 'u1'),
          FakeRepository(),
          textScale: scale,
        ),
      );
      await tester.pumpAndSettle();
      await tapText(tester, 'إلغاء الدفعة');
      expect(tester.takeException(), isNull);
      await tapText(tester, 'رجوع');
      await tapText(tester, 'سجّل دفعة');
      expect(tester.takeException(), isNull);
      await tapText(tester, 'احفظ واعمل الإيصال');
      expect(find.byType(ReceiptPaper), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('records a payment, then shows its receipt', (tester) async {
    size(tester, phone);
    final repository = FakeRepository();
    await tester.pumpWidget(app(const ClubPaymentsPage(), repository));
    await tester.pumpAndSettle();
    expect(find.text('8,450 ج.م'), findsOneWidget);
    expect(find.text('1,250 ج.م'), findsOneWidget);

    await tapText(tester, 'سجّل دفعة');
    expect(find.text('كده الاشتراك اتدفع بالكامل'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '700');
    await tester.pumpAndSettle();
    expect(find.text('المبلغ أكبر من الباقي عليه (600 ج.م)'), findsOneWidget);
    await tapText(tester, 'احفظ واعمل الإيصال');
    expect(repository.recorded, isEmpty);

    await tapText(tester, 'نص الباقي');
    expect(find.text('هيفضل عليه 300 ج.م'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'فودافون كاش'));
    await tester.pumpAndSettle();
    await tapText(tester, 'احفظ واعمل الإيصال');
    expect(repository.recorded.single, containsPair('amountMinor', 30000));
    expect(repository.recorded.single['method'], 'VODAFONE_CASH');
    expect(find.text('ثلاثمئة جنيه فقط لا غير'), findsOneWidget);
    expect(find.text('ابعته على واتساب'), findsOneWidget);
  });

  testWidgets('saving again after a failure is the same request', (
    tester,
  ) async {
    size(tester, phone);
    final repository = FakeRepository()..failNext = true;
    await tester.pumpWidget(app(const ClubPaymentsPage(), repository));
    await tester.pumpAndSettle();
    await tapText(tester, 'سجّل دفعة');
    await tapText(tester, 'احفظ واعمل الإيصال');
    expect(find.text('offline'), findsOneWidget);
    await tapText(tester, 'احفظ واعمل الإيصال');
    expect(repository.recorded, hasLength(2));
    final id = repository.recorded.first['requestId'] as String;
    expect(id, matches(r'^[0-9a-f]{32}$'));
    expect(repository.recorded.last['requestId'], id);
  });

  testWidgets('a coach sees who owes, not the takings, and cannot cancel', (
    tester,
  ) async {
    size(tester, phone);
    await tester.pumpWidget(
      app(const ClubPaymentsPage(), FakeRepository(coach: true)),
    );
    await tester.pumpAndSettle();
    expect(find.text('زياد حسن'), findsOneWidget);
    expect(find.text('اتحصّل الشهر ده'), findsNothing);
    expect(find.text('فكّره'), findsNothing);

    await tester.pumpWidget(
      app(
        const PlayerPaymentsPage(key: Key('p'), playerUserId: 'u1'),
        FakeRepository(coach: true),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('إيصال 124'), findsOneWidget);
    expect(find.text('إلغاء الدفعة'), findsNothing);
  });

  testWidgets('cancelling needs a reason', (tester) async {
    size(tester, phone);
    final repository = FakeRepository();
    await tester.pumpWidget(
      app(const PlayerPaymentsPage(playerUserId: 'u1'), repository),
    );
    await tester.pumpAndSettle();
    // Offered for the live payment only, not the one already cancelled.
    expect(find.text('إلغاء الدفعة'), findsOneWidget);
    await tapText(tester, 'إلغاء الدفعة');
    final confirm = find.widgetWithText(FilledButton, 'إلغاء الدفعة');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tapText(tester, 'المبلغ مكتوب غلط');
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(repository.cancelled, [('p124', PaymentCancelReason.wrongAmount)]);
  });

  testWidgets('a cancelled payment’s receipt says so', (tester) async {
    size(tester, phone);
    await tester.pumpWidget(
      app(const PlayerPaymentsPage(playerUserId: 'u1'), FakeRepository()),
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'إيصال 123');
    expect(find.text('ملغي'), findsOneWidget);
    expect(find.text('ابعته على واتساب'), findsNothing);
  });

  testWidgets('the receipt becomes a PDF', (tester) async {
    size(tester, phone);
    await tester.pumpWidget(
      app(const PlayerPaymentsPage(playerUserId: 'u1'), FakeRepository()),
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'إيصال 124');
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find
          .ancestor(
            of: find.byType(ReceiptPaper),
            matching: find.byType(RepaintBoundary),
          )
          .first,
    );
    final bytes = await tester.runAsync(
      () async => receiptPdf(await boundary.toImage(pixelRatio: 2)),
    );
    expect(String.fromCharCodes(bytes!.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(5000));
  });
}
