import 'package:flutter/material.dart';

import '../user.dart';
import 'empty_state.dart';
import 'user_tile.dart';

class UserList extends StatelessWidget {
  const UserList({
    super.key,
    required this.users,
    required this.onRefresh,
    required this.onTap,
  });

  final List<User> users;
  final Future<void> Function() onRefresh;
  final void Function(User user) onTap;

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [EmptyState()],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: users.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) =>
            UserTile(user: users[i], onTap: () => onTap(users[i])),
      ),
    );
  }
}
