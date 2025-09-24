import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:maplibre_gl/maplibre_gl.dart';

class OsrmService {
  OsrmService({this.base = 'https://router.project-osrm.org'});
  final String base; // bisa diganti ke server OSRM sendiri

  // mode: 'foot' | 'car' | 'bike' (OSRM: foot=walking, car=driving, bike=cycling)
  Future<OsrmResult> route(LatLng start, LatLng dest, {String mode = 'foot'}) async {
    final path = '$base/route/v1/$mode/'
        '${start.longitude},${start.latitude};'
        '${dest.longitude},${dest.latitude}'
        '?overview=full&geometries=geojson&steps=true&annotations=distance';
    final r = await http.get(Uri.parse(path));
    if (r.statusCode != 200) {
      throw Exception('OSRM ${r.statusCode}: ${r.body}');
    }
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    if ((j['code'] as String?) != 'Ok') {
      throw Exception('OSRM error: ${j['code']}');
    }
    final route = (j['routes'] as List).first as Map<String, dynamic>;
    final coords = ((route['geometry'] as Map<String, dynamic>)['coordinates'] as List).cast<List>();
    final points = [
      for (final c in coords) LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble())
    ];

    // kumpulkan instruksi sederhana
    final legs = (route['legs'] as List).cast<Map<String, dynamic>>();
    final steps = <String>[];
    for (final leg in legs) {
      for (final s in (leg['steps'] as List)) {
        final name = (s['name'] ?? '') as String;
        final maneuver = (s['maneuver']?['type'] ?? '') as String;
        final modifier = (s['maneuver']?['modifier'] ?? '') as String;
        final text = _humanize(maneuver, modifier, name);
        if (text.isNotEmpty) steps.add(text);
      }
    }
    return OsrmResult(points, steps);
  }

  String _humanize(String type, String modifier, String name) {
    final road = name.isEmpty ? '' : ' ke $name';
    switch (type) {
      case 'depart':       return 'Mulai perjalanan$road';
      case 'arrive':       return 'Tiba di tujuan';
      case 'turn':         return 'Belok ${_id(modifier)}$road';
      case 'new name':     return 'Terus$road';
      case 'merge':        return 'Gabung ${_id(modifier)}$road';
      case 'on ramp':      return 'Masuk ramp ${_id(modifier)}$road';
      case 'off ramp':     return 'Keluar ramp ${_id(modifier)}$road';
      case 'roundabout':   return 'Masuk bundaran$road';
      case 'rotary':       return 'Masuk putaran$road';
      case 'fork':         return 'Ambil cabang ${_id(modifier)}$road';
      case 'continue':     return 'Lurus$road';
      default:             return name.isNotEmpty ? 'Ke $name' : '';
    }
  }

  String _id(String m) {
    switch (m) {
      case 'left': return 'kiri';
      case 'right': return 'kanan';
      case 'slight left': return 'sedikit ke kiri';
      case 'slight right': return 'sedikit ke kanan';
      case 'sharp left': return 'tajam kiri';
      case 'sharp right': return 'tajam kanan';
      case 'uturn': return 'putar balik';
      default: return m;
    }
  }
}

class OsrmResult {
  OsrmResult(this.points, this.instructions);
  final List<LatLng> points;
  final List<String> instructions;
}
