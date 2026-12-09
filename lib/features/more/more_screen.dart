import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('More')),
    body: ListView(
      children: [
        for (final (icon, label, path) in const [
          (Icons.edit_note, 'Daily log', '/more/log'),
          (Icons.smoke_free, 'Smoking', '/more/smoking'),
          (Icons.fact_check, 'Check-in', '/more/checkin'),
          (Icons.menu_book, 'Plan', '/more/plan'),
          (Icons.settings, 'Settings', '/more/settings'),
        ])
          ListTile(
            leading: Icon(icon),
            title: Text(label),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(path),
          ),
      ],
    ),
  );
}
