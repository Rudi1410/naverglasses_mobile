import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class OcrPage extends StatelessWidget {
  const OcrPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Membaca teks')),
      body: Column(
        children: [
          Expanded(child: Container(color: Colors.black12, alignment: Alignment.center, child: const Text('Camera / Image'))),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              FilledButton.icon(onPressed: ()=>s.triggerOcr(), icon: const Icon(Icons.mic), label: const Text('Baca Sekarang')),
              const SizedBox(height: 12),
              ...s.ocrTexts.take(5).map((t)=> ListTile(leading: const Icon(Icons.text_snippet), title: Text(t['text']??''))),
            ]),
          ),
        ],
      ),
    );
  }
}
