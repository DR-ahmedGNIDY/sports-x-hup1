import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_radius.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../coach/application/coach_providers.dart';
import '../../coach/domain/coach_models.dart';
import '../../subscriptions/presentation/subscription_widgets.dart'
    show SubscriptionAsyncBody, SubscriptionAvatar;
import '../data/training_groups_repository.dart';
import '../domain/training_group.dart';
import 'training_widgets.dart';

/// `/club/groups` — every group for the club and coaches who manage them;
/// for any other coach, the groups they coach.
class TrainingGroupsPage extends ConsumerWidget {
  const TrainingGroupsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final canManage = ref.watch(
      clubPermissionProvider(CoachPermission.manageGroups),
    );
    return Column(
      children: [
        Expanded(
          child: SubscriptionAsyncBody<TrainingGroupsOverview>(
            value: ref.watch(trainingGroupsProvider),
            onRetry: () => ref.invalidate(trainingGroupsProvider),
            builder: (data) => RefreshIndicator(
              onRefresh: () => ref.refresh(trainingGroupsProvider.future),
              child: constrainedPage(
                ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final session in data.todaySessions)
                      if (!session.recorded) _TodayCard(session: session),
                    for (final group in data.items) _GroupCard(group: group),
                    if (data.items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 64,
                          horizontal: 24,
                        ),
                        child: Text(
                          canManage
                              ? l10n.groupsEmpty
                              : l10n.groupsEmptyForCoach,
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (canManage)
          constrainedBar(
            FilledButton.icon(
              onPressed: () => context.go('/club/groups/new'),
              icon: const Icon(Icons.add),
              label: Text(l10n.groupNew),
            ),
          ),
      ],
    );
  }
}

/// The action under a page's list, full width up to the content width.
Widget constrainedBar(Widget button) => SafeArea(
  top: false,
  child: Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: SizedBox(width: double.infinity, child: button),
      ),
    ),
  ),
);

/// Today's training that still has no attendance.
class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.session});

  final TrainingSession session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Color.alphaBlend(
        primary.withValues(alpha: 0.12),
        theme.colorScheme.surface,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: primary),
      ),
      child: ListTile(
        title: Text(
          l10n.groupTodayTraining(timeLabel(context, session.startTime)),
          style: theme.textTheme.labelLarge?.copyWith(color: primary),
        ),
        subtitle: Text(
          l10n.groupAttendanceMissing(session.groupName),
          style: theme.textTheme.titleSmall,
        ),
        trailing: Icon(Icons.chevron_right, color: primary),
        onTap: () => context.go(sessionPath(session)),
      ),
    );
  }
}

String sessionPath(TrainingSession session) =>
    '/club/groups/${session.groupId}/sessions/${session.eventId}';

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.group});

  final TrainingGroup group;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final rate = group.monthRate;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/club/groups/${group.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(group.name, style: theme.textTheme.titleMedium),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              if (group.coaches.isNotEmpty)
                IconLine(Icons.sports_outlined, _coachNames(l10n, group)),
              for (final slot in group.slots)
                IconLine(Icons.schedule, slotLabel(context, slot)),
              const Divider(height: 20),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                children: [
                  Text(l10n.groupPlayersCount(group.playersCount)),
                  if (rate != null)
                    Text(
                      l10n.groupMonthRate(rate),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: attendanceText(context, rateLevel(rate)),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _coachNames(AppLocalizations l10n, TrainingGroup group) => group.coaches
    .map((c) => c.name.isEmpty ? l10n.groupUnnamedCoach : c.name)
    .join(l10n.localeName.startsWith('ar') ? '، ' : ', ');

/// `/club/groups/:id` — its times and players, and its attendance.
class TrainingGroupPage extends ConsumerWidget {
  const TrainingGroupPage({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return SubscriptionAsyncBody<TrainingGroupDetail>(
      value: ref.watch(trainingGroupDetailProvider(groupId)),
      onRetry: () => ref.invalidate(trainingGroupDetailProvider(groupId)),
      builder: (detail) => DefaultTabController(
        length: 2,
        child: Column(
          children: [
            constrainedPage(
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 4, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        detail.group.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    if (detail.canManage) _GroupMenu(groupId: groupId),
                  ],
                ),
              ),
            ),
            constrainedPage(
              TabBar(
                tabs: [
                  Tab(text: l10n.groupTabPlayers),
                  Tab(text: l10n.groupTabAttendance),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _PlayersTab(detail: detail),
                  _AttendanceTab(detail: detail),
                ],
              ),
            ),
            if (detail.sessions.isNotEmpty)
              constrainedBar(
                FilledButton.icon(
                  onPressed: () =>
                      context.go(sessionPath(detail.sessions.first)),
                  icon: const Icon(Icons.fact_check_outlined),
                  label: Text(l10n.attendanceTake),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GroupMenu extends ConsumerWidget {
  const _GroupMenu({required this.groupId});

  final String groupId;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.groupDelete),
        content: Text(l10n.groupDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.deleteLabel),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      await ref.read(trainingGroupsRepositoryProvider).delete(groupId);
      router.go('/club/groups');
      if (context.mounted) refreshTrainingGroups(ref);
    } on AppException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return PopupMenuButton<bool>(
      onSelected: (edit) => edit
          ? context.go('/club/groups/$groupId/edit')
          : _delete(context, ref),
      itemBuilder: (_) => [
        PopupMenuItem(value: true, child: Text(l10n.groupEdit)),
        PopupMenuItem(value: false, child: Text(l10n.groupDelete)),
      ],
    );
  }
}

class _PlayersTab extends StatelessWidget {
  const _PlayersTab({required this.detail});

  final TrainingGroupDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final group = detail.group;
    return constrainedPage(
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (group.coaches.isNotEmpty)
                    IconLine(Icons.sports_outlined, _coachNames(l10n, group)),
                  for (final slot in group.slots)
                    IconLine(Icons.schedule, slotLabel(context, slot)),
                  IconLine(Icons.place_outlined, group.location),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.groupPlayersCount(detail.players.length),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          for (final player in detail.players)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: SubscriptionAvatar(
                name: player.name,
                photoUrl: player.photoUrl,
              ),
              title: Text(
                player.name.isEmpty ? l10n.unnamedPlayer : player.name,
              ),
              subtitle: player.birthYear == null
                  ? null
                  : Text(l10n.groupBornIn('${player.birthYear}')),
            ),
          if (detail.players.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l10n.groupNoPlayers, textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }
}

class _AttendanceTab extends ConsumerStatefulWidget {
  const _AttendanceTab({required this.detail});

  final TrainingGroupDetail detail;

  @override
  ConsumerState<_AttendanceTab> createState() => _AttendanceTabState();
}

class _AttendanceTabState extends ConsumerState<_AttendanceTab> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final key = (groupId: widget.detail.group.id, month: monthKey(_month));
    return constrainedPage(
      Column(
        children: [
          MonthPicker(
            month: _month,
            onChanged: (month) => setState(() => _month = month),
          ),
          Expanded(
            child: SubscriptionAsyncBody<AttendanceReport>(
              value: ref.watch(attendanceReportProvider(key)),
              onRetry: () => ref.invalidate(attendanceReportProvider(key)),
              builder: (report) => ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  _Stats(report: report),
                  const SizedBox(height: 12),
                  _FollowUpCard(
                    groupName: widget.detail.group.name,
                    players: [
                      for (final p in report.players)
                        if (p.needsFollowUp) p,
                    ],
                  ),
                  if (report.sessionsRecorded > 0)
                    _RatesCard(players: report.players)
                  else
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.attendanceNoneThisMonth,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  if (widget.detail.sessions.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      l10n.groupLatestSessions,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    for (final session in widget.detail.sessions)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(sessionLabel(context, session)),
                        subtitle: Text(
                          session.recorded
                              ? l10n.attendanceRecorded
                              : l10n.attendanceNotRecorded,
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.go(sessionPath(session)),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.report});

  final AttendanceReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    Widget tile(String value, String label) => Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: theme.textTheme.headlineSmall),
              Text(label, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tile(
            report.rate == null ? '—' : '${report.rate}%',
            l10n.attendanceStatRate,
          ),
          const SizedBox(width: 8),
          tile('${report.sessionsRecorded}', l10n.attendanceStatSessions),
          const SizedBox(width: 8),
          tile(
            '${report.players.where((p) => p.needsFollowUp).length}',
            l10n.attendanceStatFollowUp,
          ),
        ],
      ),
    );
  }
}

/// Players absent three or more times running, whatever month is shown.
class _FollowUpCard extends StatelessWidget {
  const _FollowUpCard({required this.players, required this.groupName});

  final List<PlayerAttendance> players;
  final String groupName;

  @override
  Widget build(BuildContext context) {
    if (players.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final red = attendanceText(context, AttendanceStatus.absent);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: red.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: red),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.attendanceFollowUpTitle,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            for (final p in players)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: SubscriptionAvatar(
                  name: p.player.name,
                  photoUrl: p.player.photoUrl,
                ),
                title: Text(
                  p.player.name.isEmpty ? l10n.unnamedPlayer : p.player.name,
                ),
                subtitle: Text(l10n.attendanceStreak(p.absenceStreak)),
                trailing: p.whatsAppPhone == null
                    ? null
                    : OutlinedButton(
                        onPressed: () => launchUrl(
                          Uri.parse(
                            'https://wa.me/${p.whatsAppPhone}?text='
                            '${Uri.encodeComponent(l10n.attendanceWhatsApp(p.player.name, groupName))}',
                          ),
                          mode: LaunchMode.externalApplication,
                        ),
                        child: Text(l10n.groupWhatsApp),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RatesCard extends StatelessWidget {
  const _RatesCard({required this.players});

  final List<PlayerAttendance> players;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.attendancePerPlayer, style: theme.textTheme.titleSmall),
            for (final p in players) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      p.player.name.isEmpty
                          ? l10n.unnamedPlayer
                          : p.player.name,
                    ),
                  ),
                  Text(
                    p.rate == null ? '—' : '${p.rate}%',
                    style: theme.textTheme.labelLarge,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              RateBar(rate: p.rate),
            ],
          ],
        ),
      ),
    );
  }
}

class RateBar extends StatelessWidget {
  const RateBar({super.key, required this.rate});

  final int? rate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final value = rate ?? 0;
    return LinearProgressIndicator(
      value: value / 100,
      minHeight: 8,
      borderRadius: BorderRadius.circular(AppRadius.xxs),
      backgroundColor: scheme.onSurface.withValues(alpha: 0.12),
      color: value >= 70
          ? scheme.primary
          : attendanceText(context, rateLevel(value)),
    );
  }
}
