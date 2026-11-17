import 'dart:convert';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';

class UserRepository {
  UserRepository(this._api);

  final ApiClient _api;

  Future<List<User>> getAll() async {
    final data = await _api.get(Uri.https(_api.host, '/users'));
    return _parse(
      'users',
          () => (data as List<dynamic>)
          .map((e) => User.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<User> getById(int id) async {
    final data = await _api.get(Uri.https(_api.host, '/users/$id'));
    return _parse(
      'users/$id',
          () => User.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<User> create(User draft) async {
    final data = await _api.post(
      Uri.https(_api.host, '/users'),
      jsonEncode(draft.toJson()),
    );
    return _parse(
      'users',
          () => User.fromJson(data as Map<String, dynamic>),
    );
  }

  T _parse<T>(String where, T Function() build) {
    try {
      return build();
    } on TypeError catch (e) {
      throw BadResponseException('$where: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$where: $e');
    }
  }
}