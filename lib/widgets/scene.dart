import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Невада көрінісі: күрең аспан, күн, таулар және баяу түсетін жапырақтар
class Scene extends StatefulWidget {
  final double sun; // күннің орны, 0..1 (ені бойынша)
  const Scene({super.key, this.sun = .78});
  @override
  State<Scene> createState() => _SceneState();
}

class _SceneState extends State<Scene> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: const Duration(seconds: 40));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _a.stop() : _a.repeat();
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: Stack(fit: StackFit.expand, children: [CustomPaint(painter: _Land(widget.sun)), CustomPaint(painter: _Petals(_a))]),
      );
}

class _Land extends CustomPainter {
  final double sun;
  _Land(this.sun);
  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    c.drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF6A0716), Color(0xFFA51126), Color(0xFFD23A33)], stops: [0, .55, 1]).createShader(r));
    final o = Offset(s.width * sun, s.height * .46), q = math.min(s.width * .24, s.height * .3);
    c.drawCircle(o, q * 1.9, Paint()..shader = RadialGradient(colors: [const Color(0xFFFF8A4D).withValues(alpha: .5), const Color(0x00FF8A4D)]).createShader(Rect.fromCircle(center: o, radius: q * 1.9)));
    c.drawCircle(o, q, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFF7A3C), Color(0xFFF2452F)]).createShader(Rect.fromCircle(center: o, radius: q)));
    void hill(double y, double a, double f, double ph, Color k) {
      final p = Path()..moveTo(0, s.height);
      for (var x = 0.0; x <= s.width + 6; x += 6) {
        final u = x / s.width;
        p.lineTo(x, s.height * (y + a * math.sin(u * f + ph) + a * .45 * math.sin(u * f * 2.3 + ph * 1.7)));
      }
      c.drawPath(p..lineTo(s.width + 6, s.height)..close(), Paint()..color = k);
    }

    hill(.66, .07, 5.2, .6, const Color(0xFF8E1024));
    hill(.76, .06, 4.1, 2.4, const Color(0xFF670A1A));
    hill(.88, .05, 3.2, 4.4, const Color(0xFF43050F));
  }

  @override
  bool shouldRepaint(_Land o) => o.sun != sun;
}

class _Petals extends CustomPainter {
  final Animation<double> a;
  _Petals(this.a) : super(repaint: a);
  @override
  void paint(Canvas c, Size s) {
    final r = math.Random(4);
    for (var i = 0; i < 13; i++) {
      final sp = 1 + r.nextInt(3), x0 = r.nextDouble(), y0 = r.nextDouble(), z = 4 + r.nextDouble() * 5, ph = r.nextDouble() * 6.28;
      final u = (y0 + a.value * sp) % 1, w = a.value * 6.2832 * (4 + sp) + ph;
      c.save();
      c.translate((x0 * 1.2 - .1 - u * .16) * s.width + math.sin(w) * 14, u * (s.height + 40) - 20);
      c.rotate(w * .7);
      c.scale(1, .45 + .4 * math.sin(w).abs());
      final p = Path()..moveTo(0, -z)..quadraticBezierTo(z, -z * .3, 0, z)..quadraticBezierTo(-z, -z * .3, 0, -z);
      c.drawPath(p, Paint()..color = const Color(0xFFFFC2B8).withValues(alpha: .62 * math.sin(u * math.pi)));
      c.restore();
    }
  }

  @override
  bool shouldRepaint(_Petals o) => false;
}
