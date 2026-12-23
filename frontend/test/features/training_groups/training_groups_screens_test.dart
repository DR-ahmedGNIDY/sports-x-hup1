// The group and attendance screens rendered for real with sample data — no
// network — at phone and desktop widths, in both languages and themes. Any
// overflow or exception fails the test.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_x_hub/core/theme/app_theme.dart';
import 'package:sport_x_hub/features/coach/application/coach_providers.dart';
import 'package:sport_x_hub/features/training_groups/data/training_groups_repository.dart';
import 'package:sport_x_hub/features/training_groups/domain/training_group.dart';
import 'package:sport_x_hub/features/training_groups/presentation/attendance_pages.dart';
import 'package:sport_x_hub/features/training_groups/presentation/training_group_form_page.dart';
import 'package:sport_x_hub/features/training_groups/presentation/training_groups_pages.dart';
import 'package:sport_x_hub/l10n/generated/app_localizations.dart';

const _names = ['يوسف أحمد', 'عمر خالد', 'آدم محمد', 'زياد حسن'];

final _group = {
  'id': 'g1',
  'name': 'تحت 12 سنة',
  'location': 'الملعب الرئيسي',
  'slots': [
    {'weekday': 6, 'startTime': '17:00', 'endTime': '18:30'},
    {'weekday': 2, 'startTime': '17:00', 'endTime': '18:30'},
  ],
  'coaches': [
    {'userId': 'c1', 'name': 'كابتن محمود'},
  ],
  'playersCount': 18,
  'monthRate': 86,
};

Map<String, dynamic> _session(String id, String date, {bool done = false}) => {
  'eventId': id,
  'groupId': 'g1',
  'groupName': 'تحت 12 سنة',
  'date': date,
  'startTime': '17:00',
  'endTime': '18:30',
  'location': 'الملعب الرئيسي',
  'recorded': done,
};

final _players = [
  for (final (i, name) in _names.indexed)
    {'userId': 'p$i', 'name': name, 'birthYear': 2014 + i % 2},
];

class _FakeRepository implements TrainingGroupsRepository {
  Map<String, AttendanceStatus>? recorded;

  @override
  Future<TrainingGroupsOverview> list() async =>
      TrainingGroupsOverview.fromJson({
        'items': [
          _group,
          {..._group, 'id': 'g2', 'name': 'تحت 17 سنة', 'monthRate': 58},
          {..._group, 'id': 'g3', 'name': 'براعم', 'monthRate': null},
        ],
        'todaySessions': [_session('e1', '2026-12-22')],
      });

  @override
  Future<TrainingGroupDetail> detail(String id) async =>
      TrainingGroupDetail.fromJson({
        ..._group,
        'players': _players,
        'sessions': [
          _session('e1', '2026-12-22'),
          _session('e0', '2026-12-19', done: true),
        ],
        'nextSession': _session('e2', '2026-12-26'),
        'canManage': true,
      });

  @override
  Future<TrainingGroupOptions> options() async =>
      TrainingGroupOptions.fromJson({
        'players': _players,
        'coaches': _group['coaches'],
      });

  @override
  Future<AttendanceSheet> sheet(String eventId) async =>
      AttendanceSheet.fromJson({
        ..._session('e1', '2026-12-22'),
        'canRecord': true,
        'players': [
          for (final (i, p) in _players.indexed)
            {...p, 'status': i == 2 ? 'ABSENT' : null},
        ],
      });

  @override
  Future<void> record(
    String eventId,
    Map<String, AttendanceStatus> marks,
  ) async => recorded = {...marks};

  @override
  Future<AttendanceReport> report(String id, String month) async =>
      AttendanceReport.fromJson({
        'sessionsRecorded': 7,
        'rate': 86,
        'players': [
          for (final (i, p) in _players.indexed)
            {
              ...p,
              'rate': [100, 86, 57, 43][i],
              'absenceStreak': i == 3 ? 3 : 0,
              'needsFollowUp': i == 3,
              'whatsAppPhone': i == 3 ? '201001234567' : null,
            },
        ],
      });

  @override
  Future<MyAttendance> mine(String month) async => MyAttendance.fromJson({
    'present': 5,
    'late': 1,
    'excused': 1,
    'absent': 1,
    'rate': 86,
    'records': [
      for (final (i, s) in ['PRESENT', 'LATE', 'EXCUSED', 'ABSENT'].indexed)
        {..._session('e$i', '2026-12-0${i + 1}', done: true), 'status': s},
    ],
    'nextSession': _session('e9', '2026-12-26'),
    'groups': [
      {'id': 'g1', 'name': 'تحت 12 سنة'},
    ],
  });

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final screens = <String, Widget>{
  'groups': const TrainingGroupsPage(),
  'group': const TrainingGroupPage(groupId: 'g1'),
  'form': const TrainingGroupFormPage(groupId: 'g1'),
  'sheet': const AttendancePage(eventId: 'e1'),
  'mine': const MyAttendancePage(),
};

Future<_FakeRepository> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  Locale locale = const Locale('ar'),
  Size size = const Size(390, 844),
  ThemeData? theme,
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = _FakeRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        trainingGroupsRepositoryProvider.overrideWithValue(repository),
        clubPermissionProvider.overrideWith((ref, permission) => true),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        theme: theme ?? AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(body: screen),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  for (final MapEntry(key: name, value: screen) in screens.entries) {
    testWidgets('$name lays out everywhere', (tester) async {
      for (final locale in const [Locale('ar'), Locale('en')]) {
        for (final size in const [Size(320, 640), Size(1280, 800)]) {
          for (final theme in [AppTheme.dark, AppTheme.light]) {
            await pumpScreen(
              tester,
              screen,
              locale: locale,
              size: size,
              theme: theme,
            );
            expect(tester.takeException(), isNull);
          }
        }
      }
      await pumpScreen(tester, screen, textScale: 2);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('"the rest present" keeps the absences already marked', (
    tester,
  ) async {
    final repository = await pumpScreen(tester, screens['sheet']!);
    await tester.tap(find.text('الباقي حاضر'));
    await tester.pump();
    await tester.tap(find.text('احفظ الحضور'));
    await tester.pumpAndSettle();
    expect(repository.recorded, {
      'p0': AttendanceStatus.present,
      'p1': AttendanceStatus.present,
      'p2': AttendanceStatus.absent,
      'p3': AttendanceStatus.present,
    });
  });

  testWidgets('the attendance tab names who to follow up', (tester) async {
    await pumpScreen(tester, screens['group']!);
    await tester.tap(find.text('الحضور'));
    await tester.pumpAndSettle();
    expect(find.text('غاب 3 مرات ورا بعض'), findsOneWidget);
    expect(find.text('واتساب'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a birth year and "select all" pick an age group', (
    tester,
  ) async {
    Set<String>? picked;
    await pumpScreen(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => picked = await showDialog<Set<String>>(
            context: context,
            builder: (_) => PlayersPickerDialog(
              players: [for (final p in _players) GroupPerson.fromJson(p)],
              selected: const {},
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '2015'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اختار الكل (2)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تم (2)'));
    await tester.pumpAndSettle();
    expect(picked, {'p1', 'p3'});
  });
}
