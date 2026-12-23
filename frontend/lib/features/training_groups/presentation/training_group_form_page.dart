import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../subscriptions/presentation/subscription_widgets.dart'
    show SubscriptionAsyncBody;
import '../data/training_groups_repository.dart';
import '../domain/training_group.dart';
import 'training_groups_pages.dart' show constrainedBar;
import 'training_widgets.dart';

/// `/club/groups/new` and `/club/groups/:id/edit`.
class TrainingGroupFormPage extends ConsumerWidget {
  const TrainingGroupFormPage({super.key, this.groupId});

  final String? groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = groupId;
    return SubscriptionAsyncBody<TrainingGroupOptions>(
      value: ref.watch(trainingGroupOptionsProvider),
      onRetry: () => ref.invalidate(trainingGroupOptionsProvider),
      builder: (options) => id == null
          ? _Form(options: options)
          : SubscriptionAsyncBody<TrainingGroupDetail>(
              value: ref.watch(trainingGroupDetailProvider(id)),
              onRetry: () => ref.invalidate(trainingGroupDetailProvider(id)),
              builder: (detail) => _Form(options: options, initial: detail),
            ),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.options, this.initial});

  final TrainingGroupOptions options;
  final TrainingGroupDetail? initial;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.group.name);
  late final _location = TextEditingController(
    text: widget.initial?.group.location,
  );
  late final List<TrainingSlot> _slots =
      widget.initial?.group.slots.toList() ??
      [const TrainingSlot(weekday: 6, startTime: '17:00', endTime: '18:30')];
  late final Set<String> _coaches = {
    for (final c in widget.initial?.group.coaches ?? const <GroupPerson>[])
      c.userId,
  };
  late Set<String> _players = {
    for (final p in widget.initial?.players ?? const <GroupPerson>[]) p.userId,
  };
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    super.dispose();
  }

  void _addSlot() => setState(() {
    final last = _slots.last;
    _slots.add(last.copyWith(weekday: (last.weekday + 3) % 7));
  });

  Future<void> _pickTime(int index, {required bool start}) async {
    final slot = _slots[index];
    final picked = await showTimePicker(
      context: context,
      initialTime: parseTime(start ? slot.startTime : slot.endTime),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _slots[index] = start
          ? slot.copyWith(startTime: wireTime(picked))
          : slot.copyWith(endTime: wireTime(picked));
    });
  }

  Future<void> _pickPlayers() async {
    final picked = await showDialog<Set<String>>(
      context: context,
      builder: (_) => PlayersPickerDialog(
        players: widget.options.players,
        selected: _players,
      ),
    );
    if (picked != null && mounted) setState(() => _players = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (_slots.any((s) => s.endTime.compareTo(s.startTime) <= 0)) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.groupTimeOrder)));
      return;
    }
    setState(() => _saving = true);
    final router = GoRouter.of(context);
    try {
      final id = await ref.read(trainingGroupsRepositoryProvider).save({
        'name': _name.text.trim(),
        'location': _location.text.trim(),
        'coachUserIds': _coaches.toList(),
        'playerUserIds': _players.toList(),
        'slots': [for (final s in _slots) s.toJson()],
      }, id: widget.initial?.group.id);
      if (!mounted) return;
      refreshTrainingGroups(ref);
      router.go('/club/groups/$id');
    } on AppException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final heading = Theme.of(context).textTheme.titleSmall;
    String? required(String? value) =>
        (value ?? '').trim().isEmpty ? l10n.groupFieldRequired : null;

    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: constrainedPage(
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _name,
                    maxLength: 60,
                    decoration: InputDecoration(
                      labelText: l10n.groupName,
                      hintText: l10n.groupNameHint,
                    ),
                    validator: required,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _location,
                    maxLength: 120,
                    decoration: InputDecoration(labelText: l10n.groupLocation),
                    validator: required,
                  ),
                  const SizedBox(height: 16),
                  Text(l10n.groupTimes, style: heading),
                  for (final (i, slot) in _slots.indexed) _slotRow(i, slot),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: _slots.length < 14 ? _addSlot : null,
                      icon: const Icon(Icons.add),
                      label: Text(l10n.groupAddTime),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(l10n.groupCoaches, style: heading),
                  const SizedBox(height: 8),
                  if (widget.options.coaches.isEmpty)
                    Text(l10n.groupNoCoaches)
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final coach in widget.options.coaches)
                          FilterChip(
                            label: Text(
                              coach.name.isEmpty
                                  ? l10n.groupUnnamedCoach
                                  : coach.name,
                            ),
                            selected: _coaches.contains(coach.userId),
                            onSelected: (on) => setState(
                              () => on
                                  ? _coaches.add(coach.userId)
                                  : _coaches.remove(coach.userId),
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 24),
                  Text(l10n.groupTabPlayers, style: heading),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _pickPlayers,
                    icon: const Icon(Icons.group_add_outlined),
                    label: Text(
                      _players.isEmpty
                          ? l10n.groupPickPlayers
                          : l10n.groupPlayersCount(_players.length),
                    ),
                  ),
                ],
              ),
            ),
          ),
          constrainedBar(
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.saveLabel),
            ),
          ),
        ],
      ),
    );
  }

  Widget _slotRow(int index, TrainingSlot slot) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    value: slot.weekday,
                    underline: const SizedBox.shrink(),
                    items: [
                      // The academy week starts on Saturday.
                      for (final day in const [6, 0, 1, 2, 3, 4, 5])
                        DropdownMenuItem(
                          value: day,
                          child: Text(weekdayName(context, day)),
                        ),
                    ],
                    onChanged: (day) => setState(
                      () => _slots[index] = slot.copyWith(weekday: day),
                    ),
                  ),
                ),
                if (_slots.length > 1)
                  IconButton(
                    tooltip: l10n.deleteLabel,
                    onPressed: () => setState(() => _slots.removeAt(index)),
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton.icon(
                  onPressed: () => _pickTime(index, start: true),
                  icon: const Icon(Icons.schedule, size: 18),
                  label: Text(
                    l10n.groupFrom(timeLabel(context, slot.startTime)),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _pickTime(index, start: false),
                  icon: const Icon(Icons.schedule, size: 18),
                  label: Text(l10n.groupTo(timeLabel(context, slot.endTime))),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The club's squad with a search box and birth-year chips, so an age group
/// is two taps: its year, then "select all".
class PlayersPickerDialog extends StatefulWidget {
  const PlayersPickerDialog({
    super.key,
    required this.players,
    required this.selected,
  });

  final List<GroupPerson> players;
  final Set<String> selected;

  @override
  State<PlayersPickerDialog> createState() => _PlayersPickerDialogState();
}

class _PlayersPickerDialogState extends State<PlayersPickerDialog> {
  late final Set<String> _selected = {...widget.selected};
  String _query = '';
  int? _year;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final years = {for (final p in widget.players) ?p.birthYear}.toList()
      ..sort((a, b) => b.compareTo(a));
    final query = _query.trim().toLowerCase();
    final shown = [
      for (final p in widget.players)
        if ((_year == null || p.birthYear == _year) &&
            p.name.toLowerCase().contains(query))
          p,
    ];
    final allShown =
        shown.isNotEmpty && shown.every((p) => _selected.contains(p.userId));

    return AlertDialog(
      title: Text(l10n.groupPickPlayers),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      content: SizedBox(
        width: 480,
        height: 460,
        child: widget.players.isEmpty
            ? Center(child: Text(l10n.groupClubHasNoPlayers))
            : Column(
                children: [
                  TextField(
                    decoration: InputDecoration(
                      hintText: l10n.groupSearchPlayer,
                      prefixIcon: const Icon(Icons.search),
                    ),
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  if (years.length > 1)
                    SizedBox(
                      height: 56,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final year in years)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 8),
                              child: ChoiceChip(
                                label: Text('$year'),
                                selected: _year == year,
                                onSelected: (on) =>
                                    setState(() => _year = on ? year : null),
                              ),
                            ),
                        ],
                      ),
                    ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.groupSelectAll(shown.length)),
                    value: allShown,
                    onChanged: shown.isEmpty
                        ? null
                        : (_) => setState(() {
                            final ids = shown.map((p) => p.userId);
                            allShown
                                ? _selected.removeAll(ids)
                                : _selected.addAll(ids);
                          }),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.builder(
                      itemCount: shown.length,
                      itemBuilder: (_, i) {
                        final player = shown[i];
                        return CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            player.name.isEmpty
                                ? l10n.unnamedPlayer
                                : player.name,
                          ),
                          subtitle: player.birthYear == null
                              ? null
                              : Text('${player.birthYear}'),
                          value: _selected.contains(player.userId),
                          onChanged: (on) => setState(
                            () => on == true
                                ? _selected.add(player.userId)
                                : _selected.remove(player.userId),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_selected),
          child: Text(l10n.groupPickDone(_selected.length)),
        ),
      ],
    );
  }
}
