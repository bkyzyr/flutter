import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
      this._client,
      this._store, {
        this.host = 'jsonplaceholder.typicode.com',
      });

  factory ApiClient.real(SecureStore store, {required String host}) =>
      ApiClient(http.Client(), store, host: host);

  final http.Client _client;
  final SecureStore _store;
  String host;

  Future<Map<String, String>> headers() async => {
    'Accept': 'application/json',
    if (await _store.readToken() case final t?) 'Authorization': 'Bearer $t',
  };

  Future<dynamic> get(Uri uri) async {
    final h = await headers();
    final response = await _send(() => _client.get(uri, headers: h));
    _check(response);
    return _decode(response);
  }

  Future<dynamic> post(Uri uri, String body, {int expect = 201}) async {
    final h = await headers();
    final response = await _send(
          () => _client.post(
        uri,
        headers: {...h, 'Content-Type': 'application/json'},
        body: body,
      ),
    );
    _check(response);
    if (response.statusCode != expect) {
      throw BadResponseException(
        '${uri.path}: expected $expect, got ${response.statusCode}',
      );
    }
    return _decode(response);
  }

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    try {
      final response = await call().timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        log(
          '${response.request?.method} ${response.request?.url} '
              '-> ${response.statusCode}',
          name: 'api',
        );
      }
      return response;
    } on http.ClientException {
      throw const NoConnectionException();
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    }
  }

  void _check(http.Response r) {
    if (r.statusCode == 401) throw const UnauthorizedException();
    if (r.statusCode == 404) throw const NotFoundException();
    if (r.statusCode >= 500) throw ServerException(r.statusCode);
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw BadResponseException('status ${r.statusCode}');
    }
  }

  dynamic _decode(http.Response r) {
    try {
      return jsonDecode(r.body);
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    }
  }
}