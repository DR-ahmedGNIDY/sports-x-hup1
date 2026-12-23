import 'package:flutter/material.dart' show TimeOfDay;

/// Mirrors the backend's `AttendanceStatus`.
enum AttendanceStatus {
  present('PRESENT'),
  late('LATE'),
  excused('EXCUSED'),
  absent('ABSENT');

  const AttendanceStatus(this.wireValue);

  final String wireValue;

  static AttendanceStatus? fromWire(Object? value) {
    for (final status in values) {
      if (status.wireValue == value) return status;
    }
    return null;
  }
}

List<T> _list<T>(Object? raw, T Function(Map<String, dynamic>) parse) => [
  for (final item in raw as List<dynamic>? ?? const []) parse(item as Map<String, dynamic>),
];

/// A fixed weekly training time. [weekday] is 0 = Sunday … 6 = Saturday.
class TrainingSlot {
  const TrainingSlot({
    required this.weekday,
    required this.startTime,
    required this.endTime,
  });

  factory TrainingSlot.fromJson(Map<String, dynamic> json) => TrainingSlot(
    weekday: json['weekday'] as int,
    startTime: json['startTime'] as String,
    endTime: json['endTime'] as String,
  );

  final int weekday;

  /// 'HH:mm'.
  final String startTime;
  final String endTime;

  TrainingSlot copyWith({int? weekday, String? startTime, String? endTime}) =>
      TrainingSlot(
        weekday: weekday ?? this.weekday,
        startTime: startTime ?? this.startTime,
        endTime: endTime ?? this.endTime,
      );

  Map<String, dynamic> toJson() => {
    'weekday': weekday,
    'startTime': startTime,
    'endTime': endTime,
  };
}

TimeOfDay parseTime(String time) {
  final parts = time.split(':');
  return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
}

String wireTime(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

/// A player or coach, as a group shows them.
class GroupPerson {
  const GroupPerson({
    required this.userId,
    required this.name,
    this.photoUrl,
    this.position,
    this.birthYear,
  });

  factory GroupPerson.fromJson(Map<String, dynamic> json) => GroupPerson(
    userId: json['userId'] as String,
    name: json['name'] as String? ?? '',
    photoUrl: json['photoUrl'] as String?,
    position: json['position'] as String?,
    birthYear: json['birthYear'] as int?,
  );

  final String userId;
  final String name;
  final String? photoUrl;
  final String? position;
  final int? birthYear;
}

/// One training day of a group.
class TrainingSession {
  const TrainingSession({
    required this.eventId,
    required this.groupId,
    required this.groupName,
    required this.date,
    required this.startTime,
    required this.location,
    required this.recorded,
  });

  factory TrainingSession.fromJson(Map<String, dynamic> json) => TrainingSession(
    eventId: json['eventId'] as String,
    groupId: json['groupId'] as String,
    groupName: json['groupName'] as String? ?? '',
    date: DateTime.parse(json['date'] as String),
    startTime: json['startTime'] as String,
    location: json['location'] as String? ?? '',
    recorded: json['recorded'] as bool? ?? false,
  );

  final String eventId;
  final String groupId;
  final String groupName;
  final DateTime date;
  final String startTime;
  final String location;

  /// Whether its attendance has been taken.
  final bool recorded;
}

class TrainingGroup {
  const TrainingGroup({
    required this.id,
    required this.name,
    required this.location,
    required this.slots,
    required this.coaches,
    required this.playersCount,
    this.monthRate,
  });

  factory TrainingGroup.fromJson(Map<String, dynamic> json) => TrainingGroup(
    id: json['id'] as String,
    name: json['name'] as String,
    location: json['location'] as String? ?? '',
    slots: _list(json['slots'], TrainingSlot.fromJson),
    coaches: _list(json['coaches'], GroupPerson.fromJson),
    playersCount: json['playersCount'] as int? ?? 0,
    monthRate: json['monthRate'] as int?,
  );

  final String id;
  final String name;
  final String location;
  final List<TrainingSlot> slots;
  final List<GroupPerson> coaches;
  final int playersCount;

  /// This month's attendance, percent. Null until any was taken.
  final int? monthRate;
}

class TrainingGroupsOverview {
  const TrainingGroupsOverview({
    required this.items,
    required this.todaySessions,
  });

  factory TrainingGroupsOverview.fromJson(Map<String, dynamic> json) =>
      TrainingGroupsOverview(
        items: _list(json['items'], TrainingGroup.fromJson),
        todaySessions: _list(json['todaySessions'], TrainingSession.fromJson),
      );

  final List<TrainingGroup> items;
  final List<TrainingSession> todaySessions;
}

class TrainingGroupDetail {
  const TrainingGroupDetail({
    required this.group,
    required this.players,
    required this.sessions,
    required this.canManage,
    this.nextSession,
  });

  factory TrainingGroupDetail.fromJson(Map<String, dynamic> json) => TrainingGroupDetail(
    group: TrainingGroup.fromJson(json),
    players: _list(json['players'], GroupPerson.fromJson),
    sessions: _list(json['sessions'], TrainingSession.fromJson),
    canManage: json['canManage'] as bool? ?? false,
    nextSession: json['nextSession'] == null
        ? null
        : TrainingSession.fromJson(json['nextSession'] as Map<String, dynamic>),
  );

  final TrainingGroup group;
  final List<GroupPerson> players;

  /// Newest first, up to today: what attendance can be taken for.
  final List<TrainingSession> sessions;
  final TrainingSession? nextSession;
  final bool canManage;
}

/// Who a group can be built from.
class TrainingGroupOptions {
  const TrainingGroupOptions({required this.players, required this.coaches});

  factory TrainingGroupOptions.fromJson(Map<String, dynamic> json) => TrainingGroupOptions(
    players: _list(json['players'], GroupPerson.fromJson),
    coaches: _list(json['coaches'], GroupPerson.fromJson),
  );

  final List<GroupPerson> players;
  final List<GroupPerson> coaches;
}

/// One session's attendance sheet.
class AttendanceSheet {
  const AttendanceSheet({
    required this.session,
    required this.canRecord,
    required this.players,
    required this.marks,
  });

  factory AttendanceSheet.fromJson(Map<String, dynamic> json) => AttendanceSheet(
    session: TrainingSession.fromJson(json),
    canRecord: json['canRecord'] as bool? ?? false,
    players: _list(json['players'], GroupPerson.fromJson),
    marks: {
      for (final p in json['players'] as List<dynamic>? ?? const [])
        (p as Map<String, dynamic>)['userId'] as String: ?AttendanceStatus.fromWire(
          p['status'],
        ),
    },
  );

  final TrainingSession session;
  final bool canRecord;
  final List<GroupPerson> players;
  final Map<String, AttendanceStatus> marks;
}

class PlayerAttendance {
  const PlayerAttendance({
    required this.player,
    required this.absenceStreak,
    required this.needsFollowUp,
    this.rate,
    this.whatsAppPhone,
  });

  factory PlayerAttendance.fromJson(Map<String, dynamic> json) => PlayerAttendance(
    player: GroupPerson.fromJson(json),
    absenceStreak: json['absenceStreak'] as int? ?? 0,
    needsFollowUp: json['needsFollowUp'] as bool? ?? false,
    rate: json['rate'] as int?,
    whatsAppPhone: json['whatsAppPhone'] as String?,
  );

  final GroupPerson player;
  final int absenceStreak;
  final bool needsFollowUp;
  final int? rate;

  /// Only on a player to follow up, for someone allowed to see contacts.
  final String? whatsAppPhone;
}

class AttendanceReport {
  const AttendanceReport({
    required this.sessionsRecorded,
    required this.players,
    this.rate,
  });

  factory AttendanceReport.fromJson(Map<String, dynamic> json) => AttendanceReport(
    sessionsRecorded: json['sessionsRecorded'] as int? ?? 0,
    players: _list(json['players'], PlayerAttendance.fromJson),
    rate: json['rate'] as int?,
  );

  final int sessionsRecorded;
  final int? rate;
  final List<PlayerAttendance> players;
}

/// The player's own month.
class MyAttendance {
  const MyAttendance({
    required this.attended,
    required this.counted,
    required this.records,
    required this.groupNames,
    this.rate,
    this.nextSession,
  });

  factory MyAttendance.fromJson(Map<String, dynamic> json) {
    final attended = (json['present'] as int) + (json['late'] as int);
    return MyAttendance(
      attended: attended,
      counted: attended + (json['absent'] as int),
      rate: json['rate'] as int?,
      records: [
        for (final r in json['records'] as List<dynamic>? ?? const [])
          if (AttendanceStatus.fromWire((r as Map<String, dynamic>)['status'])
              case final status?)
            (TrainingSession.fromJson(r), status),
      ],
      nextSession: json['nextSession'] == null
          ? null
          : TrainingSession.fromJson(json['nextSession'] as Map<String, dynamic>),
      groupNames: [
        for (final g in json['groups'] as List<dynamic>? ?? const [])
          (g as Map<String, dynamic>)['name'] as String,
      ],
    );
  }

  final int attended;

  /// Sessions the rate is out of: excused ones are left out.
  final int counted;
  final int? rate;
  final List<(TrainingSession, AttendanceStatus)> records;
  final TrainingSession? nextSession;
  final List<String> groupNames;
}
