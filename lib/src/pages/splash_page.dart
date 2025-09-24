// lib/src/pages/splash_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  static const route = '/';

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ac;
  late final Animation<double> _fade;
  late final Animation<double> _slideUp;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fade = CurvedAnimation(parent: _ac, curve: Curves.easeOutCubic);
    _slideUp = Tween<double>(begin: 14, end: 0).animate(
      CurvedAnimation(parent: _ac, curve: Curves.easeOutCubic),
    );
    _ac.forward();

    // Auto-lanjut ke StartPage setelah 1.2s
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/start');
    });
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scale = (size.width / 390).clamp(0.9, 1.15);
    final titleSize = 48.0 * scale;

    return GestureDetector(
      onTap: () => Navigator.of(context).pushReplacementNamed('/start'),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: const Color(0xFF2F80ED),
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: const Color(0xFF2F80ED),
          body: Stack(
            children: [
              // ===== Background gradient + glow strip (sesuai desain) =====
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.35, 0.55, 1.0],
                      colors: const [
                        Color(0xFFEAF2FF), // near-white top
                        Color(0xFFFFFFFF), // bright band
                        Color(0xFF56A0FF), // mid blue
                        Color(0xFF2F80ED), // deep blue bottom
                      ],
                    ),
                  ),
                ),
              ),
              // Tambah "glow" lembut di tengah supaya strip lebih halus
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(0, -0.05),
                        end: Alignment(0, 0.25),
                        colors: [Color(0x66FFFFFF), Color(0x00FFFFFF)],
                      ),
                    ),
                  ),
                ),
              ),

              // ===== Konten: judul + tagline (left aligned) =====
              SafeArea(
                bottom: false,
                child: AnimatedBuilder(
                  animation: _ac,
                  builder: (context, _) {
                    return Padding(
                      padding: EdgeInsets.fromLTRB(24, size.height * 0.22, 24, 0),
                      child: Opacity(
                        opacity: _fade.value,
                        child: Transform.translate(
                          offset: Offset(0, _slideUp.value),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Judul dua baris
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'Naver\n',
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w800,
                                          height: 1.05,
                                          letterSpacing: -0.5,
                                          color: Colors.white,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'Glasses.',
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w800,
                                          height: 1.05,
                                          letterSpacing: -0.5,
                                          color: Colors.white.withOpacity(0.98),
                                        ),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.left,
                                  style: GoogleFonts.poppins(
                                    fontSize: titleSize,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                // Tagline chip
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.18),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.25),
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x33000000),
                                        blurRadius: 8,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    'Asisten AI untuk Tunanetra',
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // ===== Bottom indicator pill =====
              SafeArea(
                top: false,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Container(
                      width: 82,
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.38),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              ),

              // ===== Aksesibilitas (screen reader) =====
              Positioned.fill(
                child: Semantics(
                  label:
                  'Naver Glasses. Asisten AI untuk Tunanetra. Ketuk untuk melanjutkan.',
                  readOnly: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
