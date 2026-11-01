import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const WatercolorStudioApp());
}

class WatercolorStudioApp extends StatelessWidget {
  const WatercolorStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Watercolor Pigment Studio',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF3D5A80),
        scaffoldBackgroundColor: const Color(0xFFFAF7F2),
      ),
      home: const WatercolorScreen(),
    );
  }
}

class _Pigment {
  final String name;
  final Color color;
  const _Pigment(this.name, this.color);
}

class _BrushSplash {
  final Offset center;
  final double radius;
  final Color color;
  final double opacity;
  final int seed;

  const _BrushSplash({
    required this.center,
    required this.radius,
    required this.color,
    required this.opacity,
    required this.seed,
  });
}

class WatercolorScreen extends StatefulWidget {
  const WatercolorScreen({super.key});

  @override
  State<WatercolorScreen> createState() => _WatercolorScreenState();
}

class _WatercolorScreenState extends State<WatercolorScreen> {
  static const List<_Pigment> _pigments = [
    _Pigment('Cadmium Yellow', Color(0xFFF4B942)),
    _Pigment('Alizarin Crimson', Color(0xFFD64550)),
    _Pigment('Ultramarine Blue', Color(0xFF2B59C3)),
    _Pigment('Burnt Sienna', Color(0xFFA0522D)),
    _Pigment('Titanium White', Color(0xFFFDFCF9)),
  ];

  Color _mixedColor = const Color(0xFF2B59C3);
  double _waterDilution = 0.45; // 0.15 .. 0.85
  double _brushSize = 42.0;
  final List<_BrushSplash> _splashes = [];
  final List<Color> _savedSwatches = [
    const Color(0xFF7B9E89),
    const Color(0xFFE08E6D),
    const Color(0xFF5C7AEA),
  ];

  void _blendPigment(Color incoming) {
    setState(() {
      _mixedColor = Color.lerp(_mixedColor, incoming, 0.35)!;
    });
  }

  void _addSplash(Offset pos) {
    setState(() {
      _splashes.add(
        _BrushSplash(
          center: pos,
          radius: _brushSize,
          color: _mixedColor,
          opacity: (1.0 - _waterDilution * 0.65).clamp(0.25, 0.9),
          seed: _splashes.length + 7,
        ),
      );
    });
  }

  void _saveCurrentSwatch() {
    if (_savedSwatches.contains(_mixedColor)) return;
    setState(() {
      if (_savedSwatches.length >= 7) {
        _savedSwatches.removeAt(0);
      }
      _savedSwatches.add(_mixedColor);
    });
  }

  @override
  Widget build(BuildContext context) {
    final hexCode =
        '#${_mixedColor.toARGB32().toRadixString(16).substring(2).toUpperCase()}';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          'Watercolor Studio',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Color(0xFF2B2825),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => setState(() => _splashes.clear()),
            icon: const Icon(Icons.layers_clear, color: Color(0xFF2B2825)),
            tooltip: 'Fresh Paper Sheet',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _mixedColor.withValues(
                      alpha: 1.0 - _waterDilution * 0.4,
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black12, width: 2),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Active Pigment Wash',
                      style: TextStyle(fontSize: 12, color: Color(0xFF6B655E)),
                    ),
                    Text(
                      hexCode,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF2B2825),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                FilledButton.tonalIcon(
                  onPressed: _saveCurrentSwatch,
                  icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                  label: const Text('Save Swatch'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: GestureDetector(
                onTapDown: (d) => _addSplash(d.localPosition),
                onPanUpdate: (d) {
                  if (_splashes.isEmpty ||
                      (d.localPosition - _splashes.last.center).distance > 18) {
                    _addSplash(d.localPosition);
                  }
                },
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFDF9),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE2DCD2)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Stack(
                      children: [
                        CustomPaint(
                          painter: _WatercolorPaperPainter(splashes: _splashes),
                          size: Size.infinite,
                        ),
                        if (_splashes.isEmpty)
                          const Center(
                            child: Text(
                              'Tap or glide across the cold-press paper to paint',
                              style: TextStyle(
                                color: Color(0xFF9C948A),
                                fontSize: 13,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _pigments.map((p) {
                return GestureDetector(
                  onTap: () => _blendPigment(p.color),
                  child: Column(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: p.color,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black26, width: 1.5),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p.name.split(' ').first,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF4F4A44),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.water_drop_outlined,
                  size: 18,
                  color: Color(0xFF3D5A80),
                ),
                Expanded(
                  child: Slider(
                    value: _waterDilution,
                    min: 0.15,
                    max: 0.85,
                    onChanged: (v) => setState(() => _waterDilution = v),
                  ),
                ),
                const Icon(
                  Icons.brush_outlined,
                  size: 18,
                  color: Color(0xFF3D5A80),
                ),
                Expanded(
                  child: Slider(
                    value: _brushSize,
                    min: 22,
                    max: 76,
                    onChanged: (v) => setState(() => _brushSize = v),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 30,
              child: Row(
                children: [
                  const Text(
                    'Palette: ',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 6),
                  ..._savedSwatches.map((swatch) {
                    return GestureDetector(
                      onTap: () => setState(() => _mixedColor = swatch),
                      child: Container(
                        width: 26,
                        height: 26,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: swatch,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.black26),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WatercolorPaperPainter extends CustomPainter {
  final List<_BrushSplash> splashes;
  _WatercolorPaperPainter({required this.splashes});

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in splashes) {
      final rng = Random(s.seed);
      // Layered organic watercolor bloom rings
      for (int layer = 0; layer < 4; layer++) {
        final path = Path();
        const points = 14;
        final layerR = s.radius * (0.75 + layer * 0.14);

        for (int i = 0; i <= points; i++) {
          final angle = (i / points) * pi * 2;
          final wobble = 0.84 + rng.nextDouble() * 0.32;
          final px = s.center.dx + cos(angle) * layerR * wobble;
          final py = s.center.dy + sin(angle) * layerR * wobble;
          if (i == 0) {
            path.moveTo(px, py);
          } else {
            path.lineTo(px, py);
          }
        }
        path.close();

        canvas.drawPath(
          path,
          Paint()
            ..color = s.color.withValues(
              alpha: (s.opacity * 0.32).clamp(0.06, 0.38),
            )
            ..style = PaintingStyle.fill,
        );
      }

      // Subtle pigment edge ring
      canvas.drawCircle(
        s.center,
        s.radius * 1.05,
        Paint()
          ..color = s.color.withValues(
            alpha: (s.opacity * 0.22).clamp(0.05, 0.28),
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WatercolorPaperPainter oldDelegate) => true;
}
