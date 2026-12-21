import 'dart:convert';
import 'package:http/http.dart' as http;

/// Exception thrown when a Supabase PostgREST call fails.
class SupabaseApiException implements Exception {
  final int statusCode;
  final String message;

  const SupabaseApiException(this.statusCode, this.message);

  @override
  String toString() => 'SupabaseApiException($statusCode): $message';
}

/// Lightweight REST client for Supabase PostgREST (`/rest/v1/...`).
class SupabaseRestClient {
  final String baseUrl;
  final String anonKey;
  final http.Client _client;

  SupabaseRestClient({
    required this.baseUrl,
    required this.anonKey,
    http.Client? client,
  }) : _client = client ?? http.Client();

  String get _normalizedBase =>
      baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;

  Uri _uri(String table, [Map<String, String>? query]) {
    return Uri.parse('$_normalizedBase/rest/v1/$table').replace(
      queryParameters: query,
    );
  }

  Map<String, String> _headers({bool preferRepresentation = false}) {
    return {
      'apikey': anonKey,
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (preferRepresentation) 'Prefer': 'return=representation',
    };
  }

  Future<List<Map<String, dynamic>>> getList(
    String table, {
    Map<String, String>? query,
  }) async {
    final response = await _client
        .get(_uri(table, query), headers: _headers())
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SupabaseApiException(response.statusCode, response.body);
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<void> insert(
    String table,
    Object body, {
    bool upsert = false,
  }) async {
    final headers = _headers();
    if (upsert) {
      headers['Prefer'] = 'resolution=merge-duplicates';
    }
    final response = await _client
        .post(
          _uri(table),
          headers: headers,
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SupabaseApiException(response.statusCode, response.body);
    }
  }

  Future<void> patch(
    String table, {
    required Map<String, String> match,
    required Map<String, dynamic> body,
  }) async {
    final response = await _client
        .patch(
          _uri(table, match),
          headers: _headers(),
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SupabaseApiException(response.statusCode, response.body);
    }
  }

  Future<void> delete(
    String table, {
    required Map<String, String> match,
  }) async {
    final response = await _client
        .delete(
          _uri(table, match),
          headers: _headers(),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SupabaseApiException(response.statusCode, response.body);
    }
  }
}
