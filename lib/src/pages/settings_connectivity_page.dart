import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class SettingsConnectivityPage extends StatelessWidget {
  const SettingsConnectivityPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Konektivitas')),
      body: ListView(
        children: [
          SwitchListTile(
            value: s.connected, onChanged: (_){}, title: const Text('Edge Gateway (WS)'),
            subtitle: Text(s.connected ? 'Terhubung' : 'Terputus'),
          ),
          SwitchListTile(
            value: s.bleConnected,
            onChanged: (v) => v ? s.connectBle() : s.disconnectBle(),
            title: const Text('Bluetooth'),
            subtitle: Text(s.bleConnected ? 'Terhubung' : 'Tidak terhubung'),
          ),
          ListTile(
            leading: const Icon(Icons.sync),
            title: const Text('Sinkronisasi Data'),
            onTap: (){},
          ),
        ],
      ),
    );
  }
}
