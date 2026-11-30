import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';

import '../../fixtures/user_json.dart';

class _NoTokenStore extends SecureStore {
  @override
  Future<String?> readToken() async => null;
}

HttpUserRepository _repo(
  Future<http.Response> Function(http.Request request) handler,
) {
  return HttpUserRepository(
    ApiClient(MockClient(handler), _NoTokenStore()),
    UsersCache(),
  );
}

void main() {
  group('HttpUserRepository error mapping', () {
    test('404 becomes NotFoundException', () async {
      final repo = _repo((_) async => http.Response('{"error":"gone"}', 404));

      await expectLater(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('500 becomes ServerException', () async {
      final repo = _repo((_) async => http.Response('oops', 500));

      await expectLater(repo.getById(1), throwsA(isA<ServerException>()));
    });

    test('SocketException becomes NoConnectionException', () async {
      final repo = _repo((_) async {
        throw const SocketException('down');
      });

      await expectLater(repo.getById(1), throwsA(isA<NoConnectionException>()));
    });

    test('a lat that is not a String becomes BadResponseException', () async {
      final user = jsonDecode(userOneJson) as Map<String, dynamic>;
      (user['address'] as Map<String, dynamic>)['geo'] = {
        'lat': -37.3159,
        'lng': '81.1496',
      };
      final repo = _repo((_) async => http.Response(jsonEncode([user]), 200));

      await expectLater(repo.getAll(), throwsA(isA<BadResponseException>()));
    });
  });
}
