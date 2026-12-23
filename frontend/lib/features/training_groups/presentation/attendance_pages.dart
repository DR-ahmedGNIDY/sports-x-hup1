import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_radius.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../subscriptions/presentation/subscription_widgets.dart'
    show SubscriptionAsyncBody;
import '../data/training_groups_repository.dart';
import '../domain/training_group.dart';
import 'training_groups_pages.dart' show RateBar, constrainedBar;
import 'training_widgets.dart';

/// `/club/groups/:id/sessions/:eventId` — taking one session's attendance.
class AttendancePage extends ConsumerWidget {
  const AttendancePage({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      SubscriptionAsyncBody<AttendanceSheet>(
        value: ref.watch(attendanceSheetProvider(eventId)),
        onRetry: () => ref.invalidate(attendanceSheetProvider(eventId)),
        builder: (sheet) => _SheetEditor(key: ValueKey(eventId), sheet: sheet),
      );
}

class _SheetEditor extends ConsumerStatefulWidget {
  const _SheetEditor({super.key, required this.sheet});

  final AttendanceSheet sheet;

  @override
  ConsumerState<_SheetEditor> createState() => _SheetEditorState();
}

class _SheetEditorState extends ConsumerState<_SheetEditor> {
  late Map<String, AttendanceStatus> _marks = {...widget.sheet.marks};
  bool _dirty = false;
  bool _saving = false;

  void _mark(String userId, AttendanceStatus status) => setState(() {
    _marks[userId] = status;
    _dirty = true;
  });

  /// Only the unmarked: absences already marked are kept.
  void _restPresent() => setState(() {
    _marks = {
      for (final p in widget.sheet.players)
        p.userId: _marks[p.userId] ?? AttendanceStatus.present,
    };
    _dirty = true;
  });

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(trainingGroupsRepositoryProvider)
          .record(widget.sheet.session.eventId, _marks);
      messenger.showSnackBar(SnackBar(content: Text(l10n.attendanceSaved)));
      if (!mounted) return;
      setState(() => _dirty = false);
      refreshTrainingGroups(ref);
    } on AppException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final sheet = widget.sheet;
    final players = sheet.players;
    final attended = _marks.values
        .where(
          (s) => s == AttendanceStatus.present || s == AttendanceStatus.late,
        )
        .length;
    final left = players.where((p) => _marks[p.userId] == null).length;

    return Column(
      children: [
        Expanded(
          child: constrainedPage(
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(sheet.session.groupName, style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  sessionLabel(context, sheet.session),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                if (!sheet.canRecord) Text(l10n.attendanceTooEarly),
                if (sheet.canRecord && players.isNotEmpty)
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Text(
                        l10n.attendanceCount(attended, players.length, left),
                      ),
                      OutlinedButton(
                        onPressed: left == 0 ? null : _restPresent,
                        child: Text(
                          left == players.length
                              ? l10n.attendanceAllPresent
                              : l10n.attendanceRestPresent,
                        ),
                      ),
                    ],
                  ),
                if (players.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.groupNoPlayers,
                      textAlign: TextAlign.center,
                    ),
                  ),
                const SizedBox(height: 8),
                if (sheet.canRecord)
                  for (final player in players)
                    Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              player.name.isEmpty
                                  ? l10n.unnamedPlayer
                                  : player.name,
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              spacing: 6,
                              children: [
                                for (final status in AttendanceStatus.values)
                                  Expanded(
                                    child: _StatusButton(
                                      status: status,
                                      selected: _marks[player.userId] == status,
                                      onTap: _saving
                                          ? null
                                          : () => _mark(player.userId, status),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ),
        if (sheet.canRecord && players.isNotEmpty)
          constrainedBar(
            FilledButton(
              onPressed: _dirty && !_saving ? _save : null,
              child: _saving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.attendanceSave),
            ),
          ),
      ],
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final AttendanceStatus status;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fill = attendanceFill(status);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? fill : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xs),
          side: BorderSide(color: selected ? fill : scheme.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 44,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  attendanceLabel(AppLocalizations.of(context)!, status),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selected ? const Color(0xFF0A0A0A) : scheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `/player/attendance` — the player's own record, month by month.
class MyAttendancePage extends ConsumerStatefulWidget {
  const MyAttendancePage({super.key});

  @override
  ConsumerState<MyAttendancePage> createState() => _MyAttendancePageState();
}

class _MyAttendancePageState extends ConsumerState<MyAttendancePage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final key = monthKey(_month);
    return constrainedPage(
      Column(
        children: [
          MonthPicker(
            month: _month,
            onChanged: (month) => setState(() => _month = month),
          ),
          Expanded(
            child: SubscriptionAsyncBody<MyAttendance>(
              value: ref.watch(myAttendanceProvider(key)),
              onRetry: () => ref.invalidate(myAttendanceProvider(key)),
              builder: (data) => RefreshIndicator(
                onRefresh: () => ref.refresh(myAttendanceProvider(key).future),
                child: _MyMonth(data: data),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MyMonth extends StatelessWidget {
  const _MyMonth({required this.data});

  final MyAttendance data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall;
    final next = data.nextSession;
    Widget card(List<Widget> children) => Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        if (data.groupNames.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              data.groupNames.join(' · '),
              textAlign: TextAlign.center,
            ),
          ),
        if (data.rate != null)
          card([
            Text(
              '${data.rate}%',
              style: theme.textTheme.displaySmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(l10n.myAttendanceCount(data.attended, data.counted)),
            const SizedBox(height: 10),
            RateBar(rate: data.rate),
          ]),
        if (next != null)
          card([
            Text(l10n.myAttendanceNext, style: muted),
            Text(sessionLabel(context, next), style: theme.textTheme.titleMedium),
            IconLine(Icons.place_outlined, next.location),
          ]),
        if (data.records.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              data.groupNames.isEmpty
                  ? l10n.myAttendanceNoGroup
                  : l10n.attendanceNoneThisMonth,
              textAlign: TextAlign.center,
            ),
          )
        else
          card([
            Text(l10n.myAttendanceLog, style: theme.textTheme.titleSmall),
            for (final (session, status) in data.records)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Row(
                  children: [
                    Expanded(child: Text(sessionLabel(context, session))),
                    Text(
                      attendanceLabel(l10n, status),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: attendanceText(context, status),
                      ),
                    ),
                  ],
                ),
              ),
          ]),
      ],
    );
  }
}
