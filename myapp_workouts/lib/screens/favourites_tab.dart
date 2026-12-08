import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../widgets/empty_state.dart';
import '../widgets/workouts_view.dart';

class FavouritesTab extends StatelessWidget {
  const FavouritesTab({
    super.key,
    required this.workouts,
    required this.onOpen,
    required this.onToggleFavourite,
    required this.onBrowse,
  });

  final List<Workout> workouts;
  final ValueChanged<Workout> onOpen;
  final ValueChanged<Workout> onToggleFavourite;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final favourites = workouts.where((w) => w.isFavourite).toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    if (favourites.isEmpty) {
      return EmptyState(
        icon: Icons.favorite_border,
        message: 'No favourites yet',
        actionLabel: 'Browse workouts',
        onAction: onBrowse,
      );
    }

    return WorkoutsView(
      workouts: favourites,
      onOpen: onOpen,
      onToggleFavourite: onToggleFavourite,
    );
  }
}
