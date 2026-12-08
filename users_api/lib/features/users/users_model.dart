import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  UsersModel(this._repo, {this._city});
  final UserRepository _repo;
  String? _city;

  List<User> items = const [];
  ApiException? error;
  bool loading = false;
  bool saving = false;
  bool fromCache = false;

  String? get city => _city;

  List<User> get visible {
    final c = _city;
    if (c == null) return items;
    return items.where((u) => u.address.city == c).toList();
  }

  void setCity(String? c) {
    if (c == _city) return;
    _city = c;
    notifyListeners();
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repo.getAll();
      items = result.items;
      fromCache = result.fromCache;
    } on ApiException catch (e) {
      error = e;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> create(User draft) async {
    if (saving) return;
    saving = true;
    notifyListeners();
    try {
      final created = await _repo.create(draft);
      items = [created, ...items];
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
