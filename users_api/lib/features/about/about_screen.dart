import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  static const _mode = kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Version unavailable'));
          }
          final info = snapshot.data;
          if (info == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '${info.version} (${info.buildNumber}) · $_mode · '
                      '${Env.name} · ${Env.host}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ListTile(
                title: Text('Version ${info.version} (${info.buildNumber})'),
                subtitle: const Text('Version and build number'),
              ),
              const ListTile(
                title: Text(_mode),
                subtitle: Text('Build mode'),
              ),
              const ListTile(
                title: Text(Env.name),
                subtitle: Text('Environment'),
              ),
              const ListTile(
                title: Text(Env.host),
                subtitle: Text('API host'),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Licenses'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Users',
                  applicationVersion: info.version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}