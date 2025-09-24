import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class ObjDetPage extends StatelessWidget {
  const ObjDetPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Deteksi Objek')),
      body: Column(
        children: [
          Expanded(child: Container(color: Colors.black12, alignment: Alignment.center, child: const Text('Preview / Overlay'))),
          SizedBox(
            height: 140,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(12),
              children: s.objects.take(20).map((o) =>
                Container(
                  width: 140,
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(12)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text((o['label'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('conf: ${(o['conf'] ?? 0).toStringAsFixed(2)}'),
                  ]),
                )
              ).toList(),
            ),
          )
        ],
      ),
    );
  }
}
