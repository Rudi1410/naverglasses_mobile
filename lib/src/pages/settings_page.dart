import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    Widget item(IconData ic, String title, String route) => Card(
      child: ListTile(
        leading: Icon(ic), title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: ()=> Navigator.pushNamed(context, route),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          item(Icons.wifi_tethering, 'Konektivitas', '/settings/connectivity'),
          item(Icons.notifications, 'Notifikasi', '/settings/notifications'),
          item(Icons.language, 'Bahasa & Suara', '/settings/language'),
        ],
      ),
    );
  }
}
