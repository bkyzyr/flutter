import 'package:flutter/material.dart';

import '../data/seed_workouts.dart';
import '../models/profile.dart';
import '../models/workout.dart';
import '../routes.dart';
import '../widgets/app_drawer.dart';
import 'favourites_tab.dart';
import 'profile_tab.dart';
import 'workouts_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const List<String> _titles = ['Workouts', 'Favourites', 'Profile'];

  List<Workout> _workouts = seedWorkouts();
  Profile _profile = const Profile.empty();
  int _tabIndex = 0;

  void _toggleFavourite(Workout workout) {
    setState(() {
      _workouts = [
        for (final w in _workouts)
          if (w.id == workout.id)
            w.copyWith(isFavourite: !w.isFavourite)
          else
            w,
      ];
    });
  }

  void _replaceWorkout(Workout updated) {
    setState(() {
      _workouts = [
        for (final w in _workouts)
          if (w.id == updated.id) updated else w,
      ];
    });
  }

  void _deleteWorkout(Workout workout) {
    setState(() {
      _workouts = [
        for (final w in _workouts)
          if (w.id != workout.id) w,
      ];
    });
  }

  void _updateProfile(Profile profile) {
    setState(() {
      _profile = profile;
    });
  }

  void _selectTab(int index) {
    setState(() {
      _tabIndex = index;
    });
  }

  void _reset() {
    setState(() {
      _workouts = seedWorkouts();
      _profile = const Profile.empty();
    });
  }

  void _openDetail(Workout workout) {
    Navigator.pushNamed<void>(
      context,
      Routes.detail,
      arguments: DetailArgs(
        workout: workout,
        profileName: _profile.name,
        onChanged: _replaceWorkout,
        onDelete: _deleteWorkout,
        onSelectTab: _selectTab,
      ),
    );
  }

  Future<void> _addWorkout() async {
    final created = await Navigator.pushNamed<Workout>(
      context,
      Routes.form,
      arguments: const FormArgs(),
    );
    if (created == null || !mounted) {
      return;
    }
    setState(() {
      _workouts = [..._workouts, created];
    });
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      WorkoutsTab(
        workouts: _workouts,
        onOpen: _openDetail,
        onToggleFavourite: _toggleFavourite,
      ),
      FavouritesTab(
        workouts: _workouts,
        onOpen: _openDetail,
        onToggleFavourite: _toggleFavourite,
        onBrowse: () => _selectTab(0),
      ),
      ProfileTab(
        profile: _profile,
        workouts: _workouts,
        themeMode: widget.themeMode,
        onProfileChanged: _updateProfile,
        onThemeModeChanged: widget.onThemeModeChanged,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(_titles[_tabIndex])),
      drawer: AppDrawer(onReset: _reset),
      body: IndexedStack(index: _tabIndex, children: tabs),
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton(
              onPressed: _addWorkout,
              tooltip: 'New workout',
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center),
            label: 'Workouts',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favourites',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
