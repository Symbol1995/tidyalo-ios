import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'glyphs.dart';

class RoomView extends StatelessWidget {
  const RoomView({super.key, required this.room, this.tidy = 0, this.dark = false});

  final String room;
  final double tidy;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: RoomPainter(room: room, tidy: tidy, dark: dark),
      child: const SizedBox.expand(),
    );
  }
}

class RoomPainter extends CustomPainter {
  RoomPainter({required this.room, required this.tidy, required this.dark});

  final String room;
  final double tidy;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final p = _palette(room, dark);
    final tidyT = tidy.clamp(0.0, 1.0);
    final wall = Rect.fromLTWH(0, 0, size.width, size.height * 0.46);
    final floor = Rect.fromLTWH(0, size.height * 0.46, size.width, size.height * 0.54);
    final wallPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color.lerp(p.wallA, p.wallLit, tidyT)!, Color.lerp(p.wallB, p.wallLit, tidyT * 0.4)!],
      ).createShader(wall);
    canvas.drawRect(wall, wallPaint);
    canvas.drawRect(
      floor,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.floorA, p.floorB],
        ).createShader(floor),
    );
    _planks(canvas, floor, p.floorLine);
    canvas.drawRect(Rect.fromLTWH(0, size.height * 0.46 - 6, size.width, 8), Paint()..color = p.trim);
    _window(canvas, size, p, tidyT);
    _rug(canvas, size, p);
    _furniture(canvas, size, p);
    if (tidyT > 0.15) {
      final beam = Paint()..color = const Color(0xFFFFF6E4).withValues(alpha: 0.10 + tidyT * 0.18);
      final path = Path()
        ..moveTo(size.width * 0.62, size.height * 0.08)
        ..lineTo(size.width * 0.95, size.height * 0.78)
        ..lineTo(size.width * 0.42, size.height * 0.78)
        ..close();
      canvas.drawPath(path, beam);
    }
  }

  void _planks(Canvas canvas, Rect floor, Color line) {
    final paint = Paint()
      ..color = line
      ..strokeWidth = 1;
    for (var y = floor.top + 18; y < floor.bottom; y += 22) {
      canvas.drawLine(Offset(floor.left, y), Offset(floor.right, y), paint);
    }
  }

  void _window(Canvas canvas, Size size, _RoomPalette p, double tidyT) {
    final frame = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.58, size.height * 0.08, size.width * 0.28, size.height * 0.24),
      const Radius.circular(10),
    );
    canvas.drawRRect(frame, Paint()..color = Color.lerp(const Color(0xFFB7D7EA), const Color(0xFFD7EEF8), tidyT)!);
    canvas.drawRRect(
      frame,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = p.trim,
    );
    final midX = size.width * 0.72;
    final midY = size.height * 0.20;
    final paint = Paint()
      ..color = p.trim
      ..strokeWidth = 4;
    canvas.drawLine(Offset(midX, size.height * 0.08), Offset(midX, size.height * 0.32), paint);
    canvas.drawLine(Offset(size.width * 0.58, midY), Offset(size.width * 0.86, midY), paint);
  }

  void _rug(Canvas canvas, Size size, _RoomPalette p) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(size.width * 0.42, size.height * 0.78), width: size.width * 0.72, height: size.height * 0.22),
      Paint()..color = p.rug,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(size.width * 0.42, size.height * 0.78), width: size.width * 0.48, height: size.height * 0.12),
      Paint()..color = p.rug.withValues(alpha: 0.55),
    );
  }

  void _furniture(Canvas canvas, Size size, _RoomPalette p) {
    switch (room) {
      case 'kitchen':
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(0, size.height * 0.34, size.width, size.height * 0.14), const Radius.circular(8)),
          Paint()..color = p.wood,
        );
        canvas.drawCircle(Offset(size.width * 0.18, size.height * 0.40), 16, Paint()..color = p.trim);
      case 'bathroom':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(size.width * 0.06, size.height * 0.50, size.width * 0.34, size.height * 0.16),
            const Radius.circular(18),
          ),
          Paint()..color = const Color(0xFFF7FBFD),
        );
      case 'study':
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.08, size.height * 0.40, size.width * 0.36, size.height * 0.08), const Radius.circular(6)),
          Paint()..color = p.wood,
        );
      case 'kids':
        canvas.drawCircle(Offset(size.width * 0.16, size.height * 0.22), 10, Paint()..color = const Color(0xFFF2C14E));
        canvas.drawCircle(Offset(size.width * 0.28, size.height * 0.16), 6, Paint()..color = const Color(0xFFE07A9A));
      case 'living':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(size.width * 0.06, size.height * 0.48, size.width * 0.4, size.height * 0.16),
            const Radius.circular(16),
          ),
          Paint()..color = p.accent,
        );
      case 'garage':
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(0, size.height * 0.36, size.width * 0.42, size.height * 0.12), const Radius.circular(4)),
          Paint()..color = const Color(0xFF8E96A3),
        );
      case 'laundry':
        canvas.drawCircle(Offset(size.width * 0.18, size.height * 0.40), 22, Paint()..color = const Color(0xFFF7FBFD));
        canvas.drawCircle(Offset(size.width * 0.18, size.height * 0.40), 12, Paint()..color = const Color(0xFFB7D3E6));
      case 'balcony':
        canvas.drawLine(
          Offset(0, size.height * 0.42),
          Offset(size.width, size.height * 0.42),
          Paint()
            ..color = p.trim
            ..strokeWidth = 5,
        );
      case 'nursery':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(size.width * 0.08, size.height * 0.46, size.width * 0.28, size.height * 0.14),
            const Radius.circular(12),
          ),
          Paint()..color = const Color(0xFFF4D6CF),
        );
      case 'hallway':
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.08, size.height * 0.12, size.width * 0.22, size.height * 0.32), const Radius.circular(8)),
          Paint()..color = p.wood,
        );
      case 'pantry':
        canvas.drawRect(Rect.fromLTWH(0, size.height * 0.18, size.width * 0.18, size.height * 0.26), Paint()..color = p.wood);
      default:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(size.width * 0.05, size.height * 0.48, size.width * 0.42, size.height * 0.14),
            const Radius.circular(12),
          ),
          Paint()..color = p.wood,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(size.width * 0.10, size.height * 0.42, size.width * 0.18, size.height * 0.08),
            const Radius.circular(8),
          ),
          Paint()..color = const Color(0xFFF7F1E6),
        );
    }
    canvas.drawCircle(Offset(size.width * 0.9, size.height * 0.62), 18, Paint()..color = const Color(0xFF6E9A78).withValues(alpha: 0.85));
    canvas.drawCircle(Offset(size.width * 0.9, size.height * 0.56), 10, Paint()..color = const Color(0xFF8FBF8A));
  }

  @override
  bool shouldRepaint(RoomPainter oldDelegate) => oldDelegate.room != room || oldDelegate.tidy != tidy || oldDelegate.dark != dark;
}

class _RoomPalette {
  const _RoomPalette({
    required this.wallA,
    required this.wallB,
    required this.wallLit,
    required this.floorA,
    required this.floorB,
    required this.floorLine,
    required this.trim,
    required this.rug,
    required this.wood,
    required this.accent,
  });

  final Color wallA;
  final Color wallB;
  final Color wallLit;
  final Color floorA;
  final Color floorB;
  final Color floorLine;
  final Color trim;
  final Color rug;
  final Color wood;
  final Color accent;
}

_RoomPalette _palette(String room, bool dark) {
  if (dark) {
    return const _RoomPalette(
      wallA: Color(0xFF3A2C2A),
      wallB: Color(0xFF2A2428),
      wallLit: Color(0xFF4A3A36),
      floorA: Color(0xFF3A3028),
      floorB: Color(0xFF2A241E),
      floorLine: Color(0x224E3B32),
      trim: Color(0xFF8A6A52),
      rug: Color(0xFF3E5348),
      wood: Color(0xFF6A4A32),
      accent: Color(0xFF4E6A58),
    );
  }
  return switch (room) {
    'kitchen' => const _RoomPalette(
      wallA: Color(0xFFFFF6EA),
      wallB: Color(0xFFF3E2C8),
      wallLit: Color(0xFFFFFBF3),
      floorA: Color(0xFFE7C9A4),
      floorB: Color(0xFFD7B48C),
      floorLine: Color(0x33A87848),
      trim: Color(0xFFC9895A),
      rug: Color(0xFFE7B7A4),
      wood: Color(0xFFC9895A),
      accent: Color(0xFF6E9A78),
    ),
    'bathroom' => const _RoomPalette(
      wallA: Color(0xFFF3FAFD),
      wallB: Color(0xFFD5E8F2),
      wallLit: Color(0xFFFFFFFF),
      floorA: Color(0xFFE4EEF2),
      floorB: Color(0xFFD0E0E8),
      floorLine: Color(0x228FB8D6),
      trim: Color(0xFF8FB4C9),
      rug: Color(0xFFB7D3E6),
      wood: Color(0xFFD7C4B0),
      accent: Color(0xFF8FB8D6),
    ),
    'kids' => const _RoomPalette(
      wallA: Color(0xFFFFF3D4),
      wallB: Color(0xFFF8E0C0),
      wallLit: Color(0xFFFFF8E6),
      floorA: Color(0xFFF0D2B4),
      floorB: Color(0xFFE4C09A),
      floorLine: Color(0x33C9895A),
      trim: Color(0xFFE0A878),
      rug: Color(0xFFF0B7C4),
      wood: Color(0xFFE0B07A),
      accent: Color(0xFFE07A9A),
    ),
    'study' => const _RoomPalette(
      wallA: Color(0xFFF4EFE6),
      wallB: Color(0xFFE4DDD2),
      wallLit: Color(0xFFFBF7F0),
      floorA: Color(0xFFD7C4A8),
      floorB: Color(0xFFC8B494),
      floorLine: Color(0x338A5A32),
      trim: Color(0xFF8A6A52),
      rug: Color(0xFF8EAA96),
      wood: Color(0xFF8A5A32),
      accent: Color(0xFF6E9A78),
    ),
    'living' => const _RoomPalette(
      wallA: Color(0xFFF7F1E8),
      wallB: Color(0xFFE7DDD2),
      wallLit: Color(0xFFFFFBF6),
      floorA: Color(0xFFE6D0B6),
      floorB: Color(0xFFD8C0A4),
      floorLine: Color(0x33A87848),
      trim: Color(0xFFC4A484),
      rug: Color(0xFFD7C4E2),
      wood: Color(0xFFC4A484),
      accent: Color(0xFF8EAA96),
    ),
    'garage' => const _RoomPalette(
      wallA: Color(0xFFE7E4DE),
      wallB: Color(0xFFD5D2CC),
      wallLit: Color(0xFFF4F2EE),
      floorA: Color(0xFFC8C6C2),
      floorB: Color(0xFFB4B2AE),
      floorLine: Color(0x228E96A3),
      trim: Color(0xFF8E96A3),
      rug: Color(0xFFB7C4B0),
      wood: Color(0xFF8E96A3),
      accent: Color(0xFF8E96A3),
    ),
    'balcony' => const _RoomPalette(
      wallA: Color(0xFFD7EEF8),
      wallB: Color(0xFFC5E2C8),
      wallLit: Color(0xFFEAF7FC),
      floorA: Color(0xFFE4C8A4),
      floorB: Color(0xFFD4B48C),
      floorLine: Color(0x33C9895A),
      trim: Color(0xFF8A6A52),
      rug: Color(0xFF8FBF8A),
      wood: Color(0xFFC9895A),
      accent: Color(0xFF6E9A78),
    ),
    _ => const _RoomPalette(
      wallA: Color(0xFFF8E7E2),
      wallB: Color(0xFFF3D5CC),
      wallLit: Color(0xFFFFF6F2),
      floorA: Color(0xFFE8CDB4),
      floorB: Color(0xFFDCBBA0),
      floorLine: Color(0x33C9895A),
      trim: Color(0xFFC9895A),
      rug: Color(0xFFD7C8A4),
      wood: Color(0xFFC9895A),
      accent: Color(0xFF6E9A78),
    ),
  };
}

/// A quiet hero used on the home screen: the current room with a few objects.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key, required this.room, required this.kinds});

  final String room;
  final List<String> kinds;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: Stack(
        children: [
          const Positioned.fill(child: SizedBox.shrink()),
          Positioned.fill(child: RoomView(room: room, tidy: 0.25)),
          for (var i = 0; i < kinds.length; i++)
            Positioned(
              left: 28.0 + (i % 3) * 78 + (i.isOdd ? 10 : 0),
              top: 86.0 + (i ~/ 3) * 36 + math.sin(i.toDouble()) * 4,
              width: 78,
              height: 78,
              child: GlyphView(kinds[i]),
            ),
        ],
      ),
    );
  }
}
