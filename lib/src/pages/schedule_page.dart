// lib/src/pages/schedule_page.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

const kBlue = Color(0xFF2F80ED);
const kSoftBlue = Color(0xFFE9F1FF);

// Tinggi isi grid (2 baris)
const double kFeatureSheetHeight = 276.0;
// Besar "angkat" tepi atas grid, bawah tetap nempel
const double kFeatureSheetTopLift = 55.0;

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});
  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  late final stt.SpeechToText _speech;
  bool _ready = false;
  bool _listening = false;
  String _lastWords = '';

  bool _fullScreen = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initMicAndStart();
  }

  Future<void> _initMicAndStart() async {
    final status = await Permission.microphone.request();
    if (!status.isGranted) return;

    _ready = await _speech.initialize(
      onStatus: (s) =>
          setState(() => _listening = s == 'listening' || _speech.isListening),
      onError: (_) => setState(() => _listening = false),
    );
    if (!mounted || !_ready) return;
    _startListening();
  }

  void _startListening() {
    if (!_ready) return;
    _speech.listen(
      onResult: (res) => setState(() => _lastWords = res.recognizedWords),
      listenMode: stt.ListenMode.dictation,
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
    );
    setState(() => _listening = true);
  }

  void _stopListening() {
    _speech.stop();
    setState(() => _listening = false);
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBlue,

      // GRID PUTIH nempel bawah; tepi atas diangkat via kFeatureSheetTopLift
      bottomNavigationBar: _fullScreen
          ? null
          : SafeArea(
        top: false,
        bottom: false, // biar nempel benar2 ke bawah
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SizedBox(
            height: kFeatureSheetHeight + kFeatureSheetTopLift,
            child: const _FeatureSheet(),
          ),
        ),
      ),

      body: SafeArea(
        top: true,
        bottom: false,
        left: false,
        right: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bodyH = constraints.maxHeight;

            // Sisihkan ruang bawah = tinggi TOTAL grid (isi + top lift)
            final double gridReserve =
            _fullScreen ? 0.0 : (kFeatureSheetHeight + kFeatureSheetTopLift);

            // Area atas (3 ikon tetap)
            const scrollTopPad = 4.0;
            const headerH = 52.0;
            const afterHeader = 8.0;
            const smallBarH = 44.0;
            const afterSmallBar = 10.0;

            // Overhead di dalam kartu (padding & tabbar)
            const cardOverhead = 12.0 + 38.0 + 12.0 + 14.0;

            // Jarak kartu → grid
            const gapAboveGrid = 4.0;

            // Tinggi TabView awal
            double tabHeight = bodyH -
                gridReserve -
                (scrollTopPad +
                    headerH +
                    afterHeader +
                    smallBarH +
                    afterSmallBar) -
                cardOverhead -
                gapAboveGrid;

            // ✅ Safety total untuk compact mode — hindari overflow lintas device/font
            if (!_fullScreen) {
              final bottomInset = MediaQuery.of(context).padding.bottom;
              const compactSafety = 24.0; // margin nyaman agar tidak mentok
              const fudge = 24.0; // guard ekstra untuk variasi font/pixel
              tabHeight -= (bottomInset + compactSafety + fudge);
            }

            tabHeight = tabHeight.clamp(232.0, 560.0);

            // ==== MODE COMPACT (grid terlihat) → TIDAK BISA SCROLL ====
            if (!_fullScreen) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(12, scrollTopPad, 12, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _HeaderBar(
                      title: 'Jadwal Aktivitas',
                      onBack: () => Navigator.maybePop(context),
                      onConnect: () {},
                    ),
                    const SizedBox(height: afterHeader),

                    // 3 ikon kecil (tetap posisinya)
                    Row(
                      children: [
                        const SizedBox(width: 6),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              _smallGhostBtn(Icons.volume_up_rounded,
                                  onTap: () {}),
                              const SizedBox(width: 8),
                              _smallGhostBtn(Icons.info_outline_rounded,
                                  onTap: () {}),
                              const SizedBox(width: 8),
                              _smallGhostBtn(
                                _fullScreen
                                    ? Icons.fullscreen_exit_rounded
                                    : Icons.fullscreen_rounded,
                                onTap: () => setState(() => _fullScreen = true),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: afterSmallBar),

                    // Kartu jadwal dengan tinggi DIHITUNG agar pas
                    _ScheduleCard(
                      tabHeight: tabHeight,
                      listening: _listening,
                      lastWords: _lastWords,
                      onMicTap: () =>
                      _listening ? _stopListening() : _startListening(),
                    ),

                    const SizedBox(height: gapAboveGrid),
                  ],
                ),
              );
            }

            // ==== MODE FULLSCREEN → BOLEH SCROLL ====
            final scrollBottomPad = 12.0; // nyaman saja (grid disembunyikan)
            return SingleChildScrollView(
              padding:
              EdgeInsets.fromLTRB(12, scrollTopPad, 12, scrollBottomPad),
              child: Column(
                children: [
                  _HeaderBar(
                    title: 'Jadwal Aktivitas',
                    onBack: () => Navigator.maybePop(context),
                    onConnect: () {},
                  ),
                  const SizedBox(height: afterHeader),

                  Row(
                    children: [
                      const SizedBox(width: 6),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            _smallGhostBtn(Icons.volume_up_rounded,
                                onTap: () {}),
                            const SizedBox(width: 8),
                            _smallGhostBtn(Icons.info_outline_rounded,
                                onTap: () {}),
                            const SizedBox(width: 8),
                            _smallGhostBtn(
                              Icons.fullscreen_exit_rounded,
                              onTap: () =>
                                  setState(() => _fullScreen = false),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: afterSmallBar),

                  _ScheduleCard(
                    tabHeight:
                    tabHeight, // di full mode juga dihitung dari tinggi layar
                    listening: _listening,
                    lastWords: _lastWords,
                    onMicTap: () =>
                    _listening ? _stopListening() : _startListening(),
                  ),

                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _smallGhostBtn(IconData ic, {VoidCallback? onTap}) {
    return Material(
      color: kBlue.withOpacity(.10),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
            width: 32, height: 32, child: Icon(ic, color: kBlue, size: 18)),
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
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 3))
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Material(
            color: kBlue.withOpacity(.10),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onBack,
              child: const SizedBox(
                width: 34,
                height: 34,
                child: Icon(Icons.arrow_back_ios_new_rounded,
                    color: kBlue, size: 18),
              ),
            ),
          ),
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
                borderRadius: BorderRadius.circular(12),
                onTap: onConnect,
                child: Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Text(
                    'CONNECT',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({
    required this.tabHeight,
    required this.listening,
    required this.lastWords,
    required this.onMicTap,
  });

  final double tabHeight;
  final bool listening;
  final String lastWords;
  final VoidCallback onMicTap;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Container(
        decoration: BoxDecoration(
          color: kSoftBlue,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 4))
          ],
        ),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
        child: Column(
          children: [
            // Indikator biru full segmen TAB (bukan sepanjang teks)
            Container(
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                isScrollable: false,
                indicatorSize: TabBarIndicatorSize.tab,
                indicatorPadding: const EdgeInsets.all(3),
                indicator: BoxDecoration(
                  color: kBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                labelPadding: EdgeInsets.zero,
                labelStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700, fontSize: 12),
                unselectedLabelStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600, fontSize: 12),
                labelColor: Colors.white,
                unselectedLabelColor: kBlue,
                dividerColor: Colors.transparent,
                tabs: const [
                  Tab(text: 'Mendatang'),
                  Tab(text: 'Selesai'),
                  Tab(text: 'Semua'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: tabHeight,
              child: TabBarView(
                children: [
                  _UpcomingTab(
                    listening: listening,
                    lastWords: lastWords,
                    onMicTap: onMicTap,
                  ),
                  const _EmptyTab(text: 'Tidak ada aktivitas selesai.'),
                  const _EmptyTab(
                      text: 'Semua aktivitas akan ditampilkan di sini.'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingTab extends StatelessWidget {
  const _UpcomingTab({
    required this.listening,
    required this.lastWords,
    required this.onMicTap,
  });

  final bool listening;
  final String lastWords;
  final VoidCallback onMicTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final h = c.maxHeight;

        const baseTopH = 112.0;
        const baseGap = 12.0;
        // const baseBottomPad = 10.0; // ❌ tak dipakai agar tidak menambah tinggi total
        const baseBottomRowH = 270.0;
        const baseCircle = 92.0;
        const baseIcon = 30.0;
        const baseBigTitle = 18.0;
        const baseBigTime = 36.0;
        const baseMiniTitle = 14.0;
        const baseChipFont = 11.0;

        // ✅ Izinkan mengecil sampai 58% agar aman di layar sempit
        const desired =
            baseTopH + baseGap + baseBottomRowH /* + baseBottomPad*/; // ≈404
        final scale = (h / desired).clamp(0.58, 1.0);

        final topH = baseTopH * scale;
        final gap = baseGap * scale;

        // Pastikan total tinggi anak == h (tanpa bottomPad untuk cegah overflow)
        final rest = h - topH - gap;
        final bottomH = rest > 0 ? rest : 0.0;

        // === Dua mini-card dengan ukuran SAMA (tinggi & lebar) ===
        final totalMiniAvail = (bottomH - 8).clamp(0.0, bottomH); // 8 = gap vertikal
        final eachMiniH = totalMiniAvail / 2;

        // Skala komponen
        final circleSize = (baseCircle * scale).clamp(60.0, 100.0);
        final iconSize = (baseIcon * scale).clamp(20.0, 34.0);
        final bigTitle = (baseBigTitle * scale).clamp(13.0, 18.0);
        final bigTime = (baseBigTime * scale).clamp(22.0, 36.0);
        final miniTitle = (baseMiniTitle * scale).clamp(11.5, 14.0);
        final chipFont = (baseChipFont * scale).clamp(9.0, 11.0);

        return Column(
          children: [
            SizedBox(
              height: topH,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 6,
                        offset: Offset(0, 2))
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pulang ke rumah',
                            style: GoogleFonts.poppins(
                              color: kBlue,
                              fontWeight: FontWeight.w800,
                              fontSize: bigTitle,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Naik transjakarta S21 menuju ciputat',
                            style: GoogleFonts.poppins(
                                color: Color(0xFF3C5A99),
                                fontSize: 12,
                                height: 1.1),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '20\n19',
                      textAlign: TextAlign.right,
                      style: GoogleFonts.poppins(
                        color: kBlue,
                        fontWeight: FontWeight.w800,
                        fontSize: bigTime,
                        height: .95,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: gap),

            SizedBox(
              height: bottomH,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        if (totalMiniAvail > 0)
                          _miniTaskFixed(
                            height: eachMiniH,
                            title: 'Olahraga',
                            titleSize: miniTitle,
                            leftChip: _chip('Besok', chipFont),
                            rightChip: _chipTime('07.30', chipFont),
                          ),
                        if (totalMiniAvail > 0) const SizedBox(height: 8),
                        if (totalMiniAvail > 0)
                          _miniTaskFixed(
                            height: eachMiniH,
                            title: 'Pemeriksaan Kesehatan Rutin',
                            titleSize: miniTitle,
                            leftChip: _chip('23/11/24', chipFont),
                            rightChip: _chipTime('09.00', chipFont),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MicTile(
                      listening: listening,
                      onTap: onMicTap,
                      lastWords: lastWords,
                      circleSize: circleSize,
                      iconSize: iconSize,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  static Widget _chip(String text, double font) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: kBlue, width: 1.2),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      text,
      style: GoogleFonts.poppins(
        color: kBlue,
        fontWeight: FontWeight.w700,
        fontSize: font,
      ),
    ),
  );

  static Widget _chipTime(String text, double font) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: const BoxDecoration(
      color: Color(0xFFFEEB70),
      borderRadius: BorderRadius.all(Radius.circular(8)),
    ),
    child: Text(
      text,
      style: GoogleFonts.poppins(
        color: Color(0xFF836C05),
        fontWeight: FontWeight.w800,
        fontSize: font,
      ),
    ),
  );

  static Widget _miniTaskFixed({
    required double height,
    required String title,
    required double titleSize,
    required Widget leftChip,
    required Widget rightChip,
  }) {
    return SizedBox(
      height: height,
      width: double.infinity, // lebar penuh kolom (kedua kartu sama lebar)
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16), // match container atas
          boxShadow: const [
            BoxShadow(
                color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2))
          ],
        ),
        // Anti-overflow: skala turun otomatis isi kartu jika sempit
        child: LayoutBuilder(
          builder: (context, cc) {
            return FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: cc.maxWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: kBlue,
                        fontWeight: FontWeight.w800,
                        fontSize: titleSize,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(children: [leftChip, const Spacer(), rightChip]),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MicTile extends StatelessWidget {
  const _MicTile({
    required this.listening,
    required this.onTap,
    required this.lastWords,
    this.circleSize = 92,
    this.iconSize = 30,
  });

  final bool listening;
  final VoidCallback onTap;
  final String lastWords;
  final double circleSize;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2))
        ],
      ),
      // Anti-overflow untuk kolom mic + tombol
      child: LayoutBuilder(
        builder: (context, cc) {
          return FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: cc.maxWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: circleSize,
                    width: circleSize,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: Size.square(circleSize),
                          painter: _DashedCirclePainter(
                              color: kBlue, strokeWidth: 2, gap: 6, dash: 8),
                        ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: listening ? circleSize * 0.62 : circleSize * 0.54,
                          height: listening ? circleSize * 0.62 : circleSize * 0.54,
                          decoration: BoxDecoration(
                              color: kBlue.withOpacity(.1), shape: BoxShape.circle),
                          child: Icon(Icons.mic_rounded,
                              color: listening ? kBlue : kBlue.withOpacity(.8),
                              size: iconSize),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Tambah aktivitas',
                      style: GoogleFonts.poppins(
                          color: kBlue, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  if (lastWords.isNotEmpty)
                    Text('“$lastWords”',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                            color: const Color(0xFF3C5A99), fontSize: 12)),
                  const SizedBox(height: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: kBlue,
                      foregroundColor: Colors.white,
                      padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: onTap,
                    child: Text(
                      listening ? 'Berhenti mendengar' : 'Mulai bicara',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyTab extends StatelessWidget {
  const _EmptyTab({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Center(
      child: Text(text,
          style: GoogleFonts.poppins(
              color: Colors.white, fontWeight: FontWeight.w600)));
}

class _FeatureSheet extends StatelessWidget {
  const _FeatureSheet();
  @override
  Widget build(BuildContext context) {
    final tiles = <_Feature>[
      _Feature(
          icon: Icons.center_focus_weak_rounded,
          label: 'Deteksi\nobjek',
          route: '/objdet'),
      _Feature(icon: Icons.article_rounded, label: 'Membaca\nteks', route: '/ocr'),
      _Feature(
          icon: Icons.location_on_rounded,
          label: 'Navigasi\nluar',
          route: '/nav/outdoor'),
      _Feature(
          icon: Icons.door_front_door_rounded,
          label: 'Navigasi\ndalam',
          route: '/nav/indoor'),
      _Feature(icon: Icons.event_rounded, label: 'Jadwal', route: '/schedule'),
      _Feature(icon: Icons.settings_rounded, label: 'Pengaturan', route: '/settings'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(22), topRight: Radius.circular(22)),
        boxShadow: [
          BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, -2))
        ],
      ),
      child: Padding(
        // padding vertikal simetris
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            const cols = 3;
            const spacing = 14.0;
            const tileHeight = 112.0;
            final tileWidth =
                (constraints.maxWidth - spacing * (cols - 1)) / cols;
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
              itemBuilder: (context, i) =>
                  _FeatureTile(tiles[i], height: tileHeight),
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 68,
              height: 52,
              decoration: BoxDecoration(
                color: kBlue,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x552F80ED), blurRadius: 12, offset: Offset(0, 5))
                ],
              ),
              child: Center(
                  child: Icon(feature.icon, color: Colors.white, size: 26)),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 32,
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

/// Lingkaran putus-putus untuk mic
class _DashedCirclePainter extends CustomPainter {
  _DashedCirclePainter(
      {required this.color,
        required this.strokeWidth,
        required this.gap,
        required this.dash});
  final Color color;
  final double strokeWidth;
  final double gap;
  final double dash;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = color;
    final r = (size.width - strokeWidth) / 2;
    const start = -90.0;
    final circ = 2 * 3.1415926535 * r;
    final n = (circ / (dash + gap)).floor();
    for (int i = 0; i < n; i++) {
      final a =
          (start + (i * (dash + gap)) / r * (180 / 3.1415926535)) *
              (3.1415926535 / 180);
      final sweep = (dash / r);
      canvas.drawArc(
          Rect.fromCircle(center: size.center(Offset.zero), radius: r),
          a,
          sweep,
          false,
          paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter old) =>
      old.color != color ||
          old.strokeWidth != strokeWidth ||
          old.gap != gap ||
          old.dash != dash;
}
