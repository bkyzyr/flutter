import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/api_client.dart';
import '../../core/env.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
      this._prefs,
      this._api, {
        required this._dark,
        required this._city,
        required this._avatarPath,
      });

  final SharedPreferencesAsync _prefs;
  final ApiClient _api;

  bool _dark;
  String? _city;
  String? _avatarPath;

  bool get dark => _dark;
  String? get city => _city;
  String? get avatarPath => _avatarPath;
  String get apiHost => _api.host;

  Future<void> setDark(bool v) async {
    _dark = v;
    notifyListeners();
    await _prefs.setBool('darkMode', v);
  }

  Future<void> setCity(String? c) async {
    _city = c;
    notifyListeners();
    if (c == null) {
      await _prefs.remove('cityFilter');
    } else {
      await _prefs.setString('cityFilter', c);
    }
  }

  Future<void> setAvatarPath(String path) async {
    _avatarPath = path;
    notifyListeners();
    await _prefs.setString('avatarPath', path);
  }

  Future<void> setApiHost(String host) async {
    if (host.isEmpty) {
      _api.host = Env.host;
      notifyListeners();
      await _prefs.remove('apiHost');
      return;
    }
    _api.host = host;
    notifyListeners();
    await _prefs.setString('apiHost', host);
  }
}