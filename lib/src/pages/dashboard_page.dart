// lib/src/pages/dashboard_page.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const kBlue = Color(0xFF2F80ED);

// Tinggi KONTEN grid (2 baris ikon) — sama seperti di Schedule
const double kDashFeatureSheetHeight = 276.0;
// Mengangkat TEPI ATAS grid (bawah tetap nempel). Besarkan angka -> sisi atas grid makin naik.
const double kDashFeatureSheetTopLift = 64.0;

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Ruang yang disisihkan di bawah konten scroll supaya tidak ketimpa sheet
    const double bottomReserve =
        kDashFeatureSheetHeight + kDashFeatureSheetTopLift + 12.0;

    return Scaffold(
      backgroundColor: kBlue,

      // === GRID PUTIH sebagai bottomNavigationBar (bawah nempel, atas diangkat) ===
      bottomNavigationBar: SafeArea(
        top: false,
        bottom: false, // penting: benar-benar menempel ke tepi layar bawah
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SizedBox(
            // tinggi total = tinggi isi grid + "top lift" (mengangkat sisi atas)
            height: kDashFeatureSheetHeight + kDashFeatureSheetTopLift,
            child: const _FeatureSheet(),
          ),
        ),
      ),

      // === Area konten di atas sheet ===
      body: SafeArea(
        top: true,
        bottom: false,
        left: false,
        right: false,
        child: SingleChildScrollView(
          // reserve ruang bawah setara tinggi total sheet agar tidak overlap
          padding: const EdgeInsets.fromLTRB(0, 8, 0, bottomReserve),
          child: Column(
            children: const [
              SizedBox(height: 4),
              _HeaderBar(title: 'Naver Glasses View'),
              SizedBox(height: 8),
              _CameraPanel(aspect: 4 / 3),
              SizedBox(height: 20),
              _QuickControlsRow(),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({required this.title, this.onBack, this.onConnect});

  final String title;
  final VoidCallback? onBack;
  final VoidCallback? onConnect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Container(
        height: 52,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 3)),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            _roundIcon(Icons.arrow_back_ios_new_rounded, onBack),
            const Spacer(),
            Text(
              title,
              style: GoogleFonts.poppins(
                color: kBlue,
                fontWeight: FontWeight.w700,
                fontSize: 16,
                letterSpacing: .2,
              ),
            ),
            const Spacer(),
            Container(
              decoration: BoxDecoration(
                color: kBlue,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white, width: 1),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onConnect,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Text(
                      'CONNECT',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        letterSpacing: .2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roundIcon(IconData icon, VoidCallback? onTap) {
    return Material(
      color: kBlue.withOpacity(.10),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(icon, size: 18, color: kBlue),
        ),
      ),
    );
  }
}

class _CameraPanel extends StatelessWidget {
  const _CameraPanel({this.aspect = 16 / 9, this.demoImageUrl});
  final double aspect;
  final String? demoImageUrl;

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (demoImageUrl == null) {
      content = Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1F2937), Color(0xFF0B0F1A)],
          ),
        ),
        child: Stack(
          children: const [
            Positioned.fill(
              child: Align(
                alignment: Alignment(0, 0.25),
                child: SizedBox(height: 3, child: ColoredBox(color: Colors.red)),
              ),
            ),
            Center(child: Icon(Icons.videocam, color: Colors.white54, size: 56)),
          ],
        ),
      );
    } else {
      content = Image.network(
        demoImageUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (c, child, prog) =>
        prog == null ? child : const Center(child: CircularProgressIndicator(color: Colors.white)),
        errorBuilder: (c, e, st) => Container(
          color: Colors.black,
          child: const Center(
            child: Icon(Icons.broken_image_rounded, color: Colors.white54, size: 48),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            AspectRatio(aspectRatio: aspect, child: content),
            Positioned(
              top: 8,
              right: 8,
              child: _circleButton(
                context,
                icon: Icons.info_outline_rounded,
                onTap: () => ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Info stream kamera'))),
              ),
            ),
            Positioned(
              right: 8,
              bottom: 8,
              child: Material(
                color: Colors.white.withOpacity(.25),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Colors.white.withOpacity(.9), width: 1),
                ),
                child: InkWell(
                  onTap: () {},
                  borderRadius: BorderRadius.circular(8),
                  child: const SizedBox(
                    width: 36,
                    height: 28,
                    child: Icon(Icons.fullscreen, size: 18, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleButton(BuildContext context, {required IconData icon, VoidCallback? onTap}) {
    return Material(
      color: Colors.white.withOpacity(.25),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(icon, size: 18, color: Colors.white),
        ),
      ),
    );
  }
}

class _QuickControlsRow extends StatelessWidget {
  const _QuickControlsRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _squareControl(icon: Icons.mic_rounded, onTap: () {}),
          _squareControl(icon: Icons.volume_up_rounded, onTap: () {}),
          _squareControl(icon: Icons.videocam_off_rounded, onTap: () {}),
          _squareControl(icon: Icons.developer_board_rounded, onTap: () {}),
        ],
      ),
    );
  }

  Widget _squareControl({required IconData icon, VoidCallback? onTap}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 60,
          height: 50,
          child: Center(child: Icon(icon, color: kBlue, size: 24)),
        ),
      ),
    );
  }
}

class _FeatureSheet extends StatelessWidget {
  const _FeatureSheet();

  @override
  Widget build(BuildContext context) {
    final tiles = <_Feature>[
      _Feature(icon: Icons.center_focus_weak_rounded, label: 'Deteksi\nobjek', route: '/objdet'),
      _Feature(icon: Icons.article_rounded, label: 'Membaca\nteks', route: '/ocr'),
      _Feature(icon: Icons.location_on_rounded, label: 'Navigasi\nluar', route: '/nav/outdoor'),
      _Feature(icon: Icons.door_front_door_rounded, label: 'Navigasi\ndalam', route: '/nav/indoor'),
      _Feature(icon: Icons.event_rounded, label: 'Jadwal', route: '/schedule'),
      _Feature(icon: Icons.settings_rounded, label: 'Pengaturan', route: '/settings'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(22), topRight: Radius.circular(22)),
        boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, -2))],
      ),
      child: Padding(
        // Top kecil supaya deret ikon tidak “ketarik ke bawah”.
        // Bottom cukup agar ada ruang napas, tapi tetap nempel bawah.
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            const cols = 3;
            const spacing = 14.0;
            const tileHeight = 112.0;
            final tileWidth = (constraints.maxWidth - spacing * (cols - 1)) / cols;
            final ratio = tileWidth / tileHeight;

            return GridView.builder(
              itemCount: tiles.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: spacing,
                crossAxisSpacing: spacing,
                childAspectRatio: ratio,
              ),
              itemBuilder: (context, i) => _FeatureTile(tiles[i], height: tileHeight),
            );
          },
        ),
      ),
    );
  }
}

class _Feature {
  const _Feature({required this.icon, required this.label, required this.route});
  final IconData icon;
  final String label;
  final String route;
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile(this.feature, {required this.height});
  final _Feature feature;
  final double height;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.pushNamed(context, feature.route),
      child: SizedBox(
        height: height,
        child: Column(
          // Pusatkan konten + tinggi label tetap agar baris atas-bawah sejajar
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 68,
              height: 52,
              decoration: BoxDecoration(
                color: kBlue,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(color: Color(0x552F80ED), blurRadius: 12, offset: Offset(0, 5)),
                ],
              ),
              child: Center(child: Icon(feature.icon, color: Colors.white, size: 26)),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 32, // muat 2 baris @font 12, line height 1.2
              child: Center(
                child: Text(
                  feature.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: kBlue,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    height: 1.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
