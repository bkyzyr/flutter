import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'api_exception.dart';

class ApiClient {
  ApiClient(this._client, {this.host = 'jsonplaceholder.typicode.com'});

  final http.Client _client;
  final String host;

  Map<String, String> get headers => const {'Accept': 'application/json'};

  Future<dynamic> get(Uri uri) async {
    final response = await _send(() => _client.get(uri, headers: headers));
    _check(response);
    return _decode(response);
  }

  Future<dynamic> post(Uri uri, String body, {int expect = 201}) async {
    final response = await _send(
          () => _client.post(
        uri,
        headers: {...headers, 'Content-Type': 'application/json'},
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