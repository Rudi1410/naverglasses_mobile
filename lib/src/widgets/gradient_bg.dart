import 'package:flutter/material.dart';

/// Latar gradasi yang bisa diatur warna & stops-nya.
/// Default: biru → putih sesuai figma (2F80ED @51% → FFFFFF @90%).
class GradientBg extends StatelessWidget {
  const GradientBg({
    super.key,
    required this.child,
    this.begin = Alignment.topCenter,
    this.end = Alignment.bottomCenter,
    this.colors = const [Color(0xFF2F80ED), Color(0xFFFFFFFF)],
    this.stops = const [0.51, 0.90],
  });

  final Widget child;
  final AlignmentGeometry begin;
  final AlignmentGeometry end;
  final List<Color> colors;
  final List<double> stops;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: begin,
          end: end,
          colors: colors,
          stops: stops, // penting: agar persis 51% dan 90% seperti di figma
        ),
      ),
      child: child,
    );
  }
}
