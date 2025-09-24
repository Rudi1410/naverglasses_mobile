// lib/src/pages/start_page.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/gradient_bg.dart';

class StartPage extends StatelessWidget {
  const StartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomSafe = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: GradientBg(
        // Putih di atas, biru di bawah (sesuai Figma)
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: const [Color(0xFF2F80ED), Color(0xFFFFFFFF)],
        stops: const [0.51, 0.90],
        child: SafeArea(
          child: Column(
            children: [
              // ======= TENGAH (brand image di center, diturunkan sedikit) =======
              Expanded(
                child: Align(
                  alignment: const Alignment(0, 0.10), // geser sedikit ke bawah
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: const [
                      _BrandHero(),   // Gambar Group9.png
                      SizedBox(height: 12),
                      _TaglineChip(), // Poppins Medium 13
                    ],
                  ),
                ),
              ),

              // ======= CTA BAWAH =======
              _PrimaryCta(
                text: 'Mulai',
                onTap: () => Navigator.pushNamed(context, '/pair'), // <-- ke SAMBUNGKAN dulu
              ),
              const SizedBox(height: 10),
              const Opacity(
                opacity: .75,
                child: Text(
                  'hubungkan ke naver glasses.',
                  style: TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 16 + bottomSafe),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hero brand image (gabungan teks + ikon) dari assets/branding/Group9.png
class _BrandHero extends StatelessWidget {
  const _BrandHero();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final maxW = c.maxWidth;
        // Skala proporsional & aman di semua device
        final double w = (maxW * 0.68).clamp(220.0, 380.0);

        return Semantics(
          label: 'Naver Glasses',
          image: true,
          child: SizedBox(
            width: w,
            child: Image.asset(
              'assets/branding/Group9.png',
              fit: BoxFit.contain,
            ),
          ),
        );
      },
    );
  }
}

class _TaglineChip extends StatelessWidget {
  const _TaglineChip();
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.18),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withOpacity(0.25)),
        ),
        child: Text(
          'Asisten AI untuk Tunanetra',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 13,                // Poppins 13
            fontWeight: FontWeight.w500, // Medium
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}

/// Tombol putih besar “Mulai”
class _PrimaryCta extends StatelessWidget {
  const _PrimaryCta({required this.text, required this.onTap});
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Material(
        color: Colors.white,
        elevation: 0,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 6)),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                _CtaIcon(),
                SizedBox(width: 10),
                _CtaText(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CtaIcon extends StatelessWidget {
  const _CtaIcon();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(color: Color(0xFFEAF2FF), shape: BoxShape.circle),
      child: const Icon(Icons.play_arrow_rounded, size: 24, color: Color(0xFF2563EB)),
    );
  }
}

class _CtaText extends StatelessWidget {
  const _CtaText();
  @override
  Widget build(BuildContext context) {
    return Text(
      'Mulai',
      style: GoogleFonts.poppins(
        color: Color(0xFF2563EB),
        fontWeight: FontWeight.w800,
        fontSize: 20,
        letterSpacing: .2,
      ),
    );
  }
}
