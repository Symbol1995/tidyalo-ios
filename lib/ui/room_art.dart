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

  void _box(Canvas canvas, Rect rect, double radius, Color fill, {Color? line, double sw = 3}) {
    final shape = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.drawRRect(shape, Paint()..color = fill);
    if (line != null) {
      canvas.drawRRect(
        shape,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = sw,
      );
    }
  }

  void _window(Canvas canvas, Size size, _RoomPalette p, double tidyT) {
    final frame = Rect.fromLTWH(size.width * 0.62, size.height * 0.06, size.width * 0.28, size.height * 0.26);
    _box(canvas, frame.inflate(8), 12, p.trim);
    _box(canvas, frame, 8, Color.lerp(const Color(0xFF9EC8DE), const Color(0xFFE7F6FF), tidyT)!);
    final bar = Paint()
      ..color = p.trim
      ..strokeWidth = 4;
    canvas.drawLine(Offset(frame.center.dx, frame.top), Offset(frame.center.dx, frame.bottom), bar);
    canvas.drawLine(Offset(frame.left, frame.center.dy), Offset(frame.right, frame.center.dy), bar);
    canvas.drawRect(
      Rect.fromLTWH(frame.left + 6, frame.top + 6, frame.width * 0.28, frame.height * 0.22),
      Paint()..color = const Color(0x66FFFFFF),
    );
    _box(canvas, Rect.fromLTWH(frame.left - 10, frame.top + 8, 12, frame.height * 0.72), 4, p.rug);
    _box(canvas, Rect.fromLTWH(frame.right - 2, frame.top + 8, 12, frame.height * 0.72), 4, p.rug);
  }

  void _rug(Canvas canvas, Size size, _RoomPalette p) {
    final rug = Rect.fromCenter(center: Offset(size.width * 0.48, size.height * 0.78), width: size.width * 0.78, height: size.height * 0.28);
    canvas.drawOval(rug, Paint()..color = p.rug);
    canvas.drawOval(rug.deflate(14), Paint()..color = p.rug.withValues(alpha: 0.72)..style = PaintingStyle.stroke..strokeWidth = 6);
    canvas.drawOval(
      Rect.fromCenter(center: rug.center, width: rug.width * 0.42, height: rug.height * 0.42),
      Paint()..color = const Color(0x22FFFFFF),
    );
  }

  void _plantCorner(Canvas canvas, Size size) {
    final x = size.width * 0.9;
    final y = size.height * 0.58;
    _box(canvas, Rect.fromCenter(center: Offset(x, y + 28), width: 28, height: 22), 6, const Color(0xFFC9895A), line: const Color(0xFF8A5A32), sw: 2);
    canvas.drawOval(Rect.fromCenter(center: Offset(x - 8, y), width: 28, height: 34), Paint()..color = const Color(0xFF6E9A78));
    canvas.drawOval(Rect.fromCenter(center: Offset(x + 10, y - 6), width: 26, height: 32), Paint()..color = const Color(0xFF8FBF8A));
  }

  void _furniture(Canvas canvas, Size size, _RoomPalette p) {
    final w = size.width;
    final h = size.height;
    final ink = const Color(0xFF5A4338);
    switch (room) {
      case 'kitchen':
        _box(canvas, Rect.fromLTWH(0, h * 0.16, w * 0.58, h * 0.16), 6, p.wood, line: ink, sw: 2);
        for (var i = 0; i < 3; i++) {
          _box(canvas, Rect.fromLTWH(8 + i * w * 0.18, h * 0.18, w * 0.15, h * 0.11), 4, const Color(0xFFF6E7D2), line: ink, sw: 1.5);
        }
        _box(canvas, Rect.fromLTWH(0, h * 0.34, w, h * 0.08), 2, const Color(0xFFF7F1E6), line: ink, sw: 2);
        _box(canvas, Rect.fromLTWH(0, h * 0.42, w, h * 0.12), 4, p.wood, line: ink, sw: 2);
        canvas.drawOval(Rect.fromLTWH(w * 0.08, h * 0.35, w * 0.16, h * 0.06), Paint()..color = const Color(0xFFD5E8F2));
        canvas.drawCircle(Offset(w * 0.16, h * 0.38), 5, Paint()..color = const Color(0xFF8FB4C9));
        canvas.drawCircle(Offset(w * 0.72, h * 0.46), 10, Paint()..color = const Color(0xFF3C2F2A));
        canvas.drawCircle(Offset(w * 0.86, h * 0.46), 10, Paint()..color = const Color(0xFF3C2F2A));
      case 'bathroom':
        for (var y = h * 0.28; y < h * 0.46; y += 18) {
          canvas.drawLine(Offset(0, y), Offset(w, y), Paint()..color = const Color(0x228FB8D6));
        }
        _box(canvas, Rect.fromLTWH(w * 0.04, h * 0.48, w * 0.46, h * 0.16), 28, const Color(0xFFF7FBFD), line: ink, sw: 2.5);
        _box(canvas, Rect.fromLTWH(w * 0.08, h * 0.52, w * 0.38, h * 0.08), 16, const Color(0xFFD7EEF8));
        _box(canvas, Rect.fromLTWH(w * 0.62, h * 0.40, w * 0.32, h * 0.08), 6, p.wood, line: ink, sw: 2);
        canvas.drawOval(Rect.fromLTWH(w * 0.70, h * 0.41, w * 0.16, h * 0.05), Paint()..color = const Color(0xFFE4F2FA));
        _box(canvas, Rect.fromLTWH(w * 0.66, h * 0.16, w * 0.24, h * 0.20), 10, const Color(0xFFEAF6FC), line: p.trim, sw: 4);
        _box(canvas, Rect.fromLTWH(w * 0.05, h * 0.18, w * 0.08, h * 0.22), 4, const Color(0xFFF4D6CF), line: ink, sw: 1.5);
      case 'study':
        _box(canvas, Rect.fromLTWH(w * 0.04, h * 0.14, w * 0.22, h * 0.30), 4, p.wood, line: ink, sw: 2);
        for (var i = 0; i < 4; i++) {
          canvas.drawLine(Offset(w * 0.05, h * (0.20 + i * 0.05)), Offset(w * 0.24, h * (0.20 + i * 0.05)), Paint()..color = ink..strokeWidth = 1.4);
        }
        _box(canvas, Rect.fromLTWH(w * 0.08, h * 0.42, w * 0.48, h * 0.07), 4, const Color(0xFF8A5A32), line: ink, sw: 2);
        _box(canvas, Rect.fromLTWH(w * 0.16, h * 0.49, w * 0.08, h * 0.10), 3, p.wood);
        _box(canvas, Rect.fromLTWH(w * 0.40, h * 0.49, w * 0.08, h * 0.10), 3, p.wood);
        canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.22, h * 0.36), width: 36, height: 18), Paint()..color = const Color(0xFFF6E3A4));
      case 'kids':
        _box(canvas, Rect.fromLTWH(w * 0.04, h * 0.46, w * 0.42, h * 0.12), 16, const Color(0xFFF4D6CF), line: ink, sw: 2);
        _box(canvas, Rect.fromLTWH(w * 0.08, h * 0.42, w * 0.16, h * 0.07), 8, const Color(0xFFFFF6EA), line: ink, sw: 1.5);
        _box(canvas, Rect.fromLTWH(w * 0.62, h * 0.30, w * 0.30, h * 0.22), 6, const Color(0xFFFFF3D4), line: ink, sw: 2);
        for (var i = 0; i < 3; i++) {
          canvas.drawCircle(Offset(w * (0.70 + i * 0.08), h * 0.38), 8, Paint()..color = [const Color(0xFFE07A9A), const Color(0xFF8FB8D6), const Color(0xFFF2C14E)][i]);
        }
        canvas.drawCircle(Offset(w * 0.18, h * 0.18), 8, Paint()..color = const Color(0xFFF2C14E));
        canvas.drawCircle(Offset(w * 0.30, h * 0.14), 5, Paint()..color = const Color(0xFFE07A9A));
      case 'living':
        _box(canvas, Rect.fromLTWH(w * 0.04, h * 0.46, w * 0.55, h * 0.16), 18, p.accent, line: ink, sw: 2);
        _box(canvas, Rect.fromLTWH(w * 0.08, h * 0.42, w * 0.16, h * 0.08), 10, const Color(0xFFF7F1E6), line: ink, sw: 1.5);
        _box(canvas, Rect.fromLTWH(w * 0.28, h * 0.42, w * 0.16, h * 0.08), 10, const Color(0xFFF4D6CF), line: ink, sw: 1.5);
        _box(canvas, Rect.fromLTWH(w * 0.22, h * 0.66, w * 0.28, h * 0.06), 8, p.wood, line: ink, sw: 2);
        _box(canvas, Rect.fromLTWH(w * 0.78, h * 0.22, w * 0.16, h * 0.28), 4, p.wood, line: ink, sw: 2);
      case 'garage':
        _box(canvas, Rect.fromLTWH(0, h * 0.34, w * 0.62, h * 0.08), 2, const Color(0xFF8E96A3), line: ink, sw: 2);
        _box(canvas, Rect.fromLTWH(0, h * 0.42, w * 0.62, h * 0.10), 2, const Color(0xFF6E7480), line: ink, sw: 2);
        canvas.drawCircle(Offset(w * 0.12, h * 0.38), 6, Paint()..color = const Color(0xFFE08A4D));
        canvas.drawCircle(Offset(w * 0.22, h * 0.38), 6, Paint()..color = const Color(0xFF8FB8D6));
        _box(canvas, Rect.fromLTWH(w * 0.72, h * 0.18, w * 0.22, h * 0.28), 4, const Color(0xFFD7C4A8), line: ink, sw: 2);
      case 'laundry':
        _box(canvas, Rect.fromLTWH(w * 0.05, h * 0.34, w * 0.24, h * 0.22), 8, const Color(0xFFF7FBFD), line: ink, sw: 2);
        _box(canvas, Rect.fromLTWH(w * 0.32, h * 0.34, w * 0.24, h * 0.22), 8, const Color(0xFFF7FBFD), line: ink, sw: 2);
        canvas.drawCircle(Offset(w * 0.17, h * 0.45), 16, Paint()..color = const Color(0xFFD5E8F2));
        canvas.drawCircle(Offset(w * 0.44, h * 0.45), 16, Paint()..color = const Color(0xFFD5E8F2));
        _box(canvas, Rect.fromLTWH(w * 0.66, h * 0.48, w * 0.22, h * 0.12), 10, const Color(0xFFF4D6CF), line: ink, sw: 2);
      case 'balcony':
        canvas.drawRect(Rect.fromLTWH(0, 0, w, h * 0.42), Paint()..color = const Color(0xFFD7EEF8));
        canvas.drawLine(Offset(0, h * 0.40), Offset(w, h * 0.40), Paint()..color = p.trim..strokeWidth = 8);
        for (var x = 18.0; x < w; x += 28) {
          canvas.drawLine(Offset(x, h * 0.40), Offset(x, h * 0.48), Paint()..color = p.trim..strokeWidth = 3);
        }
        _box(canvas, Rect.fromLTWH(w * 0.06, h * 0.50, w * 0.16, h * 0.10), 6, const Color(0xFFC9895A), line: ink, sw: 2);
        canvas.drawOval(Rect.fromLTWH(w * 0.04, h * 0.40, w * 0.20, h * 0.12), Paint()..color = const Color(0xFF6E9A78));
      case 'nursery':
        _box(canvas, Rect.fromLTWH(w * 0.06, h * 0.40, w * 0.40, h * 0.16), 8, const Color(0xFFF7F1E6), line: ink, sw: 2);
        for (var i = 0; i < 4; i++) {
          canvas.drawLine(Offset(w * (0.10 + i * 0.08), h * 0.40), Offset(w * (0.10 + i * 0.08), h * 0.56), Paint()..color = ink..strokeWidth = 2);
        }
        _box(canvas, Rect.fromLTWH(w * 0.10, h * 0.44, w * 0.28, h * 0.06), 6, const Color(0xFFF4D6CF));
        canvas.drawCircle(Offset(w * 0.26, h * 0.28), 6, Paint()..color = const Color(0xFFF2C14E));
        canvas.drawCircle(Offset(w * 0.26, h * 0.34), 5, Paint()..color = const Color(0xFFE07A9A));
      case 'hallway':
        _box(canvas, Rect.fromLTWH(w * 0.08, h * 0.10, w * 0.28, h * 0.36), 8, const Color(0xFFF6E7D2), line: ink, sw: 3);
        canvas.drawCircle(Offset(w * 0.30, h * 0.30), 4, Paint()..color = const Color(0xFFE2C36A));
        _box(canvas, Rect.fromLTWH(w * 0.48, h * 0.28, w * 0.40, h * 0.08), 4, p.wood, line: ink, sw: 2);
        canvas.drawCircle(Offset(w * 0.56, h * 0.26), 8, Paint()..color = const Color(0xFF8FB8D6));
        canvas.drawCircle(Offset(w * 0.70, h * 0.25), 8, Paint()..color = const Color(0xFFF4D6CF));
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.18, h * 0.62, w * 0.64, h * 0.10), const Radius.circular(8)),
          Paint()..color = p.rug,
        );
      case 'pantry':
        _box(canvas, Rect.fromLTWH(0, h * 0.14, w * 0.34, h * 0.32), 4, p.wood, line: ink, sw: 2);
        for (var i = 0; i < 3; i++) {
          canvas.drawLine(Offset(4, h * (0.22 + i * 0.08)), Offset(w * 0.32, h * (0.22 + i * 0.08)), Paint()..color = ink..strokeWidth = 2);
          canvas.drawRRect(
            RRect.fromRectAndRadius(Rect.fromLTWH(10 + (i % 2) * 18, h * (0.16 + i * 0.08), 16, 18), const Radius.circular(4)),
            Paint()..color = const Color(0xFFD7E8C8),
          );
        }
        _box(canvas, Rect.fromLTWH(0, h * 0.46, w, h * 0.06), 2, const Color(0xFFF7F1E6), line: ink, sw: 2);
      default:
        _box(canvas, Rect.fromLTWH(w * 0.04, h * 0.40, w * 0.08, h * 0.22), 6, p.wood, line: ink, sw: 2);
        _box(canvas, Rect.fromLTWH(w * 0.10, h * 0.46, w * 0.46, h * 0.14), 12, const Color(0xFFF7F1E6), line: ink, sw: 2);
        _box(canvas, Rect.fromLTWH(w * 0.14, h * 0.42, w * 0.14, h * 0.07), 8, const Color(0xFFF4D6CF), line: ink, sw: 1.5);
        _box(canvas, Rect.fromLTWH(w * 0.32, h * 0.42, w * 0.14, h * 0.07), 8, const Color(0xFFE7D3B0), line: ink, sw: 1.5);
        _box(canvas, Rect.fromLTWH(w * 0.70, h * 0.36, w * 0.18, h * 0.10), 6, p.wood, line: ink, sw: 2);
        canvas.drawOval(Rect.fromLTWH(w * 0.74, h * 0.30, 22, 16), Paint()..color = const Color(0xFFF6E3A4));
    }
    _plantCorner(canvas, size);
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

/// Home preview: the current room already looking lived-in.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key, required this.room, required this.kinds});

  final String room;
  final List<String> kinds;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 18, offset: Offset(0, 8))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Stack(
          children: [
            Positioned.fill(child: RoomView(room: room, tidy: 0.15)),
            for (var i = 0; i < kinds.length; i++)
              Positioned(
                left: 18.0 + (i % 4) * 72 + (i.isOdd ? 8 : 0),
                top: 108.0 + (i ~/ 4) * 42 + math.sin(i * 1.3) * 6,
                width: 64,
                height: 64,
                child: Transform.rotate(angle: ((i % 5) - 2) * 0.08, child: GlyphView(kinds[i])),
              ),
          ],
        ),
      ),
    );
  }
}
