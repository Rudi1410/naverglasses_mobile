// lib/src/pages/device_scan_page.dart
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../app_state.dart';

const _blue = Color(0xFF2F80ED);

class DeviceScanPage extends StatefulWidget {
  const DeviceScanPage({super.key});
  @override
  State<DeviceScanPage> createState() => _DeviceScanPageState();
}

class _DeviceScanPageState extends State<DeviceScanPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ac;
  BluetoothAdapterState _btState = BluetoothAdapterState.unknown;
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat();

    FlutterBluePlus.adapterState.listen((s) {
      if (mounted) setState(() => _btState = s);
    });

    _initPermissions();
  }

  Future<void> _initPermissions() async {
    final reqs = <Permission>[
      if (Platform.isAndroid) ...[
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.locationWhenInUse,
      ] else ...[
        Permission.bluetooth,
      ],
    ];
    final statuses = await reqs.request();
    final ok = statuses.values.every((s) => s.isGranted);
    if (mounted) setState(() => _hasPermission = ok);
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  bool get _bluetoothOn => _btState == BluetoothAdapterState.on;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final needAction = !_hasPermission || !_bluetoothOn;

    return Scaffold(
      backgroundColor: _blue,
      appBar: AppBar(
        backgroundColor: _blue,
        elevation: 0,
        title: const SizedBox.shrink(),
        actions: [
          TextButton(
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              '/', // ganti jika route dashboard berbeda
                  (_) => false,
            ),
            child: Text(
              'Lewati',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),

          // ===== Radar + IKON TENGAH + TEKS (teks diturunkan, ikon tetap center) =====
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) {
                final minSide = math.min(c.maxWidth, c.maxHeight);

                // Skala responsif
                final sweepSize = (minSide * 0.72).clamp(200.0, 380.0);
                final iconSize  = (minSide * 0.16).clamp(64.0, 84.0);
                final titleSize = (minSide * 0.060).clamp(20.0, 26.0);
                final descSize  = (minSide * 0.040).clamp(12.5, 15.5);

                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // Cincin radar
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _RadarRingsPainter(
                          color: Colors.white.withOpacity(.16),
                          strokeWidth: 3,
                        ),
                      ),
                    ),
                    // Sweep radar
                    SizedBox(
                      width: sweepSize,
                      height: sweepSize,
                      child: AnimatedBuilder(
                        animation: _ac,
                        builder: (_, __) {
                          final t = _ac.value;
                          return Transform.rotate(
                            angle: t * 2 * math.pi,
                            child: CustomPaint(
                              painter: _RadarSweepPainter(
                                color: Colors.white.withOpacity(.32),
                                sweepAngle: math.pi / 2.2,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // === IKON: tetap di tengah ===
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        width: iconSize,
                        height: iconSize,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.22),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(.35)),
                        ),
                        child: const Icon(Icons.search_rounded, color: Colors.white, size: 34),
                      ),
                    ),

                    // === TEKS: diturunkan posisinya, ikon tidak terpengaruh ===
                    Align(
                      alignment: const Alignment(0, 0.60), // turunin teks (semakin besar semakin bawah)
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Judul: 1 baris
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'Mencari Naver Glasses...',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: titleSize,
                                letterSpacing: .2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Deskripsi: maksimal 2 baris
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: c.maxWidth * 0.90,
                            ),
                            child: Text(
                              'Pastikan Naver Glasses Anda menyala, lalu nyalakan juga Bluetooth handphone Anda.',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                color: Colors.white.withOpacity(.95),
                                fontSize: descSize,
                                height: 1.32,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // ===== Panel bawah (izin / daftar device) =====
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.18),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(.22)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: needAction
                    ? _NeedBluetoothCard(
                  bluetoothOn: _bluetoothOn,
                  hasPermission: _hasPermission,
                  onOpenSettings: () async => openAppSettings(),
                  onRetry: _initPermissions,
                )
                    : _DevicesList(
                  state: state,
                  onConnected: () {
                    Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
                  },
                  onSkip: () {
                    Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ====== Butuh Bluetooth / Izin
class _NeedBluetoothCard extends StatelessWidget {
  const _NeedBluetoothCard({
    required this.bluetoothOn,
    required this.hasPermission,
    required this.onOpenSettings,
    required this.onRetry,
  });

  final bool bluetoothOn;
  final bool hasPermission;
  final VoidCallback onOpenSettings;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final problems = <String>[
      if (!bluetoothOn) 'Bluetooth anda belum menyala',
      if (!hasPermission) 'Izin Bluetooth belum diberikan',
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          problems.join(' · '),
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          'Naver glasses memerlukan akses Bluetooth.\nTolong izinkan akses di Pengaturan Anda.',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(color: Colors.white.withOpacity(.9), fontSize: 12, height: 1.2),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // OPEN SETTING — biru, teks putih
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w700),
              ),
              onPressed: onOpenSettings,
              child: const Text('Open Setting'),
            ),
            const SizedBox(width: 10),
            FilledButton.tonal(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: _blue,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w700),
              ),
              onPressed: onRetry,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ],
    );
  }
}

/// ====== Daftar perangkat (opsi “Lewati dulu” setelah 8 dtk jika kosong)
class _DevicesList extends StatefulWidget {
  const _DevicesList({
    required this.state,
    required this.onConnected,
    required this.onSkip,
  });

  final AppState state;
  final VoidCallback onConnected;
  final VoidCallback onSkip;

  @override
  State<_DevicesList> createState() => _DevicesListState();
}

class _DevicesListState extends State<_DevicesList> {
  Timer? _skipTimer;
  bool _showSkip = false;

  static const _delayToSkip = Duration(seconds: 8);

  void _startSkipTimer() {
    _skipTimer?.cancel();
    _showSkip = false;
    _skipTimer = Timer(_delayToSkip, () {
      if (mounted) setState(() => _showSkip = true);
    });
  }

  void _hideSkip() {
    _skipTimer?.cancel();
    if (_showSkip && mounted) setState(() => _showSkip = false);
  }

  @override
  void dispose() {
    _skipTimer?.cancel();
    super.dispose();
  }

  bool _looksLikeGlasses(ScanResult r) {
    final n = r.device.advName;
    return n.toLowerCase().contains('naver') ||
        n.toLowerCase().contains('glasses') ||
        n.toLowerCase().startsWith('ng') ||
        n.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230,
      child: StreamBuilder(
        stream: widget.state.ble.scan(),
        builder: (context, snap) {
          final results = (snap.data ?? []) as List;
          final items = results.whereType<ScanResult>().where(_looksLikeGlasses).toList();

          if (items.isEmpty) {
            if (_skipTimer == null || !_skipTimer!.isActive) _startSkipTimer();

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    ),
                    SizedBox(width: 10),
                    Text('Memindai perangkat…',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 10),
                if (_showSkip)
                  Column(
                    children: [
                      Text(
                        'Belum ditemukan? Kamu bisa lewati dulu dan sambungkan nanti di Pengaturan.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(color: Colors.white.withOpacity(.9), fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: _blue,
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                        ),
                        onPressed: widget.onSkip,
                        child: const Text('Lewati dulu'),
                      ),
                    ],
                  ),
              ],
            );
          } else {
            _hideSkip();

            return ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final r = items[i];
                final name = r.device.advName.isNotEmpty ? r.device.advName : r.device.remoteId.str;

                return Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: _blue.withOpacity(.12), shape: BoxShape.circle),
                      child: const Icon(Icons.bluetooth_rounded, color: _blue),
                    ),
                    title: Text(name,
                        style: GoogleFonts.poppins(color: _blue, fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: Text('RSSI ${r.rssi}',
                        style: GoogleFonts.poppins(color: Color(0xFF3C5A99), fontSize: 12)),
                    trailing: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: _blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                      ),
                      onPressed: () async {
                        try {
                          await widget.state.ble.connectTo(r);
                          await widget.state.connectBle();
                          widget.onConnected();
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text('Gagal sambungkan: $e')));
                        }
                      },
                      child: const Text('Sambungkan'),
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}

/// ====== Paint: Radar rings
class _RadarRingsPainter extends CustomPainter {
  _RadarRingsPainter({required this.color, this.strokeWidth = 2});
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final base = math.min(size.width, size.height) * 0.92;
    final radii = [base * .22, base * .42, base * .62, base * .82];
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = color;
    for (final r in radii) {
      canvas.drawCircle(center, r / 2, p);
    }
  }

  @override
  bool shouldRepaint(covariant _RadarRingsPainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}

/// ====== Paint: Radar sweep
class _RadarSweepPainter extends CustomPainter {
  _RadarSweepPainter({required this.color, required this.sweepAngle});
  final Color color;
  final double sweepAngle;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final p = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
        colors: [color, color.withOpacity(0)],
      ).createShader(rect);
    canvas.drawArc(rect, 0, sweepAngle, true, p);
  }

  @override
  bool shouldRepaint(covariant _RadarSweepPainter old) =>
      old.color != color || old.sweepAngle != sweepAngle;
}
