// lib/src/pages/nav_outdoor_page.dart
import 'dart:async';
import 'dart:math' show Point, atan2, pi, sin, cos, asin, sqrt;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../services/osrm_service.dart';

class NavOutdoorPage extends StatefulWidget {
  const NavOutdoorPage({super.key});
  @override
  State<NavOutdoorPage> createState() => _NavOutdoorPageState();
}

class _NavOutdoorPageState extends State<NavOutdoorPage> {
  MaplibreMapController? _map;
  LatLng? _start, _dest;
  Line? _routeLine;
  Circle? _cStart, _cDest;

  final _tts = FlutterTts();
  final _osrm = OsrmService();
  StreamSubscription<Position>? _posSub;
  StreamSubscription<dynamic>? _compassSub;

  String _hint = 'Tahan lama di peta untuk set tujuan.';
  String _mode = 'foot';
  bool _guidanceOn = false;
  double? _headingDeg;

  // Fallback Indonesia (Monas) bila GPS belum tersedia
  static const LatLng _fallbackId = LatLng(-6.175392, 106.827153);

  // Style MapLibre → OSM tile (tanpa API key)
  static const _osmStyle = '''
  {
    "version": 8, "name": "OSM Raster",
    "sources": { "osm": { "type": "raster",
      "tiles": ["https://tile.openstreetmap.org/{z}/{x}/{y}.png"],
      "tileSize": 256, "attribution": "© OpenStreetMap contributors" } },
    "layers": [ {"id":"osm","type":"raster","source":"osm"} ]
  }
  ''';

  @override
  void initState() {
    super.initState();
    _initTTS();
    // update kompas
    _compassSub = FlutterCompass.events?.listen((e) {
      if (!mounted) return;
      setState(() => _headingDeg = (e.heading ?? 0));
    });
  }

  Future<void> _initTTS() async {
    await _tts.setLanguage('id-ID');
    await _tts.setSpeechRate(0.92);
  }

  @override
  void dispose() {
    _stopGuidance();
    _compassSub?.cancel();
    _map?.dispose();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final big = ElevatedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      minimumSize: const Size(140, 48),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );

    return Scaffold(
      appBar: AppBar(
        centerTitle: true, // <<< judul di tengah
        title: const Text('Nav Outdoor'),
        actions: [
          IconButton(
            tooltip: 'Ke posisiku',
            onPressed: _centerToUser,
            icon: const Icon(Icons.my_location),
          )
        ],
      ),
      body: Stack(
        children: [
          MaplibreMap(
            styleString: _osmStyle,
            initialCameraPosition: const CameraPosition(
              target: _fallbackId, // <<< mulai dari Indonesia (Monas)
              zoom: 14,
            ),
            myLocationEnabled: true,
            onMapCreated: (c) async {
              _map = c;
              // Begitu map siap, coba pindah kamera ke posisi user
              await _centerToUser(say: true);
            },
            onMapLongClick: _onMapLongClick,
          ),

          // Toolbar atas
          Positioned(
            left: 12, right: 12, top: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(spacing: 10, runSpacing: 10, children: [
                  ElevatedButton(onPressed: _setStartGPS, style: big, child: const Text('Start (GPS)')),
                  ElevatedButton(
                    onPressed: (_start != null && _dest != null) ? _route : null,
                    style: big,
                    child: const Text('Hitung Rute'),
                  ),
                  ElevatedButton(
                    onPressed: (_routeLine != null) ? _toggleGuidance : null,
                    style: _guidanceOn
                        ? big.copyWith(backgroundColor: WidgetStatePropertyAll(Colors.green.shade700))
                        : big,
                    child: Text(_guidanceOn ? 'Panduan: ON' : 'Panduan: OFF'),
                  ),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  _ModeChip(value: 'foot', label: 'Jalan', group: _mode, onChanged: _setMode),
                  const SizedBox(width: 8),
                  _ModeChip(value: 'bike', label: 'Sepeda', group: _mode, onChanged: _setMode),
                  const SizedBox(width: 8),
                  _ModeChip(value: 'car',  label: 'Mobil',  group: _mode, onChanged: _setMode),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Bersihkan',
                    onPressed: _clear,
                    style: IconButton.styleFrom(backgroundColor: Colors.white, fixedSize: const Size(44, 44)),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ]),
                const SizedBox(height: 10),
                _VoiceBanner(text: _hint),
              ],
            ),
          ),

          // Kompas / heading
          if (_headingDeg != null)
            Positioned(
              right: 12, bottom: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.70),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('Kompas: ${_headingDeg!.toStringAsFixed(0)}°',
                    style: const TextStyle(color: Colors.white, fontSize: 14)),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _centerToUser,
        icon: const Icon(Icons.navigation),
        label: const Text('Posisi saya'),
      ),
    );
  }

  // =================== UI actions ===================

  void _setMode(String v) => setState(() => _mode = v);

  Future<void> _setStartGPS() async {
    final st = await Permission.location.request();
    if (!st.isGranted) { _say('Izin lokasi ditolak'); setState(() => _hint = 'Izin lokasi ditolak.'); return; }
    if (!await Geolocator.isLocationServiceEnabled()) {
      _say('Layanan lokasi nonaktif'); setState(() => _hint = 'Location service nonaktif.'); return;
    }
    final p = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.best);
    _start = LatLng(p.latitude, p.longitude);

    if (_cStart != null) { await _map?.removeCircle(_cStart!); _cStart = null; }
    _cStart = await _map?.addCircle(CircleOptions(
      geometry: _start,
      circleRadius: 7.5,
      circleColor: '#FFD60A',
      circleStrokeColor: '#000000',
      circleStrokeWidth: 2.0,
    ));

    setState(() => _hint = 'Titik awal di-set.');
    _say('Titik awal diset');
    await _map?.animateCamera(CameraUpdate.newLatLngZoom(_start!, 16));
  }

  void _onMapLongClick(Point<double> _, LatLng ll) async {
    _dest = ll;
    if (_cDest != null) { await _map?.removeCircle(_cDest!); _cDest = null; }
    _cDest = await _map?.addCircle(CircleOptions(
      geometry: _dest,
      circleRadius: 7.5,
      circleColor: '#0A84FF',
      circleStrokeColor: '#000000',
      circleStrokeWidth: 2.0,
    ));
    setState(() => _hint = 'Tujuan di-set. Tekan Hitung Rute.');
    _say('Tujuan diset. Tekan Hitung Rute');
  }

  Future<void> _route() async {
    final s = _start, d = _dest;
    if (s == null || d == null) return;
    setState(() => _hint = 'Menghitung rute…');
    _say('Menghitung rute');
    try {
      final res = await _osrm.route(s, d, mode: _mode);

      if (_routeLine != null) { await _map?.removeLine(_routeLine!); _routeLine = null; }
      _routeLine = await _map?.addLine(LineOptions(
        geometry: res.points,
        lineWidth: 8.0,
        lineOpacity: 1.0,
        lineColor: '#FF2D55',
      ));

      setState(() => _hint = 'Rute siap. Nyalakan Panduan untuk suara & getaran.');
      _say('Rute siap. Nyalakan panduan untuk suara dan getaran.');
      if (res.points.isNotEmpty) {
        final b = _boundsFrom(res.points);
        await _map?.animateCamera(
          CameraUpdate.newLatLngBounds(b, left: 40, right: 40, top: 120, bottom: 220),
        );
      }
    } catch (e) {
      setState(() => _hint = 'Gagal route: $e');
      _say('Gagal menghitung rute');
    }
  }

  Future<void> _toggleGuidance() async {
    if (_guidanceOn) {
      _stopGuidance();
      setState(() => _hint = 'Panduan dimatikan.');
      _say('Panduan dimatikan.');
    } else {
      final ok = await _startGuidance();
      if (ok) {
        setState(() => _hint = 'Panduan aktif. Ikuti suara dan getaran.');
        _say('Panduan aktif. Ikuti suara dan getaran.');
      }
    }
  }

  Future<bool> _startGuidance() async {
    if (_dest == null) return false;
    _guidanceOn = true;
    WakelockPlus.enable();
    _posSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 3,
      ),
    ).listen(_onPosition);
    return true;
  }

  void _stopGuidance() {
    _guidanceOn = false;
    _posSub?.cancel();
    _posSub = null;
    WakelockPlus.disable();
  }

  // =================== helpers ===================

  /// Pusatkan kamera ke lokasi user (kalau izin & service OK). Kalau gagal → fallback Indonesia.
  Future<void> _centerToUser({bool say = false}) async {
    final st = await Permission.location.request();
    if (!st.isGranted) {
      await _map?.animateCamera(CameraUpdate.newLatLngZoom(_fallbackId, 14));
      if (say) _say('Izin lokasi belum diberikan. Menampilkan peta Indonesia.');
      setState(() => _hint = 'Izin lokasi belum diberikan. Fallback ke Jakarta.');
      return;
    }
    if (!await Geolocator.isLocationServiceEnabled()) {
      await _map?.animateCamera(CameraUpdate.newLatLngZoom(_fallbackId, 14));
      if (say) _say('Layanan lokasi nonaktif. Menampilkan peta Indonesia.');
      setState(() => _hint = 'Location service nonaktif. Fallback ke Jakarta.');
      return;
    }
    try {
      final p = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      final me = LatLng(p.latitude, p.longitude);
      await _map?.animateCamera(CameraUpdate.newLatLngZoom(me, 16));
      if (say) _say('Posisi kamu terdeteksi. Kamera dipusatkan.');
    } catch (_) {
      await _map?.animateCamera(CameraUpdate.newLatLngZoom(_fallbackId, 14));
      if (say) _say('Gagal membaca lokasi. Menampilkan peta Indonesia.');
    }
  }

  Future<void> _onPosition(Position p) async {
    if (!_guidanceOn || _dest == null) return;
    final here = LatLng(p.latitude, p.longitude);
    final d = _haversine(here, _dest!);
    final brg = _bearing(here, _dest!);
    final face = _clockFace(brg, _headingDeg ?? 0);

    if (d < 15) {
      _say('Tiba di tujuan.');
      await HapticFeedback.heavyImpact();
      _stopGuidance();
      return;
    }

    final announce = (d % 50) < 3 || _angleDiff((_headingDeg ?? 0), brg).abs() > 45;
    if (announce) {
      _say('Jarak ${d.toStringAsFixed(0)} meter, arah jam $face');
      final diff = _angleDiff((_headingDeg ?? 0), brg);
      if (diff > 20) {
        await HapticFeedback.mediumImpact();
        await Future.delayed(const Duration(milliseconds: 120));
        await HapticFeedback.mediumImpact();
      } else if (diff < -20) {
        await HapticFeedback.heavyImpact();
      }
    }
  }

  void _clear() async {
    _stopGuidance();
    if (_routeLine != null) { await _map?.removeLine(_routeLine!); _routeLine = null; }
    if (_cStart != null) { await _map?.removeCircle(_cStart!); _cStart = null; }
    if (_cDest != null)  { await _map?.removeCircle(_cDest!);  _cDest  = null; }
    _start = null; _dest = null;
    setState(() => _hint = 'Bersih.');
  }

  // ==== math / geodesy util ====

  LatLngBounds _boundsFrom(List<LatLng> pts) {
    double minLat = pts.first.latitude, maxLat = pts.first.latitude;
    double minLng = pts.first.longitude, maxLng = pts.first.longitude;
    for (final p in pts.skip(1)) {
      if (p.latitude  < minLat) minLat = p.latitude;
      if (p.latitude  > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }
    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  double _haversine(LatLng a, LatLng b) {
    const R = 6371000.0;
    final dLat = (b.latitude - a.latitude) * pi / 180;
    final dLng = (b.longitude - a.longitude) * pi / 180;
    final l1 = a.latitude * pi / 180;
    final l2 = b.latitude * pi / 180;
    final h = (sin(dLat/2)*sin(dLat/2)) + (sin(dLng/2)*sin(dLng/2))*cos(l1)*cos(l2);
    return 2 * R * asin(sqrt(h));
  }

  double _bearing(LatLng a, LatLng b) {
    final lat1 = a.latitude * pi / 180;
    final lat2 = b.latitude * pi / 180;
    final dLng = (b.longitude - a.longitude) * pi / 180;
    final y = sin(dLng) * cos(lat2);
    final x = cos(lat1)*sin(lat2) - sin(lat1)*cos(lat2)*cos(dLng);
    var brg = atan2(y, x) * 180 / pi;
    if (brg < 0) brg += 360;
    return brg;
  }

  double _angleDiff(double head, double brg) => (brg - head + 540) % 360 - 180;

  int _clockFace(double brg, double head) {
    final diff = _angleDiff(head, brg);
    final idx = ((diff + 180) / 30).round();
    return (idx % 12) + 1;
  }

  Future<void> _say(String text) async {
    try { await _tts.speak(text); } catch (_) {}
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({required this.value, required this.label, required this.group, required this.onChanged});
  final String value, label, group;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = value == group;
    return ChoiceChip(
      selected: selected,
      label: Text(label, style: TextStyle(
          fontWeight: FontWeight.w700, color: selected ? Colors.black : Colors.white)),
      onSelected: (_) => onChanged(value),
      selectedColor: const Color(0xFFFFD60A),
      backgroundColor: Colors.black.withOpacity(0.6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.white, width: .6),
      ),
      labelStyle: const TextStyle(fontSize: 14),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    );
  }
}

class _VoiceBanner extends StatelessWidget {
  const _VoiceBanner({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: text,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(.80),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
