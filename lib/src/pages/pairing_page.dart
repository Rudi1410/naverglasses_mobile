// lib/src/pages/pairing_page.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const _blue = Color(0xFF2F80ED);

class PairingPage extends StatelessWidget {
  const PairingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    // Skala responsif buat heading & logo
    final double titleSize = (w * 0.075).clamp(22.0, 28.0);
    final double logoHeight = (w * 0.30).clamp(100.0, 150.0);
    final double buttonHeight = 52.0;

    return Scaffold(
      backgroundColor: _blue,
      body: SafeArea(
        top: true,
        bottom: false,
        left: false,   // biar benar-benar full ke kiri
        right: false,  // dan ke kanan
        child: Column(
          children: [
            const SizedBox(height: 24),

            // ===== KOTAK TRANSLUCENT — FULL L-R =====
            Expanded(
              child: Align(
                alignment: const Alignment(0, -0.05),
                child: Container(
                  width: double.infinity,           // full width
                  margin: EdgeInsets.zero,          // tanpa margin kiri/kanan
                  padding: const EdgeInsets.fromLTRB(24, 30, 24, 26),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: Colors.white.withOpacity(.22),
                      width: 1,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x3316276B),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Judul lebih besar
                      Text(
                        'Naver Glasses',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: titleSize,
                          letterSpacing: .3,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Logo diperbesar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          'assets/branding/logo.png',
                          height: logoHeight,
                          fit: BoxFit.contain,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Tombol melebar
                      SizedBox(
                        width: double.infinity,
                        height: buttonHeight,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: _blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            textStyle: GoogleFonts.poppins(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          onPressed: () => Navigator.pushNamed(context, '/scan'),
                          child: const Text('Sambungkan'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
