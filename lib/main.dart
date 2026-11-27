import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:wallpaper_manager_plus/wallpaper_manager_plus.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent));
  runApp(const WallpaperProApp());
}

class WallpaperProApp extends StatelessWidget {
  const WallpaperProApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Wallpaper Pro',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(useMaterial3: true).copyWith(
            scaffoldBackgroundColor: const Color(0xFF0B0B14),
            colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF7C4DFF), brightness: Brightness.dark)),
        home: const Shell(),
      );
}

// Test wallpaper'ler (kod bilen dörediler, 2160x3840 = 4K dik)
const wallNames = ['Neon Aurora', 'Sunset Cube', 'Ocean Glass', 'Violet Orb'];
const palettes = [
  [Color(0xFF00F5A0), Color(0xFF00D9F5), Color(0xFF7C4DFF)],
  [Color(0xFFFF512F), Color(0xFFDD2476), Color(0xFFFFC371)],
  [Color(0xFF0F2027), Color(0xFF2C7DA0), Color(0xFF61DAFB)],
  [Color(0xFF8E2DE2), Color(0xFF4A00E0), Color(0xFFFF6EC7)],
];

void paintWall(Canvas c, Size s, int i) {
  final p = palettes[i];
  final r = Random(i * 77 + 3);
  c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, Offset(s.width, s.height),
            [p[0], p[1], p[2]], [0, .55, 1]));
  for (int k = 0; k < 7; k++) {
    final cx = r.nextDouble() * s.width;
    final cy = r.nextDouble() * s.height;
    final rad = s.width * (0.12 + r.nextDouble() * 0.28);
    c.drawCircle(
        Offset(cx, cy),
        rad,
        Paint()
          ..shader = ui.Gradient.radial(
              Offset(cx - rad * .35, cy - rad * .35), rad * 1.3, [
            Colors.white.withOpacity(.85),
            p[k % 3].withOpacity(.9),
            Colors.black.withOpacity(.55)
          ], [0, .45, 1]));
  }
  for (int k = 0; k < 3; k++) {
    final cx = s.width * (.2 + r.nextDouble() * .6);
    final cy = s.height * (.15 + r.nextDouble() * .7);
    c.drawCircle(
        Offset(cx, cy),
        s.width * (.25 + k * .08),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s.width * .018
          ..color = Colors.white.withOpacity(.22));
  }
  c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, s.height * .6), Offset(0, s.height),
            [Colors.transparent, Colors.black.withOpacity(.4)]));
}

class WallPainter extends CustomPainter {
  final int i;
  WallPainter(this.i);
  @override
  void paint(Canvas c, Size s) => paintWall(c, s, i);
  @override
  bool shouldRepaint(covariant WallPainter o) => o.i != i;
}

Future<File> render4K(int i) async {
  const size = Size(2160, 3840);
  final rec = ui.PictureRecorder();
  paintWall(Canvas(rec), size, i);
  final img = await rec.endRecording().toImage(2160, 3840);
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  final dir = await getTemporaryDirectory();
  final f = File('${dir.path}/wall_$i.png');
  await f.writeAsBytes(bytes!.buffer.asUint8List());
  return f;
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: tab == 0
              ? HeroPage(key: const ValueKey(0), onStart: () => setState(() => tab = 1))
              : const GalleryPage(key: ValueKey(1))),
      bottomNavigationBar: SizedBox(
        height: 110,
        child: Stack(alignment: Alignment.bottomCenter, children: [
          Container(
            height: 70,
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            decoration: BoxDecoration(
                color: const Color(0xFF16162A).withOpacity(.95),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white12)),
            child: Row(children: [
              Expanded(
                  child: IconButton(
                      icon: Icon(Icons.home_rounded,
                          color: tab == 0 ? Colors.white : Colors.white38, size: 28),
                      onPressed: () => setState(() => tab = 0))),
              const SizedBox(width: 90),
              Expanded(
                  child: IconButton(
                      icon: const Icon(Icons.info_outline_rounded,
                          color: Colors.white38, size: 28),
                      onPressed: () => showAboutDialog(
                          context: context,
                          applicationName: 'Wallpaper Pro',
                          applicationVersion: '1.0.0'))),
            ]),
          ),
          Positioned(
            bottom: 42,
            child: GestureDetector(
              onTap: () => setState(() => tab = 1),
              child: Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                        colors: [Color(0xFFFF6EC7), Color(0xFF7C4DFF), Color(0xFF00D9F5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight),
                    border: Border.all(color: const Color(0xFF0B0B14), width: 5),
                    boxShadow: [
                      BoxShadow(
                          color: const Color(0xFF7C4DFF).withOpacity(.6),
                          blurRadius: 24,
                          spreadRadius: 1)
                    ]),
                child: const Icon(Icons.photo_library_rounded, size: 34, color: Colors.white),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class HeroPage extends StatefulWidget {
  final VoidCallback onStart;
  const HeroPage({super.key, required this.onStart});
  @override
  State<HeroPage> createState() => _HeroPageState();
}

class _HeroPageState extends State<HeroPage> with SingleTickerProviderStateMixin {
  late final AnimationController ac =
      AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat(reverse: true);
  @override
  void dispose() {
    ac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ac,
      builder: (_, __) {
        final t = ac.value;
        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1 + t, -1),
              end: Alignment(1 - t, 1),
              colors: const [
                Color(0xFFFF512F), Color(0xFFDD2476), Color(0xFF8E2DE2),
                Color(0xFF4A00E0), Color(0xFF00D9F5)
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                      color: Colors.black.withOpacity(.35),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white54)),
                  child: const Text('4K PRO',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 4)),
                ),
                const SizedBox(height: 24),
                const Text('3D Wallpapers',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 46,
                        fontWeight: FontWeight.w900,
                        height: 1.05,
                        shadows: [Shadow(color: Colors.black38, blurRadius: 20, offset: Offset(0, 6))])),
                const SizedBox(height: 10),
                const Text('Wallpaper Pro',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w300, letterSpacing: 3)),
                const SizedBox(height: 36),
                FilledButton.icon(
                  onPressed: widget.onStart,
                  style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16)),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Başla', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                ),
                const SizedBox(height: 90),
              ]),
            ),
          ),
        );
      },
    );
  }
}

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Suratlar', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
          const Text('4K • 2160×3840', style: TextStyle(color: Colors.white54)),
          const SizedBox(height: 14),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.only(bottom: 120),
              itemCount: 4,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 9 / 16),
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => showDialog(context: context, builder: (_) => PreviewDialog(index: i)),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(fit: StackFit.expand, children: [
                    CustomPaint(painter: WallPainter(i)),
                    Positioned(
                        left: 10, bottom: 10,
                        child: Text(wallNames[i],
                            style: const TextStyle(fontWeight: FontWeight.bold, shadows: [
                              Shadow(color: Colors.black54, blurRadius: 8)
                            ]))),
                    Positioned(
                        right: 8, top: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                              color: Colors.black54, borderRadius: BorderRadius.circular(8)),
                          child: const Text('4K', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                        )),
                  ]),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class PreviewDialog extends StatefulWidget {
  final int index;
  const PreviewDialog({super.key, required this.index});
  @override
  State<PreviewDialog> createState() => _PreviewDialogState();
}

class _PreviewDialogState extends State<PreviewDialog> {
  bool busy = false;

  Future<void> apply(int loc) async {
    setState(() => busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    try {
      final f = await render4K(widget.index);
      await WallpaperManagerPlus().setWallpaper(f, loc);
      nav.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Wallpaper goýuldy ✓')));
    } catch (e) {
      if (mounted) setState(() => busy = false);
      messenger.showSnackBar(SnackBar(content: Text('Ýalňyşlyk: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    return Dialog(
      backgroundColor: const Color(0xFF16162A),
      insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            height: h * .46,
            child: AspectRatio(
              aspectRatio: 9 / 16,
              child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: CustomPaint(painter: WallPainter(widget.index))),
            ),
          ),
          const SizedBox(height: 14),
          if (busy)
            const Padding(padding: EdgeInsets.all(14), child: CircularProgressIndicator())
          else ...[
            _btn('Esasy ekrana', Icons.home_rounded, () => apply(WallpaperManagerPlus.homeScreen)),
            _btn('Gulp ekrana', Icons.lock_rounded, () => apply(WallpaperManagerPlus.lockScreen)),
            _btn('Ikisinede', Icons.smartphone_rounded, () => apply(WallpaperManagerPlus.bothScreens),
                primary: true),
          ],
        ]),
      ),
    );
  }

  Widget _btn(String t, IconData ic, VoidCallback f, {bool primary = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: SizedBox(
          width: double.infinity,
          child: primary
              ? FilledButton.icon(onPressed: f, icon: Icon(ic, size: 20), label: Text(t))
              : OutlinedButton.icon(onPressed: f, icon: Icon(ic, size: 20), label: Text(t)),
        ),
      );
}
