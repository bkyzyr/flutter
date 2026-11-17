import 'package:flutter/material.dart';

import 'user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final a = user.address;
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        children: [
          _Row(label: 'ID', value: '${user.id}'),
          _Row(label: 'Name', value: user.name),
          _Row(label: 'Username', value: user.username),
          _Row(label: 'Email', value: user.email),
          _Row(label: 'Phone', value: user.phone, onTap: () {}),
          _Row(
            label: 'Website',
            value: user.website ?? '—',
            onTap: user.website == null ? null : () {},
          ),
          _Row(label: 'Street', value: '${a.street}, ${a.suite}'),
          _Row(label: 'City', value: '${a.city}, ${a.zipcode}'),
          _Row(label: 'Geo', value: '${a.geo.lat}, ${a.geo.lng}'),
          _Row(label: 'Company', value: user.company.name),
          _Row(label: 'Catch phrase', value: user.company.catchPhrase),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(value),
    subtitle: Text(label),
    onTap: onTap,
  );
}