import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/storage/secure_store.dart';
import 'user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    var ok = false;
    try {
      ok = await launchUrl(uri);
    } on PlatformException {
      ok = false;
    }
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No app can open this')),
      );
    }
  }

  Future<void> _copyToken(BuildContext context) async {
    final store = context.read<SecureStore>();
    final messenger = ScaffoldMessenger.of(context);
    final token = await store.readToken();
    if (token == null) {
      messenger.showSnackBar(const SnackBar(content: Text('No token')));
      return;
    }
    await Clipboard.setData(ClipboardData(text: token));
    messenger.showSnackBar(const SnackBar(content: Text('Token copied')));
  }

  @override
  Widget build(BuildContext context) {
    final a = user.address;
    final site = user.website;
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        children: [
          _Row(label: 'ID', value: '${user.id}'),
          _Row(label: 'Name', value: user.name),
          _Row(label: 'Username', value: user.username),
          _Row(
            label: 'Email',
            value: user.email,
            onTap: () =>
                _open(context, Uri(scheme: 'mailto', path: user.email)),
          ),
          _Row(
            label: 'Phone',
            value: user.phone,
            onTap: () =>
                _open(context, Uri(scheme: 'tel', path: user.phoneDigits)),
          ),
          _Row(
            label: 'Website',
            value: site ?? '—',
            onTap: site == null
                ? null
                : () => _open(context, Uri.parse('https://$site')),
          ),
          _Row(label: 'Street', value: '${a.street}, ${a.suite}'),
          _Row(label: 'City', value: '${a.city}, ${a.zipcode}'),
          _Row(label: 'Geo', value: '${a.geo.lat}, ${a.geo.lng}'),
          _Row(label: 'Company', value: user.company.name),
          _Row(label: 'Catch phrase', value: user.company.catchPhrase),
          if (kDebugMode)
            Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton(
                onPressed: () => _copyToken(context),
                child: const Text('Copy token to clipboard'),
              ),
            ),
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
  Widget build(BuildContext context) =>
      ListTile(title: Text(value), subtitle: Text(label), onTap: onTap);
}
