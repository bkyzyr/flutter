import 'dart:async';

import 'package:flutter/material.dart';

import '../models/countdown.dart';
import '../models/workout.dart';
import '../routes.dart';
import '../utils/format.dart';
import '../widgets/empty_state.dart';

enum _MenuAction { edit, delete }

String _countdownText(Countdown countdown) => switch (countdown) {
  Upcoming(:final remaining) => 'Starts in ${formatDuration(remaining)}',
  Started(:final elapsed) => 'Started ${formatDuration(elapsed)} ago',
  Ended() => 'Ended',
};

class WorkoutDetailScreen extends StatefulWidget {
  const WorkoutDetailScreen({super.key, required this.args});

  final DetailArgs args;

  @override
  State<WorkoutDetailScreen> createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  late Workout _workout;
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _workout = widget.args.workout;
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      setState(() {
        _now = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _askForName() {
    final onSelectTab = widget.args.onSelectTab;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Enter your name in the profile first'),
        action: SnackBarAction(
          label: 'Profile',
          onPressed: () {
            if (mounted) {
              Navigator.pop(context);
            }
            onSelectTab(2);
          },
        ),
      ),
    );
  }

  Future<void> _join() async {
    final name = widget.args.profileName;
    if (name.isEmpty) {
      _askForName();
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Join this workout?'),
        content: Text(_workout.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Join'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final updated = _workout.copyWith(
      participants: [..._workout.participants, name],
    );
    setState(() {
      _workout = updated;
    });
    widget.args.onChanged(updated);
  }

  void _leave() {
    final name = widget.args.profileName;
    final updated = _workout.copyWith(
      participants: [
        for (final n in _workout.participants)
          if (n != name) n,
      ],
    );
    setState(() {
      _workout = updated;
    });
    widget.args.onChanged(updated);
  }

  Future<void> _edit() async {
    final edited = await Navigator.pushNamed<Workout>(
      context,
      Routes.form,
      arguments: FormArgs(workout: _workout),
    );
    if (edited == null || !mounted) {
      return;
    }
    setState(() {
      _workout = edited;
    });
    widget.args.onChanged(edited);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this workout?'),
        content: Text(_workout.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    widget.args.onDelete(_workout);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.args.profileName;
    final joined = name.isNotEmpty && _workout.contains(name);
    final VoidCallback? onPrimary = joined
        ? _leave
        : (_workout.isFull || _workout.isPast ? null : _join);
    final countdown = Countdown.of(_workout, _now);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _workout.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            PopupMenuButton<_MenuAction>(
              onSelected: (action) {
                switch (action) {
                  case _MenuAction.edit:
                    _edit();
                  case _MenuAction.delete:
                    _delete();
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: _MenuAction.edit, child: Text('Edit')),
                PopupMenuItem(
                  value: _MenuAction.delete,
                  child: Text('Delete'),
                ),
              ],
            ),
          ],
          bottom: TabBar(
            tabs: [
              const Tab(text: 'About'),
              Tab(text: 'Participants (${_workout.count})'),
            ],
          ),
        ),
        body: Column(
          children: [
            _DetailHeader(
              workout: _workout,
              countdownText: _countdownText(countdown),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _AboutTab(workout: _workout),
                  _NamesTab(workout: _workout, profileName: name),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onPrimary,
                child: Text(joined ? 'Leave' : 'Join'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({required this.workout, required this.countdownText});

  final Workout workout;
  final String countdownText;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 180,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/workout.png', fit: BoxFit.cover),
          Center(
            child: CircleAvatar(
              radius: 36,
              backgroundColor: workout.type.colorOf(scheme),
              child: Icon(workout.type.icon, size: 36, color: scheme.surface),
            ),
          ),
          Positioned(
            top: 8,
            left: 8,
            child: Chip(label: Text(workout.type.label)),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Chip(label: Text(countdownText)),
          ),
        ],
      ),
    );
  }
}

class _AboutTab extends StatelessWidget {
  const _AboutTab({required this.workout});

  final Workout workout;

  @override
  Widget build(BuildContext context) {
    final (:taken, :free) = workout.places;
    final notes = workout.notes;

    return ListView(
      children: [
        ListTile(
          leading: const Icon(Icons.event),
          title: Text(formatDate(workout.scheduledAt)),
        ),
        ListTile(
          leading: Icon(workout.isOnline ? Icons.link : Icons.place_outlined),
          title: Text(workout.venue),
        ),
        ListTile(
          leading: const Icon(Icons.group_outlined),
          title: Text('$taken taken, $free free of ${workout.maxParticipants}'),
        ),
        if (notes != null)
          ListTile(
            leading: const Icon(Icons.notes),
            title: Text(notes),
          ),
      ],
    );
  }
}

class _NamesTab extends StatelessWidget {
  const _NamesTab({required this.workout, required this.profileName});

  final Workout workout;
  final String profileName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final names = workout.participants;

    if (names.isEmpty) {
      return const EmptyState(
        icon: Icons.group_outlined,
        message: 'Nobody has joined yet',
      );
    }

    return ListView.builder(
      itemCount: names.length,
      itemBuilder: (context, index) {
        final name = names[index];
        final isYou = profileName.isNotEmpty && name == profileName;
        return ListTile(
          leading: const Icon(Icons.person),
          title: Text(
            isYou ? 'You' : name,
            style: isYou
                ? theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            )
                : null,
          ),
          selected: isYou,
          selectedTileColor: theme.colorScheme.primaryContainer,
        );
      },
    );
  }
}