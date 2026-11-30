import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

import '../../fixtures/user_json.dart';

void main() {
  group('fromJson', () {
    test('parses the real JSON of user 1', () {
      final user = User.fromJson(
        jsonDecode(userOneJson) as Map<String, dynamic>,
      );

      expect(user.name, 'Leanne Graham');
      expect(user.address.city, 'Gwenborough');
      expect(user.address.geo.lat, isA<double>());
      expect(user.address.geo.lat, -37.3159);
    });

    test('throws TypeError when id is a string', () {
      final json = jsonDecode(userOneJson) as Map<String, dynamic>;
      json['id'] = '1';

      expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
    });

    test('throws TypeError when lat is a number', () {
      final geo = <String, dynamic>{'lat': -37.3159, 'lng': '81.1496'};

      expect(() => Geo.fromJson(geo), throwsA(isA<TypeError>()));
    });
  });
}
