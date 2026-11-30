import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../profile/profile_screen.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'new_user_screen.dart';
import 'user_detail_screen.dart';
import 'users_model.dart';
import 'widgets/city_filter_row.dart';
import 'widgets/error_view.dart';
import 'widgets/loading_view.dart';
import 'widgets/offline_banner.dart';
import 'widgets/user_list.dart';
import 'widgets/users_header.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  void _clearCity(BuildContext context) {
    context.read<UsersModel>().setCity(null);
    context.read<SettingsModel>().setCity(null);
  }

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();

    final Widget body;
    if (m.loading) {
      body = const LoadingView();
    } else if (m.error case final e?) {
      body = ErrorView(error: e, onRetry: m.load);
    } else {
      body = Column(
        children: [
          if (m.fromCache) OfflineBanner(onRetry: m.load),
          UsersHeader(count: m.visible.length),
          if (m.city case final c?)
            CityFilterRow(city: c, onClear: () => _clearCity(context)),
          Expanded(
            child: UserList(
              users: m.visible,
              onRefresh: m.load,
              onTap: (u) => _open(context, UserDetailScreen(user: u)),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => _open(context, const ProfileScreen()),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _open(context, const SettingsScreen()),
          ),
        ],
      ),
      body: body,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _open(context, const NewUserScreen()),
        child: const Icon(Icons.add),
      ),
    );
  }
}
