import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../domain/training_group.dart';

Widget constrainedPage(Widget child) => Align(
  alignment: Alignment.topCenter,
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 720),
    child: child,
  ),
);

String attendanceLabel(AppLocalizations l10n, AttendanceStatus status) =>
    switch (status) {
      AttendanceStatus.present => l10n.attendancePresent,
      AttendanceStatus.late => l10n.attendanceLate,
      AttendanceStatus.excused => l10n.attendanceExcused,
      AttendanceStatus.absent => l10n.attendanceAbsent,
    };

/// A fill that takes near-black text, in either theme.
Color attendanceFill(AttendanceStatus status) => switch (status) {
  AttendanceStatus.present => const Color(0xFF4ADE80),
  AttendanceStatus.late => const Color(0xFFFBBF24),
  AttendanceStatus.excused => const Color(0xFF93C5FD),
  AttendanceStatus.absent => const Color(0xFFF87171),
};

/// The same status as text on the page or a card.
Color attendanceText(BuildContext context, AttendanceStatus status) =>
    Theme.of(context).brightness == Brightness.dark
    ? attendanceFill(status)
    : switch (status) {
        AttendanceStatus.present => const Color(0xFF15803D),
        AttendanceStatus.late => const Color(0xFFB45309),
        AttendanceStatus.excused => const Color(0xFF1D4ED8),
        AttendanceStatus.absent => const Color(0xFFB91C1C),
      };

/// Good from 70%, worth a look from 50%, a problem below.
AttendanceStatus rateLevel(int rate) => rate >= 70
    ? AttendanceStatus.present
    : rate >= 50
    ? AttendanceStatus.late
    : AttendanceStatus.absent;

/// 0 = Sunday … 6 = Saturday.
String weekdayName(BuildContext context, int weekday) => DateFormat.EEEE(
  Localizations.localeOf(context).languageCode,
  // 2023-01-01 was a Sunday.
).format(DateTime(2023, 1, 1 + weekday));

String timeLabel(BuildContext context, String time) {
  final t = parseTime(time);
  final arabic = Localizations.localeOf(context).languageCode == 'ar';
  final period = t.period == DayPeriod.am
      ? (arabic ? 'ص' : 'AM')
      : (arabic ? 'م' : 'PM');
  final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
  return '$hour:${t.minute.toString().padLeft(2, '0')} $period';
}

String slotLabel(BuildContext context, TrainingSlot slot) =>
    '${weekdayName(context, slot.weekday)} '
    '${timeLabel(context, slot.startTime)} – ${timeLabel(context, slot.endTime)}';

/// "Tuesday 22/12, 5:00 PM".
String sessionLabel(BuildContext context, TrainingSession session) {
  final comma = Localizations.localeOf(context).languageCode == 'ar'
      ? '،'
      : ',';
  return '${weekdayName(context, session.date.weekday % 7)} '
      '${session.date.day}/${session.date.month}$comma '
      '${timeLabel(context, session.startTime)}';
}

String monthKey(DateTime month) =>
    '${month.year}-${month.month.toString().padLeft(2, '0')}';

/// ‹ December 2026 › — never past the current month.
class MonthPicker extends StatelessWidget {
  const MonthPicker({super.key, required this.month, required this.onChanged});

  final DateTime month;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();
    final isCurrent = month.year == now.year && month.month == now.month;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: l10n.monthPrevious,
          onPressed: () => onChanged(DateTime(month.year, month.month - 1)),
          icon: const Icon(Icons.chevron_left),
        ),
        Flexible(
          child: Text(
            '${DateFormat.MMMM(locale).format(month)} ${month.year}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        IconButton(
          tooltip: l10n.monthNext,
          onPressed: isCurrent
              ? null
              : () => onChanged(DateTime(month.year, month.month + 1)),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

/// An icon and a line of text beside it.
class IconLine extends StatelessWidget {
  const IconLine(this.icon, this.text, {super.key});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
