import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/network/api_client.dart';
import '../../../core/network/api_error.dart';
import '../../../core/network/authorized_request.dart';
import '../../../core/providers/health_check_provider.dart'
    show apiClientProvider;
import '../../../core/storage/session_storage.dart';
import '../../../core/storage/session_storage_provider.dart';
import '../../calendar_events/application/calendar_events_controller.dart';
import '../domain/training_group.dart';

/// `/training-groups` — the club and its coaches (the API client adds
/// X-Club-Id for a coach) — and the player's own `/my-attendance`.
class TrainingGroupsRepository {
  TrainingGroupsRepository(this._client, this._storage, this._ref);

  final ApiClient _client;
  final SessionStorage _storage;
  final Ref _ref;

  static const _base = '/training-groups';

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function(Map<String, String> headers) call,
  ) => runAuthorized(_ref, _storage, (token) async {
    final response = await call({'Authorization': 'Bearer $token'});
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw apiExceptionFromResponse(response);
    }
    return response.body.isEmpty
        ? const <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
  });

  Future<Map<String, dynamic>> _get(String path) =>
      _send((h) => _client.get(path, headers: h));

  Future<TrainingGroupsOverview> list() async =>
      TrainingGroupsOverview.fromJson(await _get(_base));

  Future<TrainingGroupOptions> options() async =>
      TrainingGroupOptions.fromJson(await _get('$_base/options'));

  Future<TrainingGroupDetail> detail(String id) async =>
      TrainingGroupDetail.fromJson(await _get('$_base/$id'));

  /// Creates, or with an [id] replaces, a group. Answers its id.
  Future<String> save(Map<String, dynamic> body, {String? id}) async {
    final json = await _send(
      (h) => id == null
          ? _client.post(_base, body: body, headers: h)
          : _client.patch('$_base/$id', body: body, headers: h),
    );
    return json['id'] as String;
  }

  Future<void> delete(String id) =>
      _send((h) => _client.delete('$_base/$id', headers: h));

  Future<AttendanceSheet> sheet(String eventId) async =>
      AttendanceSheet.fromJson(
        await _get('$_base/sessions/$eventId/attendance'),
      );

  Future<void> record(String eventId, Map<String, AttendanceStatus> marks) =>
      _send(
        (h) => _client.patch(
          '$_base/sessions/$eventId/attendance',
          body: {
            'entries': [
              for (final MapEntry(:key, :value) in marks.entries)
                {'playerUserId': key, 'status': value.wireValue},
            ],
          },
          headers: h,
        ),
      );

  Future<AttendanceReport> report(String id, String month) async =>
      AttendanceReport.fromJson(await _get('$_base/$id/report?month=$month'));

  Future<MyAttendance> mine(String month) async =>
      MyAttendance.fromJson(await _get('/my-attendance?month=$month'));
}

final trainingGroupsRepositoryProvider = Provider<TrainingGroupsRepository>(
  (ref) => TrainingGroupsRepository(
    ref.watch(apiClientProvider),
    ref.watch(sessionStorageProvider),
    ref,
  ),
);

final trainingGroupsProvider =
    FutureProvider.autoDispose<TrainingGroupsOverview>(
      (ref) => ref.watch(trainingGroupsRepositoryProvider).list(),
    );

final trainingGroupOptionsProvider =
    FutureProvider.autoDispose<TrainingGroupOptions>(
      (ref) => ref.watch(trainingGroupsRepositoryProvider).options(),
    );

final trainingGroupDetailProvider = FutureProvider.autoDispose
    .family<TrainingGroupDetail, String>(
      (ref, id) => ref.watch(trainingGroupsRepositoryProvider).detail(id),
    );

final attendanceSheetProvider = FutureProvider.autoDispose
    .family<AttendanceSheet, String>(
      (ref, eventId) =>
          ref.watch(trainingGroupsRepositoryProvider).sheet(eventId),
    );

/// `month` is 'YYYY-MM'.
final attendanceReportProvider = FutureProvider.autoDispose
    .family<AttendanceReport, ({String groupId, String month})>(
      (ref, key) => ref
          .watch(trainingGroupsRepositoryProvider)
          .report(key.groupId, key.month),
    );

final myAttendanceProvider = FutureProvider.autoDispose
    .family<MyAttendance, String>(
      (ref, month) => ref.watch(trainingGroupsRepositoryProvider).mine(month),
    );

/// After any change to a group or its attendance: everything showing them,
/// the calendar included.
void refreshTrainingGroups(WidgetRef ref) {
  ref.invalidate(trainingGroupsProvider);
  ref.invalidate(trainingGroupDetailProvider);
  ref.invalidate(attendanceSheetProvider);
  ref.invalidate(attendanceReportProvider);
  ref.invalidate(calendarEventsProvider);
}
