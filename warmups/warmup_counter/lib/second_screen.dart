import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'counter_model.dart';

class SecondScreen extends StatelessWidget {
  const SecondScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CounterModel>().count;
    return Scaffold(
      appBar: AppBar(title: const Text('Second screen')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$count', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<CounterModel>().increment(),
              child: const Text('+1'),
            ),
          ],
        ),
      ),
    );
  }
}