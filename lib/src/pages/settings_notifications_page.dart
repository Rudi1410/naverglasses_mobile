import 'package:flutter/material.dart';
class SettingsNotificationsPage extends StatefulWidget {
  const SettingsNotificationsPage({super.key});
  @override State<SettingsNotificationsPage> createState()=>_S();
}
class _S extends State<SettingsNotificationsPage>{
  bool voice=true, vibrate=true; String volume='Sedang';
  @override Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi')),
      body: ListView(
        children: [
          SwitchListTile(value: voice, onChanged: (v)=>setState(()=>voice=v), title: const Text('Notifikasi Suara')),
          SwitchListTile(value: vibrate, onChanged: (v)=>setState(()=>vibrate=v), title: const Text('Getaran')),
          const Padding(padding: EdgeInsets.all(12), child: Text('Volume Notifikasi')),
          for (final v in ['Rendah','Sedang','Tinggi'])
            RadioListTile(value: v, groupValue: volume, onChanged: (val)=>setState(()=>volume=val as String), title: Text(v)),
        ],
      ),
    );
  }
}
