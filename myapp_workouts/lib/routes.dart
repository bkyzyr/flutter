import 'package:flutter/material.dart';

import 'models/workout.dart';
import 'screens/workout_detail_screen.dart';
import 'screens/workout_form_screen.dart';

class DetailArgs {
  const DetailArgs({
    required this.workout,
    required this.profileName,
    required this.onChanged,
    required this.onDelete,
    required this.onSelectTab,
  });

  final Workout workout;
  final String profileName;
  final ValueChanged<Workout> onChanged;
  final ValueChanged<Workout> onDelete;
  final ValueChanged<int> onSelectTab;
}

class FormArgs {
  const FormArgs({this.workout});

  final Workout? workout;
}

abstract final class Routes {
  static const String home = '/';
  static const String detail = '/detail';
  static const String form = '/form';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    switch (settings.name) {
      case detail:
        if (args is DetailArgs) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (context) => WorkoutDetailScreen(args: args),
          );
        }
      case form:
        if (args is FormArgs) {
          return MaterialPageRoute<Workout>(
            settings: settings,
            builder: (context) => WorkoutFormScreen(args: args),
          );
        }
    }
    return null;
  }

  static Route<dynamic> onUnknownRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Not found')),
        body: const Center(child: Text('Not found')),
      ),
    );
  }
}
