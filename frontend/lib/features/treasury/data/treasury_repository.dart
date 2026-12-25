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
import '../domain/treasury.dart';

/// `/club-treasury` — the club account only.
class TreasuryRepository {
  TreasuryRepository(this._client, this._storage, this._ref);

  final ApiClient _client;
  final SessionStorage _storage;
  final Ref _ref;

  Future<Map<String, dynamic>> _json(
    Future<http.Response> Function(Map<String, String> headers) call,
  ) => runAuthorized(_ref, _storage, (token) async {
    final response = await call({'Authorization': 'Bearer $token'});
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw apiExceptionFromResponse(response);
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  });

  /// [month] is 'YYYY-MM'.
  Future<TreasuryMonth> month(String month) async => TreasuryMonth.fromJson(
    await _json(
      (headers) => _client.get('/club-treasury?month=$month', headers: headers),
    ),
  );

  Future<TreasuryYear> year(int year) async => TreasuryYear.fromJson(
    await _json(
      (headers) =>
          _client.get('/club-treasury/months?year=$year', headers: headers),
    ),
  );

  Future<void> record(Map<String, dynamic> body) => _json(
    (headers) =>
        _client.post('/club-treasury/entries', body: body, headers: headers),
  );

  Future<void> cancel(String id, String reason) => _json(
    (headers) => _client.post(
      '/club-treasury/entries/$id/cancel',
      body: {'reason': reason},
      headers: headers,
    ),
  );
}

final treasuryRepositoryProvider = Provider<TreasuryRepository>(
  (ref) => TreasuryRepository(
    ref.watch(apiClientProvider),
    ref.watch(sessionStorageProvider),
    ref,
  ),
);
