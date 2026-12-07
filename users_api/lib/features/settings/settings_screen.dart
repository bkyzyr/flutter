import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../about/about_screen.dart';
import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'settings_model.dart';
import 'widgets/host_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthModel>();
    final navigator = Navigator.of(context);
    await auth.logout();
    navigator.popUntil((route) => route.isFirst);
  }

  Future<void> _editHost(BuildContext context) async {
    final settings = context.read<SettingsModel>();
    final users = context.read<UsersModel>();
    final host = await showDialog<String>(
      context: context,
      builder: (_) => HostDialog(initial: settings.apiHost),
    );
    if (host == null) return;
    await settings.setApiHost(host);
    await users.load();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final users = context.watch<UsersModel>();
    final saved = settings.city;
    final cities = <String>{
      for (final u in users.items)
        if (u.address.city.isNotEmpty) u.address.city,
      ?saved,
    }.toList()
      ..sort();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: settings.setDark,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<String?>(
              initialValue: saved,
              decoration: const InputDecoration(labelText: 'City filter'),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('All cities'),
                ),
                for (final c in cities)
                  DropdownMenuItem<String?>(value: c, child: Text(c)),
              ],
              onChanged: (c) {
                settings.setCity(c);
                users.setCity(c);
              },
            ),
          ),
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.developer_mode),
              title: const Text('Developer: API host'),
              subtitle: Text(settings.apiHost),
              onTap: () => _editHost(context),
            ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}