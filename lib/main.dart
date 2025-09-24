// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'src/app_state.dart';
import 'src/theme.dart';
import 'src/pages/splash_page.dart';
import 'src/pages/start_page.dart';
import 'src/pages/device_scan_page.dart';
import 'src/pages/pairing_page.dart';
import 'src/pages/dashboard_page.dart';
import 'src/pages/objdet_page.dart';
import 'src/pages/ocr_page.dart';
import 'src/pages/nav_outdoor_page.dart';
import 'src/pages/nav_indoor_page.dart';
import 'src/pages/schedule_page.dart';
import 'src/pages/settings_page.dart';
import 'src/pages/settings_connectivity_page.dart';
import 'src/pages/settings_notifications_page.dart';
import 'src/pages/settings_language_voice_page.dart';

// <<< PREVIEW >>>
import 'src/preview/preview_mode.dart';
import 'src/preview/preview_home.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  ));
  runApp(const NaverglassesApp());
}

class NaverglassesApp extends StatelessWidget {
  const NaverglassesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState()..init(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'NaverGlasses',
        theme: buildTheme(),
        // >>> jika PREVIEW=1 maka buka halaman daftar preview
        initialRoute: kPreviewMode ? '/_preview' : '/splash',
        routes: {
          '/_preview': (_) => const PreviewHomePage(), // <<< menu preview
          '/splash': (_) => const SplashPage(),
          '/start': (_) => const StartPage(),
          '/scan': (_) => const DeviceScanPage(),
          '/pair': (_) => const PairingPage(),
          '/': (_) => const DashboardPage(),
          '/objdet': (_) => const ObjDetPage(),
          '/ocr': (_) => const OcrPage(),
          '/nav/outdoor': (_) => const NavOutdoorPage(),
          '/nav/indoor': (_) => const NavIndoorPage(),
          '/schedule': (_) => const SchedulePage(),
          '/settings': (_) => const SettingsPage(),
          '/settings/connectivity': (_) => const SettingsConnectivityPage(),
          '/settings/notifications': (_) => const SettingsNotificationsPage(),
          '/settings/language': (_) => const SettingsLanguageVoicePage(),
        },
      ),
    );
  }
}
