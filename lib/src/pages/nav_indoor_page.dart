import 'package:flutter/material.dart';

class NavIndoorPage extends StatelessWidget {
  const NavIndoorPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Navigasi dalam')),
      body: Column(
        children: [
          Expanded(child: Container(color: Colors.black12, alignment: Alignment.center, child: const Text('Indoor map / layout'))),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(child: OutlinedButton.icon(onPressed: (){}, icon: const Icon(Icons.edit_location_alt), label: const Text('Ubah tampilan/ruangan'))),
              const SizedBox(width: 12),
              Expanded(child: FilledButton.icon(onPressed: (){}, icon: const Icon(Icons.add_road), label: const Text('Tambah daftar tujuan'))),
            ]),
          )
        ],
      ),
    );
  }
}
