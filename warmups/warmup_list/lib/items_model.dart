import 'package:flutter/foundation.dart';

import 'items_repository.dart';

sealed class ItemsState {
  const ItemsState();
}

class Loading extends ItemsState {
  const Loading();
}

class Failure extends ItemsState {
  const Failure(this.message);

  final String message;
}

class Empty extends ItemsState {
  const Empty();
}

class Data extends ItemsState {
  const Data(this.items);

  final List<String> items;
}

class ItemsModel extends ChangeNotifier {
  ItemsModel(this._repo);

  final ItemsRepository _repo;

  ItemsState state = const Loading();

  Future<void> load() async {
    state = const Loading();
    notifyListeners();
    try {
      final items = await _repo.getAll();
      state = items.isEmpty ? const Empty() : Data(items);
    } on RepoException catch (e) {
      state = Failure(e.message);
    }
    notifyListeners();
  }
}