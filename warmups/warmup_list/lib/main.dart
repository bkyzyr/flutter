import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'items_model.dart';
import 'items_repository.dart';
import 'items_screen.dart';

void main() {
  final repo = FakeItemsRepository();
  runApp(
    MultiProvider(
      providers: [
        Provider<FakeItemsRepository>.value(value: repo),
        ChangeNotifierProvider(create: (_) => ItemsModel(repo)..load()),
      ],
      child: const MaterialApp(home: ItemsScreen()),
    ),
  );
}