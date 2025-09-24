import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class SettingsLanguageVoicePage extends StatelessWidget {
  const SettingsLanguageVoicePage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Bahasa & Suara')),
      body: ListView(
        children: [
          const ListTile(title: Text('Bahasa Interface')),
          Wrap(spacing: 8, children: [
            ChoiceChip(label: const Text('Bahasa Indonesia'), selected: true, onSelected: (_){}),
            ChoiceChip(label: const Text('English'), selected: false, onSelected: (_){}),
          ]),
          const Divider(),
          const ListTile(title: Text('Kecepatan Suara')),
          Wrap(spacing: 8, children: [
            ChoiceChip(label: const Text('Lambat'), selected: false, onSelected: (_){}),
            ChoiceChip(label: const Text('Normal'), selected: true, onSelected: (_){}),
            ChoiceChip(label: const Text('Cepat'), selected: false, onSelected: (_){}),
          ]),
          const Divider(),
          const ListTile(title: Text('Jenis Suara')),
          Wrap(spacing: 8, children: [
            ChoiceChip(label: const Text('Suara Wanita'), selected: true, onSelected: (_){}),
            ChoiceChip(label: const Text('Suara Pria'), selected: false, onSelected: (_){}),
          ]),
          const SizedBox(height: 16),
          Center(child: FilledButton(onPressed: ()=> s.tts.speak('Halo, ini contoh suara'), child: const Text('Uji Suara'))),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
