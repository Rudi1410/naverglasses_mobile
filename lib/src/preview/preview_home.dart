import 'package:flutter/material.dart';

class PreviewHomePage extends StatelessWidget {
  const PreviewHomePage({super.key});

  static const _items = <({String title, String route})>[
    (title: 'Splash', route: '/splash'),
    (title: 'Start', route: '/start'),
    (title: 'Device Scan', route: '/scan'),
    (title: 'Pairing', route: '/pair'),
    (title: 'Dashboard', route: '/'),
    (title: 'ObjDet', route: '/objdet'),
    (title: 'OCR', route: '/ocr'),
    (title: 'Nav Outdoor', route: '/nav/outdoor'),
    (title: 'Nav Indoor', route: '/nav/indoor'),
    (title: 'Schedule', route: '/schedule'),
    (title: 'Settings', route: '/settings'),
    (title: 'Connectivity', route: '/settings/connectivity'),
    (title: 'Notifications', route: '/settings/notifications'),
    (title: 'Language/Voice', route: '/settings/language'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🔎 Preview Pages')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemCount: _items.length,
        itemBuilder: (context, i) {
          final it = _items[i];
          return ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            tileColor: Colors.blue.shade50,
            title: Text(it.title, style: const TextStyle(fontWeight: FontWeight.w700)),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => Navigator.pushNamed(context, it.route),
          );
        },
      ),
    );
  }
}
