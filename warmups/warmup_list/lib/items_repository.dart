class RepoException implements Exception {
  const RepoException(this.message);

  final String message;
}

abstract interface class ItemsRepository {
  Future<List<String>> getAll();
}

class FakeItemsRepository implements ItemsRepository {
  bool failNext = false;
  bool empty = false;

  @override
  Future<List<String>> getAll() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (failNext) {
      failNext = false;
      throw const RepoException('Could not load items');
    }
    if (empty) return const [];
    return const ['Apples', 'Bread', 'Cheese', 'Milk'];
  }
}