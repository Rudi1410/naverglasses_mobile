import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'services/api_client.dart';
import 'services/ws_client.dart';
import 'services/ble.dart';
import 'services/tts.dart';

class Pose {
  final double x, y, heading;
  final int steps;
  const Pose({required this.x, required this.y, required this.heading, required this.steps});
}

class AppState extends ChangeNotifier {
  late final ApiClient api;
  late final WsClient ws;
  final ble = BleService();
  final tts = TtsService();

  bool connected = false;
  bool bleConnected = false;
  Pose? latestPose;

  final List<Offset> path = [];
  final List<Map<String, dynamic>> objects = [];
  final List<Map<String, dynamic>> ocrTexts = [];

  StreamSubscription? _wsSub;

  Future<void> init() async {
    const envBase = String.fromEnvironment('API_BASE');
    final base = envBase.isNotEmpty
        ? envBase
        : (kIsWeb
            ? 'http://localhost:8080'
            : (Platform.isAndroid ? 'http://10.0.2.2:8080' : 'http://localhost:8080'));

    const envKey = String.fromEnvironment('API_KEY');
    final key = envKey.isNotEmpty ? envKey : 'dev';

    api = ApiClient(base: base, apiKey: key);
    ws  = WsClient(base: base, apiKey: key);

    await _seedFromRest();

    ws.connect(_onEvent);
    connected = true;
    notifyListeners();

    try { await tts.setLang('id-ID'); } catch (_) {}
  }

  // ---------- Helpers ----------
  int _asInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is double) return v.round();
    return int.tryParse(v.toString()) ?? 0;
  }

  /// Ubah berbagai kemungkinan bentuk respons => List<Map<String,dynamic>>
  /// - Jika [src] List: konversi setiap elemen; non-Map di-wrap pakai [fallbackKey]
  /// - Jika [src] Map: coba ambil list dari kunci umum (items/data/detections/list/results)
  List<Map<String, dynamic>> _toMapList(dynamic src, {String fallbackKey = 'value'}) {
    if (src is List) {
      return src.map<Map<String, dynamic>>((e) {
        if (e is Map) return Map<String, dynamic>.from(e);
        return {fallbackKey: e};
      }).toList();
    }
    if (src is Map) {
      for (final k in const ['items','data','detections','list','results']) {
        final v = src[k];
        if (v is List) return _toMapList(v, fallbackKey: fallbackKey);
      }
    }
    return <Map<String, dynamic>>[];
  }

  // ---------- Seed awal dari REST ----------
  Future<void> _seedFromRest() async {
    try {
      final p = await api.getJson('/api/pose/latest');
      if (p is Map && p.isNotEmpty) {
        final x  = (p['x'] ?? 0).toDouble();
        final y  = (p['y'] ?? 0).toDouble();
        final hd = (p['heading_deg'] ?? p['heading'] ?? 0).toDouble();
        final st = _asInt(p['steps']);
        latestPose = Pose(x: x, y: y, heading: hd, steps: st);
        path..clear()..add(Offset(x, y));
      }

      final objsResp = await api.getJson('/api/objects/recent?limit=30');
      final objsList = _toMapList(objsResp, fallbackKey: 'label');
      objects..clear()..addAll(objsList);

      final ocrResp = await api.getJson('/api/ocr/recent?limit=10');
      final ocrList = _toMapList(ocrResp, fallbackKey: 'text');
      ocrTexts..clear()..addAll(ocrList);
    } catch (_) {
      // biarkan senyap; UI tetap jalan
    }
    notifyListeners();
  }

  // ---------- Handler WS ----------
  void _onEvent(Map<String, dynamic> e) {
    final topic = (e['topic'] ?? '') as String;
    final Map<String, dynamic> data =
        (e['data'] is Map) ? Map<String, dynamic>.from(e['data'] as Map) : <String, dynamic>{};

    if (topic == 'nav/indoor_pose') {
      final x  = (data['x'] ?? 0).toDouble();
      final y  = (data['y'] ?? 0).toDouble();
      final hd = (data['heading_deg'] ?? data['heading'] ?? 0).toDouble();
      final st = _asInt(data['steps']);
      latestPose = Pose(x: x, y: y, heading: hd, steps: st);
      path.add(Offset(x, y));
      if (path.length > 1200) path.removeRange(0, path.length - 1200);
    }
    else if (topic == 'vision/objects') {
      final dets = _toMapList(data['detections'], fallbackKey: 'label');
      if (dets.isNotEmpty) {
        objects.insertAll(0, dets);
        if (objects.length > 300) objects.removeRange(300, objects.length);
      }
    }
    else if (topic == 'vision/ocr_text') {
      final text = (data['text'] ?? '').toString();
      if (text.isNotEmpty) {
        ocrTexts.insert(0, {'text': text, 'ts': data['ts']});
        if (ocrTexts.length > 100) ocrTexts.removeRange(100, ocrTexts.length);
        tts.speak(text);
      }
    }

    notifyListeners();
  }

  // ---------- Actions ----------
  Future<void> triggerOcr() async {
    await api.postJson('/api/ocr/trigger', {'source': 'mobile'});
  }

  Future<void> setMode(String mode) async {
    await api.postJson('/api/mode', {'mode': mode});
  }

  Future<void> connectBle() async { bleConnected = true; notifyListeners(); }
  Future<void> disconnectBle() async { bleConnected = false; notifyListeners(); }

  @override
  void dispose() {
    _wsSub?.cancel();
    ws.close();
    super.dispose();
  }
}
