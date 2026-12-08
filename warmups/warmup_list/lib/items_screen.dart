import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'items_model.dart';
import 'items_repository.dart';

class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key});

  void _run(BuildContext context, {bool failNext = false, bool empty = false}) {
    final repo = context.read<FakeItemsRepository>();
    repo.failNext = failNext;
    repo.empty = empty;
    context.read<ItemsModel>().load();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ItemsModel>();

    final body = switch (model.state) {
      Loading() => const Center(child: CircularProgressIndicator()),
      Failure(:final message) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.read<ItemsModel>().load(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
      Empty() => const Center(child: Text('Nothing here yet')),
      Data(:final items) => ListView(
        children: [for (final item in items) ListTile(title: Text(item))],
      ),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Items')),
      body: body,
      persistentFooterButtons: [
        TextButton(
          onPressed: () => _run(context),
          child: const Text('Normal'),
        ),
        TextButton(
          onPressed: () => _run(context, failNext: true),
          child: const Text('Fail next'),
        ),
        TextButton(
          onPressed: () => _run(context, empty: true),
          child: const Text('Empty'),
        ),
      ],
    );
  }
}