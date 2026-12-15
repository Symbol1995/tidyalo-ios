import 'dart:math' as math;

import 'package:flutter/widgets.dart';

class GlyphView extends StatelessWidget {
  const GlyphView(this.kind, {super.key, this.highlighted = false});

  final String kind;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: GlyphPainter(kind, highlighted: highlighted),
      child: const SizedBox.expand(),
    );
  }
}

class GlyphPainter extends CustomPainter {
  GlyphPainter(this.kind, {this.highlighted = false});

  final String kind;
  final bool highlighted;

  @override
  void paint(Canvas canvas, Size size) {
    final d = _D(canvas, size);
    d.shadow();
    final draw = _drawers[kind] ?? _drawers['box']!;
    draw(d, _tones[kind] ?? const _Tone(Color(0xFFE7D3B0), Color(0xFFC4A27A), Color(0xFFFFF6EA)));
    if (highlighted) {
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.shortestSide * 0.045
        ..color = const Color(0xFFE7B23C);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.shortestSide * 0.22)),
        ring,
      );
    }
  }

  @override
  bool shouldRepaint(GlyphPainter oldDelegate) => oldDelegate.kind != kind || oldDelegate.highlighted != highlighted;
}

class _Tone {
  const _Tone(this.fill, this.deep, this.soft);
  final Color fill;
  final Color deep;
  final Color soft;
}

const _ink = Color(0xFF5A4338);
const _leaf = Color(0xFF6E9A78);
const _leafDeep = Color(0xFF4E7A58);

const _tones = <String, _Tone>{
  'pillow': _Tone(Color(0xFFF4D6CF), Color(0xFFE2B2A8), Color(0xFFFFF7F4)),
  'blanket': _Tone(Color(0xFFD7C4E8), Color(0xFFB79AD0), Color(0xFFF7F1FB)),
  'lamp': _Tone(Color(0xFFF6E3A4), Color(0xFFE2C36A), Color(0xFFFFF8E4)),
  'book': _Tone(Color(0xFFE7D3B0), Color(0xFFC4A27A), Color(0xFFFFF6EA)),
  'slipper': _Tone(Color(0xFFF0B7A4), Color(0xFFD98976), Color(0xFFFFF1EC)),
  'alarm': _Tone(Color(0xFFF7F1E6), Color(0xFFE0C48A), Color(0xFFFFFFFF)),
  'frame': _Tone(Color(0xFFC9895A), Color(0xFF8FB8D6), Color(0xFFFFF6EA)),
  'plant': _Tone(Color(0xFF8FBF8A), Color(0xFFC9895A), Color(0xFFDDF0D4)),
  'mug': _Tone(Color(0xFFF7F1E6), Color(0xFFE7B7C8), Color(0xFFFFFFFF)),
  'plate': _Tone(Color(0xFFF7F4EE), Color(0xFFE4D5C4), Color(0xFFFFFFFF)),
  'spoon': _Tone(Color(0xFFD9DEE6), Color(0xFFB7C0CC), Color(0xFFF4F7FA)),
  'apple': _Tone(Color(0xFFE46B5A), Color(0xFFC4483A), Color(0xFFFFD0C8)),
  'jar': _Tone(Color(0xFFD7E8C8), Color(0xFFB7CFA4), Color(0xFFF4FAF0)),
  'teapot': _Tone(Color(0xFFF4E4EA), Color(0xFFE2B7C6), Color(0xFFFFF8FA)),
  'pan': _Tone(Color(0xFF6E7480), Color(0xFF4E5560), Color(0xFFB8BEC8)),
  'bottle': _Tone(Color(0xFFD5EAF4), Color(0xFFB7D4E6), Color(0xFFF4FBFE)),
  'soap': _Tone(Color(0xFFF8E7C2), Color(0xFFE6D09A), Color(0xFFFFF8EA)),
  'towel': _Tone(Color(0xFFBFD8EA), Color(0xFF8FB8D6), Color(0xFFF3F9FC)),
  'brush': _Tone(Color(0xFFC9895A), Color(0xFF8A5A32), Color(0xFFF3E0CC)),
  'candle': _Tone(Color(0xFFFFF6EA), Color(0xFFF2C14E), Color(0xFFFFFFFF)),
  'mirror': _Tone(Color(0xFFD5E4F2), Color(0xFFC9895A), Color(0xFFF7FBFE)),
  'duck': _Tone(Color(0xFFF6D56A), Color(0xFFE2B43A), Color(0xFFFFF3C4)),
  'pencil': _Tone(Color(0xFFF2C14E), Color(0xFFE08A4D), Color(0xFFFFF6D4)),
  'notebook': _Tone(Color(0xFFF7F1E6), Color(0xFF6E9A78), Color(0xFFFFFFFF)),
  'globe': _Tone(Color(0xFF8FB8D6), Color(0xFF6E9A78), Color(0xFFE7F4FA)),
  'headphones': _Tone(Color(0xFF3C2F2A), Color(0xFF6E9A78), Color(0xFF8A7368)),
  'teddy': _Tone(Color(0xFFC9895A), Color(0xFFA86B3C), Color(0xFFE8C09A)),
  'block': _Tone(Color(0xFFF0B7A4), Color(0xFFE08A6D), Color(0xFFFFE4DC)),
  'crayon': _Tone(Color(0xFFE07A9A), Color(0xFFC45C78), Color(0xFFFFD0DE)),
  'ball': _Tone(Color(0xFF6E9A78), Color(0xFFF7F1E6), Color(0xFFD7EBDA)),
  'cushion': _Tone(Color(0xFFB7D3E6), Color(0xFF8FB4C9), Color(0xFFF4FAFD)),
  'remote': _Tone(Color(0xFF3C2F2A), Color(0xFF6E7480), Color(0xFF8A7368)),
  'vase': _Tone(Color(0xFFE7B7C8), Color(0xFFD989A4), Color(0xFFFFF0F4)),
  'clock': _Tone(Color(0xFFFFFBF7), Color(0xFFC9895A), Color(0xFFF7F1E6)),
  'glove': _Tone(Color(0xFFF4D6CF), Color(0xFFE2B2A8), Color(0xFFFFF7F4)),
  'box': _Tone(Color(0xFFE7C39A), Color(0xFFC9895A), Color(0xFFFFF1DE)),
  'paint': _Tone(Color(0xFF7EB0D6), Color(0xFF4E86B0), Color(0xFFD6EAF6)),
  'boot': _Tone(Color(0xFF6E5848), Color(0xFF4A382C), Color(0xFFC4A890)),
  'basket': _Tone(Color(0xFFE2B07A), Color(0xFFC9895A), Color(0xFFFFE8CC)),
  'yarn': _Tone(Color(0xFFE7B7C8), Color(0xFFD989A4), Color(0xFFFFF0F4)),
  'iron': _Tone(Color(0xFFD5D8DE), Color(0xFF8E96A3), Color(0xFFF4F6F8)),
  'hanger': _Tone(Color(0xFFC9895A), Color(0xFF8A5A32), Color(0xFFF3E0CC)),
  'flower': _Tone(Color(0xFFF0B7A4), Color(0xFFF6E3A4), Color(0xFFFFF1EC)),
  'watering': _Tone(Color(0xFF8FB8D6), Color(0xFF6E9A78), Color(0xFFE7F4FA)),
  'seed': _Tone(Color(0xFFC4A27A), Color(0xFF8A5A32), Color(0xFFF3E0CC)),
  'trowel': _Tone(Color(0xFF8E96A3), Color(0xFFC9895A), Color(0xFFE4E7EC)),
  'key': _Tone(Color(0xFFE2C36A), Color(0xFFC9895A), Color(0xFFFFF3CC)),
  'umbrella': _Tone(Color(0xFFE07A9A), Color(0xFFF7F1E6), Color(0xFFFFD6E4)),
  'shoe': _Tone(Color(0xFFF7F1E6), Color(0xFFE08A6D), Color(0xFFFFFFFF)),
  'mail': _Tone(Color(0xFFF7F1E6), Color(0xFFE08A6D), Color(0xFFFFF8F2)),
  'can': _Tone(Color(0xFFD7C4E8), Color(0xFFB79AD0), Color(0xFFF7F1FB)),
  'spice': _Tone(Color(0xFFE08A4D), Color(0xFFC45C3A), Color(0xFFFFE0CC)),
  'bag': _Tone(Color(0xFFD7C4A4), Color(0xFFC9895A), Color(0xFFF6EBD8)),
};

class _D {
  _D(this.canvas, this.size);
  final Canvas canvas;
  final Size size;
  double get u => size.shortestSide / 100;

  void shadow() {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(50 * u, 90 * u), width: 62 * u, height: 16 * u),
      Paint()..color = const Color(0x55000000),
    );
  }

  void rr(double x, double y, double w, double h, double r, Color fill, {Color stroke = _ink, double sw = 4.4}) {
    final rect = RRect.fromRectAndRadius(Rect.fromLTWH(x * u, y * u, w * u, h * u), Radius.circular(r * u));
    canvas.drawRRect(rect, Paint()..color = fill);
    canvas.drawRRect(
      rect,
      Paint()
        ..color = const Color(0xFFFFFBF7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (sw + 2.4) * u,
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = sw * u,
    );
  }

  void circ(double x, double y, double r, Color fill, {Color stroke = _ink, double sw = 4.4}) {
    canvas.drawCircle(Offset(x * u, y * u), r * u, Paint()..color = fill);
    if (stroke.a > 0) {
      canvas.drawCircle(
        Offset(x * u, y * u),
        r * u,
        Paint()
          ..color = const Color(0xFFFFFBF7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (sw + 2.2) * u,
      );
      canvas.drawCircle(
        Offset(x * u, y * u),
        r * u,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = sw * u,
      );
    }
  }

  void oval(double x, double y, double w, double h, Color fill, {Color stroke = _ink, double sw = 4.2, bool lined = true}) {
    final rect = Rect.fromLTWH(x * u, y * u, w * u, h * u);
    canvas.drawOval(rect, Paint()..color = fill);
    if (lined) {
      canvas.drawOval(
        rect,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = sw * u,
      );
    }
  }

  void line(double x1, double y1, double x2, double y2, [Color color = _ink, double sw = 4.2]) {
    canvas.drawLine(
      Offset(x1 * u, y1 * u),
      Offset(x2 * u, y2 * u),
      Paint()
        ..color = color
        ..strokeWidth = sw * u
        ..strokeCap = StrokeCap.round,
    );
  }

  void poly(List<(double, double)> pts, Color fill, {Color stroke = _ink, double sw = 4.2}) {
    final path = Path()..moveTo(pts.first.$1 * u, pts.first.$2 * u);
    for (final p in pts.skip(1)) {
      path.lineTo(p.$1 * u, p.$2 * u);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = sw * u
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void gloss(double x, double y, double w, double h) {
    canvas.drawOval(Rect.fromLTWH(x * u, y * u, w * u, h * u), Paint()..color = const Color(0x55FFFFFF));
  }
}

void _book(_D d, _Tone t) {
  d.rr(22, 20, 58, 62, 6, t.fill);
  d.rr(22, 20, 12, 62, 4, t.deep);
  d.line(44, 38, 70, 38);
  d.line(44, 50, 68, 50);
  d.line(44, 62, 64, 62);
  d.gloss(40, 28, 22, 10);
}

void _pillow(_D d, _Tone t) {
  d.rr(16, 30, 68, 42, 18, t.fill);
  d.line(30, 40, 70, 62, t.deep, 2);
  d.gloss(28, 38, 24, 10);
}

void _blanket(_D d, _Tone t) {
  d.rr(18, 28, 64, 48, 10, t.fill);
  d.line(18, 44, 82, 44, t.deep, 2.2);
  d.line(18, 58, 82, 58, t.deep, 2.2);
  d.gloss(26, 32, 20, 8);
}

void _lamp(_D d, _Tone t) {
  d.poly([(30, 48), (70, 48), (62, 22), (38, 22)], t.fill);
  d.line(50, 48, 50, 70);
  d.rr(36, 68, 28, 8, 4, t.deep);
  d.circ(50, 34, 3, const Color(0xFFFFF6D0), stroke: const Color(0x00FFFFFF), sw: 0);
}

void _slipper(_D d, _Tone t) {
  d.oval(16, 40, 66, 30, t.fill);
  d.rr(18, 46, 22, 20, 10, t.deep);
  d.gloss(30, 46, 18, 8);
}

void _alarm(_D d, _Tone t) {
  d.circ(50, 54, 24, t.fill);
  d.line(50, 54, 50, 40, _ink, 2.4);
  d.line(50, 54, 62, 58, _ink, 2.4);
  d.circ(28, 28, 8, t.deep);
  d.circ(72, 28, 8, t.deep);
  d.line(34, 34, 40, 40);
  d.line(66, 34, 60, 40);
}

void _frame(_D d, _Tone t) {
  d.rr(22, 16, 56, 66, 6, t.fill);
  d.rr(32, 26, 36, 40, 4, t.deep);
  d.poly([(34, 60), (46, 42), (58, 60)], _leaf);
}

void _plant(_D d, _Tone t) {
  d.rr(36, 58, 28, 22, 6, t.deep);
  d.oval(22, 30, 26, 34, _leaf);
  d.oval(40, 18, 28, 40, t.fill);
  d.oval(52, 32, 24, 30, _leafDeep);
  d.line(50, 48, 50, 60, _leafDeep, 2.4);
}

void _mug(_D d, _Tone t) {
  d.rr(24, 28, 40, 46, 10, t.fill);
  d.oval(56, 38, 20, 22, t.soft);
  d.oval(60, 42, 12, 14, const Color(0x00000000));
  d.line(34, 40, 54, 40, t.deep, 3);
  d.gloss(30, 34, 14, 8);
}

void _plate(_D d, _Tone t) {
  d.oval(14, 28, 72, 46, t.deep);
  d.oval(24, 36, 52, 30, t.fill);
  d.gloss(32, 42, 18, 8);
}

void _spoon(_D d, _Tone t) {
  d.oval(34, 16, 32, 28, t.fill);
  d.rr(46, 40, 8, 40, 4, t.deep);
}

void _apple(_D d, _Tone t) {
  d.circ(50, 54, 26, t.fill);
  d.line(50, 30, 58, 16, _leafDeep, 2.6);
  d.oval(54, 16, 16, 10, _leaf);
  d.gloss(36, 42, 12, 8);
}

void _jar(_D d, _Tone t) {
  d.rr(30, 18, 40, 12, 4, t.deep);
  d.rr(26, 30, 48, 46, 12, t.fill);
  d.rr(32, 46, 36, 16, 6, _leaf.withValues(alpha: 0.85), stroke: _leafDeep);
}

void _teapot(_D d, _Tone t) {
  d.oval(24, 36, 48, 40, t.fill);
  d.rr(36, 22, 24, 16, 6, t.deep);
  d.poly([(68, 48), (86, 40), (86, 56), (68, 58)], t.soft);
  d.oval(16, 46, 16, 16, t.deep);
}

void _pan(_D d, _Tone t) {
  d.oval(16, 36, 52, 32, t.fill);
  d.rr(62, 46, 26, 8, 4, t.deep);
  d.oval(24, 42, 36, 16, t.soft, lined: false);
}

void _bottle(_D d, _Tone t) {
  d.rr(40, 14, 20, 18, 6, t.deep);
  d.rr(30, 30, 40, 50, 14, t.fill);
  d.rr(36, 48, 28, 18, 6, const Color(0x668FB8D6), stroke: const Color(0x00000000), sw: 0);
  d.gloss(36, 36, 10, 16);
}

void _soap(_D d, _Tone t) {
  d.rr(20, 34, 60, 36, 14, t.fill);
  d.oval(36, 44, 28, 14, t.soft, lined: false);
  d.gloss(30, 40, 16, 8);
}

void _towel(_D d, _Tone t) {
  d.rr(24, 18, 52, 66, 8, t.fill);
  d.rr(24, 18, 52, 14, 8, t.deep);
  d.line(36, 40, 36, 74, t.deep, 2);
  d.line(64, 40, 64, 74, t.deep, 2);
}

void _brush(_D d, _Tone t) {
  d.rr(40, 36, 18, 42, 6, t.fill);
  for (var i = 0; i < 5; i++) {
    d.line(36 + i * 7, 18, 36 + i * 7, 38, t.deep, 2.4);
  }
}

void _candle(_D d, _Tone t) {
  d.rr(38, 36, 24, 42, 6, t.fill);
  d.line(50, 36, 50, 22, _ink, 2);
  d.oval(44, 12, 12, 14, t.deep, stroke: const Color(0x00FFFFFF), sw: 0);
}

void _mirror(_D d, _Tone t) {
  d.oval(22, 12, 56, 62, t.deep);
  d.oval(30, 20, 40, 46, t.fill);
  d.rr(44, 72, 12, 14, 3, t.deep);
  d.gloss(36, 28, 12, 16);
}

void _duck(_D d, _Tone t) {
  d.oval(18, 42, 52, 34, t.fill);
  d.circ(62, 36, 16, t.soft);
  d.poly([(74, 36), (90, 40), (74, 44)], const Color(0xFFE08A4D));
  d.circ(68, 32, 2.2, _ink, stroke: const Color(0x00FFFFFF), sw: 0);
}

void _pencil(_D d, _Tone t) {
  d.poly([(22, 70), (70, 18), (80, 28), (32, 80)], t.fill);
  d.poly([(22, 70), (32, 80), (24, 88), (14, 78)], t.deep);
  d.poly([(70, 18), (80, 28), (88, 20), (78, 10)], const Color(0xFFF7F1E6));
}

void _notebook(_D d, _Tone t) {
  d.rr(22, 16, 56, 68, 6, t.fill);
  d.rr(22, 16, 10, 68, 4, t.deep);
  d.line(42, 34, 68, 34);
  d.line(42, 48, 68, 48);
  d.line(42, 62, 64, 62);
}

void _globe(_D d, _Tone t) {
  d.circ(50, 46, 26, t.fill);
  d.oval(32, 24, 36, 44, t.deep, sw: 2);
  d.line(24, 46, 76, 46, t.deep, 2);
  d.rr(44, 72, 12, 10, 3, t.deep);
}

void _headphones(_D d, _Tone t) {
  d.line(28, 48, 28, 36, t.fill, 6);
  _headband(d);
  d.rr(16, 46, 18, 28, 8, t.fill);
  d.rr(66, 46, 18, 28, 8, t.deep);
}

void _headband(_D d) {
  final rect = Rect.fromLTWH(26 * d.u, 16 * d.u, 48 * d.u, 40 * d.u);
  d.canvas.drawArc(
    rect,
    math.pi,
    math.pi,
    false,
    Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4 * d.u
      ..strokeCap = StrokeCap.round,
  );
}

void _teddy(_D d, _Tone t) {
  d.circ(30, 30, 12, t.deep);
  d.circ(70, 30, 12, t.deep);
  d.circ(50, 48, 24, t.fill);
  d.oval(34, 62, 32, 26, t.soft);
  d.circ(42, 46, 3, _ink, stroke: const Color(0x00FFFFFF), sw: 0);
  d.circ(58, 46, 3, _ink, stroke: const Color(0x00FFFFFF), sw: 0);
  d.oval(46, 52, 8, 6, const Color(0xFFE08A6D), stroke: const Color(0x00FFFFFF), sw: 0);
}

void _block(_D d, _Tone t) {
  d.poly([(28, 36), (58, 22), (80, 36), (50, 50)], t.soft);
  d.poly([(28, 36), (50, 50), (50, 78), (28, 62)], t.fill);
  d.poly([(50, 50), (80, 36), (80, 62), (50, 78)], t.deep);
}

void _crayon(_D d, _Tone t) {
  d.poly([(24, 28), (62, 28), (78, 50), (62, 72), (24, 72)], t.fill);
  d.rr(18, 34, 14, 32, 3, t.deep);
  d.gloss(32, 36, 12, 8);
}

void _ball(_D d, _Tone t) {
  d.circ(50, 50, 28, t.fill);
  d.line(30, 34, 70, 66, t.deep, 2.4);
  d.line(34, 70, 68, 32, t.soft, 2.4);
  d.gloss(34, 32, 14, 10);
}

void _cushion(_D d, _Tone t) {
  d.rr(16, 28, 68, 46, 20, t.fill);
  d.line(50, 32, 50, 70, t.deep, 2);
  d.gloss(26, 36, 18, 10);
}

void _remote(_D d, _Tone t) {
  d.rr(34, 12, 32, 76, 12, t.fill);
  d.circ(50, 30, 6, const Color(0xFFE46B5A));
  d.circ(44, 48, 3.5, t.deep);
  d.circ(56, 48, 3.5, t.deep);
  d.circ(44, 60, 3.5, t.soft);
  d.circ(56, 60, 3.5, t.soft);
}

void _vase(_D d, _Tone t) {
  d.poly([(38, 28), (62, 28), (72, 78), (28, 78)], t.fill);
  d.rr(36, 18, 28, 12, 6, t.deep);
  d.oval(40, 8, 10, 16, _leaf);
  d.oval(52, 6, 12, 18, _leafDeep);
}

void _clock(_D d, _Tone t) {
  d.circ(50, 48, 28, t.fill);
  d.line(50, 48, 50, 30);
  d.line(50, 48, 64, 54);
  d.rr(42, 74, 16, 8, 3, t.deep);
}

void _glove(_D d, _Tone t) {
  d.rr(28, 40, 40, 40, 16, t.fill);
  d.rr(24, 22, 12, 28, 6, t.soft);
  d.rr(38, 16, 12, 30, 6, t.fill);
  d.rr(52, 20, 12, 28, 6, t.soft);
  d.rr(64, 30, 12, 24, 6, t.deep);
}

void _box(_D d, _Tone t) {
  d.rr(20, 36, 60, 42, 6, t.fill);
  d.rr(20, 28, 60, 16, 4, t.deep);
  d.line(50, 28, 50, 78, t.deep, 2);
  d.line(20, 44, 80, 44, _ink, 2);
}

void _paint(_D d, _Tone t) {
  d.rr(30, 16, 40, 52, 8, t.fill);
  d.rr(42, 64, 16, 18, 3, t.deep);
  d.oval(38, 28, 24, 16, const Color(0x66FFFFFF), lined: false);
}

void _boot(_D d, _Tone t) {
  d.rr(28, 18, 28, 40, 8, t.fill);
  d.rr(28, 48, 50, 26, 10, t.deep);
  d.line(34, 30, 50, 30, t.soft, 2);
}

void _basket(_D d, _Tone t) {
  d.poly([(24, 36), (76, 36), (68, 78), (32, 78)], t.fill);
  d.line(30, 50, 70, 50, t.deep, 2.2);
  d.line(32, 64, 68, 64, t.deep, 2.2);
  d.oval(36, 22, 28, 18, t.soft);
}

void _yarn(_D d, _Tone t) {
  d.circ(50, 52, 26, t.fill);
  d.oval(30, 36, 40, 32, t.deep, sw: 2);
  d.line(62, 30, 78, 16, t.soft, 2.4);
}

void _iron(_D d, _Tone t) {
  d.poly([(18, 62), (70, 62), (78, 48), (48, 36), (22, 48)], t.fill);
  d.line(40, 36, 40, 22);
  d.line(40, 22, 58, 22);
  d.gloss(28, 48, 18, 8);
}

void _hanger(_D d, _Tone t) {
  d.poly([(18, 58), (50, 28), (82, 58)], t.fill);
  d.circ(50, 22, 6, t.deep);
  d.line(50, 28, 50, 36);
}

void _flower(_D d, _Tone t) {
  d.circ(50, 46, 10, t.deep);
  for (var i = 0; i < 6; i++) {
    final a = i * math.pi / 3;
    d.oval(50 + math.cos(a) * 16 - 8, 46 + math.sin(a) * 16 - 8, 16, 16, t.fill);
  }
  d.line(50, 58, 50, 82, _leafDeep, 3);
  d.oval(54, 64, 14, 10, _leaf);
}

void _watering(_D d, _Tone t) {
  d.rr(22, 36, 40, 36, 10, t.fill);
  d.poly([(58, 42), (84, 28), (86, 38), (62, 52)], t.deep);
  d.oval(30, 24, 22, 16, t.soft);
  d.line(36, 24, 28, 14);
}

void _seed(_D d, _Tone t) {
  d.oval(18, 40, 22, 30, t.fill);
  d.oval(40, 28, 20, 34, t.deep);
  d.oval(60, 42, 22, 28, t.soft);
}

void _trowel(_D d, _Tone t) {
  d.poly([(18, 62), (48, 28), (64, 40), (34, 74)], t.fill);
  d.rr(52, 20, 10, 36, 4, t.deep);
}

void _key(_D d, _Tone t) {
  d.circ(34, 40, 16, t.fill);
  d.circ(34, 40, 6, const Color(0xFFFBF3EA));
  d.rr(46, 36, 36, 8, 3, t.deep);
  d.rr(70, 44, 8, 12, 2, t.fill);
}

void _umbrella(_D d, _Tone t) {
  d.poly([(14, 48), (50, 22), (86, 48)], t.fill);
  d.line(32, 48, 32, 58, t.deep, 2);
  d.line(50, 48, 50, 60, t.deep, 2);
  d.line(68, 48, 68, 58, t.deep, 2);
  d.line(50, 48, 50, 80);
  d.line(50, 80, 62, 74, t.deep, 2.6);
}

void _shoe(_D d, _Tone t) {
  d.rr(22, 28, 36, 28, 12, t.fill);
  d.rr(22, 48, 60, 24, 12, t.deep);
  d.line(30, 40, 50, 40, t.soft, 2);
}

void _mail(_D d, _Tone t) {
  d.rr(16, 30, 68, 44, 6, t.fill);
  d.poly([(16, 30), (50, 54), (84, 30)], t.deep);
  d.line(16, 74, 40, 52, _ink, 2);
  d.line(84, 74, 60, 52, _ink, 2);
}

void _can(_D d, _Tone t) {
  d.oval(28, 16, 44, 16, t.deep);
  d.rr(28, 24, 44, 52, 8, t.fill);
  d.rr(28, 40, 44, 14, 2, t.soft, stroke: const Color(0x00FFFFFF), sw: 0);
}

void _spice(_D d, _Tone t) {
  d.rr(36, 14, 28, 12, 4, t.deep);
  d.rr(32, 26, 36, 52, 10, t.fill);
  d.circ(50, 48, 6, t.soft);
}

void _bag(_D d, _Tone t) {
  d.poly([(28, 36), (72, 36), (80, 80), (20, 80)], t.fill);
  d.line(36, 36, 40, 20);
  d.line(64, 36, 60, 20);
  d.line(40, 20, 60, 20);
  d.gloss(36, 48, 16, 10);
}

final _drawers = <String, void Function(_D, _Tone)>{
  'book': _book,
  'pillow': _pillow,
  'blanket': _blanket,
  'lamp': _lamp,
  'slipper': _slipper,
  'alarm': _alarm,
  'frame': _frame,
  'plant': _plant,
  'mug': _mug,
  'plate': _plate,
  'spoon': _spoon,
  'apple': _apple,
  'jar': _jar,
  'teapot': _teapot,
  'pan': _pan,
  'bottle': _bottle,
  'soap': _soap,
  'towel': _towel,
  'brush': _brush,
  'candle': _candle,
  'mirror': _mirror,
  'duck': _duck,
  'pencil': _pencil,
  'notebook': _notebook,
  'globe': _globe,
  'headphones': _headphones,
  'teddy': _teddy,
  'block': _block,
  'crayon': _crayon,
  'ball': _ball,
  'cushion': _cushion,
  'remote': _remote,
  'vase': _vase,
  'clock': _clock,
  'glove': _glove,
  'box': _box,
  'paint': _paint,
  'boot': _boot,
  'basket': _basket,
  'yarn': _yarn,
  'iron': _iron,
  'hanger': _hanger,
  'flower': _flower,
  'watering': _watering,
  'seed': _seed,
  'trowel': _trowel,
  'key': _key,
  'umbrella': _umbrella,
  'shoe': _shoe,
  'mail': _mail,
  'can': _can,
  'spice': _spice,
  'bag': _bag,
};
