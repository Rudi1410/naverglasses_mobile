import 'package:flutter/material.dart';
import 'dart:math' as math;

class MiniMap extends StatelessWidget {
  final List<Offset> path;
  final double headingDeg;
  const MiniMap({super.key, required this.path, required this.headingDeg});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MiniMapPainter(path: path, headingDeg: headingDeg),
      child: const SizedBox.expand(),
    );
  }
}

class _MiniMapPainter extends CustomPainter {
  final List<Offset> path;
  final double headingDeg;
  _MiniMapPainter({required this.path, required this.headingDeg});

  @override
  void paint(Canvas c, Size s) {
    final center = Offset(s.width / 2, s.height / 2);

    // Grid tipis
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(.15)
      ..strokeWidth = 1;
    for (double x = 0; x <= s.width; x += 20) {
      c.drawLine(Offset(x, 0), Offset(x, s.height), gridPaint);
    }
    for (double y = 0; y <= s.height; y += 20) {
      c.drawLine(Offset(0, y), Offset(s.width, y), gridPaint);
    }

    if (path.isEmpty) return;

    // Skala & gambar jalur
    const scale = 20.0; // 1 m ≈ 20 px
    final pts = path
        .map((o) => center + Offset(o.dx * scale, -o.dy * scale))
        .toList();

    final pathPaint = Paint()
      ..color = Colors.yellowAccent
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final p = Path();
    if (pts.length == 1) {
      c.drawCircle(pts.first, 2, Paint()..color = Colors.yellowAccent);
    } else {
      p.addPolygon(pts, false);
      c.drawPath(p, pathPaint);
    }

    // Panah heading
    final head = pts.last;
    final rad = headingDeg * math.pi / 180.0;
    final dir = Offset(15 * math.cos(rad), -15 * math.sin(rad));
    c.drawLine(head, head + dir, Paint()..color = Colors.orange..strokeWidth=3);
    c.drawCircle(head, 3, Paint()..color = Colors.orange);
  }

  @override
  bool shouldRepaint(covariant _MiniMapPainter old) =>
      old.path != path || old.headingDeg != headingDeg;
}
