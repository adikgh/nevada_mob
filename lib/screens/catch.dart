import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../look.dart';
import '../store.dart';
import '../t.dart';
import '../widgets/scene.dart';
import '../widgets/ui.dart';
import 'game.dart';

/// «Ролл аулау»: 30 секунд, ролл +1, алтын (уылдырықты) ролл +3, васаби −3
class CatchPage extends StatefulWidget {
  const CatchPage({super.key});
  @override
  State<CatchPage> createState() => _CatchPageState();
}

class _It {
  double x, y = -.08, v, a, va;
  final int k; // 0..6 ролл суреті, 7 васаби
  _It(this.k, this.x, this.v, this.a, this.va);
}

class _Pop {
  final double x, y;
  final int n;
  double t = 0;
  _Pop(this.x, this.y, this.n);
}

class _CatchPageState extends State<CatchPage> with SingleTickerProviderStateMixin {
  static const _len = 30.0;
  late final Ticker _tick = createTicker(_step);
  final _frame = ValueNotifier(0), _r = math.Random();
  final _its = <_It>[], _pops = <_Pop>[];
  final _img = <ui.Image>[];
  double _x = .5, _tx = .5, _time = 0, _next = 0, _bump = 0;
  Duration _was = Duration.zero;
  int _score = 0, _state = 0; // 0 бастау, 1 ойын, 2 соңы
  int? _won;

  @override
  void initState() {
    super.initState();
    () async {
      for (var i = 0; i < 7; i++) {
        final b = await rootBundle.load('assets/food/one$i.webp');
        final c = await ui.instantiateImageCodec(b.buffer.asUint8List(), targetWidth: 180);
        _img.add((await c.getNextFrame()).image);
      }
      if (mounted) setState(() {});
    }();
  }

  @override
  void dispose() {
    _tick.dispose();
    _frame.dispose();
    for (final i in _img) {
      i.dispose();
    }
    super.dispose();
  }

  void _start() {
    _its.clear();
    _pops.clear();
    setState(() { _score = 0; _time = 0; _next = 0; _state = 1; _won = null; _was = Duration.zero; });
    _tick.start();
  }

  void _step(Duration d) {
    final dt = math.min((d - _was).inMicroseconds / 1e6, .05);
    _was = d;
    _time += dt;
    _x += (_tx - _x) * math.min(1, dt * 18);
    _bump = math.max(0, _bump - dt * 5);
    final hard = _time / _len;
    if ((_next -= dt) <= 0 && _time < _len - 1.2) {
      _next = .62 - .3 * hard;
      _its.add(_It(_r.nextDouble() < .2 + .1 * hard ? 7 : _r.nextInt(7), .1 + _r.nextDouble() * .8, .42 + .4 * hard + _r.nextDouble() * .12, _r.nextDouble() * 6, (_r.nextDouble() - .5) * 4));
    }
    for (final i in _its) {
      i.y += i.v * dt;
      i.a += i.va * dt;
    }
    _its.removeWhere((i) {
      if (i.y > .8 && i.y < .87 && (i.x - _x).abs() < .15) {
        final n = i.k == 7 ? -3 : i.k == 0 ? 3 : 1;
        _score = math.max(0, _score + n);
        _pops.add(_Pop(i.x, .77, n));
        _bump = 1;
        n < 0 ? HapticFeedback.heavyImpact() : HapticFeedback.lightImpact();
        return true;
      }
      return i.y > 1.1;
    });
    for (final p in _pops) {
      p.t += dt;
    }
    _pops.removeWhere((p) => p.t > .8);
    _frame.value++;
    if (_time >= _len) _end();
  }

  Future<void> _end() async {
    _tick.stop();
    setState(() => _state = 2);
    if (App.i.game?['played'] != true && _score >= 5) {
      final j = await play(context, {'do': 'play', 'score': _score});
      if (mounted && j != null) setState(() => _won = j['won']);
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.viewPaddingOf(context).top, g = App.i.game;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: PopScope(
        canPop: _state != 1,
        child: Scaffold(
          backgroundColor: const Color(0xFF6A0716),
          body: LayoutBuilder(
            builder: (context, b) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanDown: (d) => _tx = (d.localPosition.dx / b.maxWidth).clamp(.12, .88),
              onPanUpdate: (d) => _tx = (d.localPosition.dx / b.maxWidth).clamp(.12, .88),
              child: Stack(fit: StackFit.expand, children: [
                const Scene(sun: .5),
                if (_img.length == 7) CustomPaint(painter: _Field(this, _frame)),
                Positioned(
                  top: top + 8,
                  left: 10,
                  right: 20,
                  child: Row(children: [
                    Tap(label: t('close'), onTap: () => Navigator.pop(context), child: const SizedBox(width: 46, height: 46, child: Icon(Ic.x, size: 20, color: Colors.white))),
                    const SizedBox(width: 6),
                    Expanded(
                      child: ValueListenableBuilder(
                        valueListenable: _frame,
                        builder: (_, __, ___) => ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: 1 - (_time / _len).clamp(0.0, 1.0), minHeight: 9, backgroundColor: const Color(0x33FFFFFF), color: cRoe)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ValueListenableBuilder(valueListenable: _frame, builder: (_, __, ___) => SizedBox(width: 46, child: Text('$_score', textAlign: TextAlign.right, style: tx(29, w: FontWeight.w800, c: Colors.white, h: 1)))),
                  ]),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _state == 1
                      ? const SizedBox.shrink()
                      : Center(
                          key: ValueKey(_state),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(26, 0, 26, 90),
                            child: Box(
                              r: 32,
                              pad: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                if (_state == 0) ...[
                                  Text(t('catch'), style: tx(25, w: FontWeight.w800)),
                                  const SizedBox(height: 8),
                                  Text(t('catch2'), textAlign: TextAlign.center, style: tx(15.5, c: cText2)),
                                  const SizedBox(height: 16),
                                  Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [_leg('+1', Image.asset('assets/food/one2.webp', width: 48)), _leg('+3', const Coin(48)), _leg('−3', const SizedBox(width: 48, height: 48, child: CustomPaint(painter: _Wasabi())))]),
                                ] else ...[
                                  Text(t('score'), style: tx(16, c: cText2)),
                                  Text('$_score', style: tx(62, w: FontWeight.w800, h: 1.1)),
                                  if (_won != null && _won! > 0) Row(mainAxisSize: MainAxisSize.min, children: [const Coin(28), const SizedBox(width: 9), Text('+${pts(_won!)}', style: tx(20, w: FontWeight.w700, c: cRoeT))]),
                                ],
                                const SizedBox(height: 14),
                                Text(g?['played'] == true && _won == null ? t('catch_done') : _won == null ? t('catch3', {'n': g?['play_max'] ?? 20}) : '', textAlign: TextAlign.center, style: tx(14, c: cText2)),
                                const SizedBox(height: 14),
                                Btn(t(_state == 0 ? 'start' : 'play_again'), onTap: _img.length == 7 ? _start : null),
                              ]),
                            ),
                          ),
                        ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _leg(String s, Widget w) => Column(children: [w, const SizedBox(height: 6), Text(s, style: tx(16, w: FontWeight.w700))]);
}

class _Wasabi extends CustomPainter {
  const _Wasabi();
  static void draw(Canvas c, double s) {
    final p = Path()
      ..moveTo(-.42 * s, .3 * s)
      ..cubicTo(-.52 * s, .02 * s, -.3 * s, -.02 * s, -.27 * s, -.12 * s)
      ..cubicTo(-.23 * s, -.32 * s, -.04 * s, -.26 * s, .03 * s, -.44 * s)
      ..cubicTo(.1 * s, -.22 * s, .3 * s, -.26 * s, .28 * s, -.05 * s)
      ..cubicTo(.52 * s, .02 * s, .5 * s, .2 * s, .42 * s, .3 * s)
      ..cubicTo(.22 * s, .4 * s, -.22 * s, .4 * s, -.42 * s, .3 * s);
    c.drawPath(p, Paint()..shader = ui.Gradient.linear(Offset(-.2 * s, -.4 * s), Offset(.2 * s, .4 * s), const [Color(0xFFB9D96B), Color(0xFF5E8C2A)]));
    final l = Paint()..color = const Color(0x66F0FFD0)..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = s * .05;
    c.drawArc(Rect.fromCenter(center: Offset(-.06 * s, .0), width: .4 * s, height: .2 * s), 3.5, 1.7, false, l);
    c.drawArc(Rect.fromCenter(center: Offset(-.08 * s, .2 * s), width: .64 * s, height: .24 * s), 3.4, 1.7, false, l);
  }

  @override
  void paint(Canvas c, Size s) {
    c.translate(s.width / 2, s.height / 2);
    draw(c, s.width);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _Field extends CustomPainter {
  final _CatchPageState g;
  _Field(this.g, Listenable f) : super(repaint: f);
  @override
  void paint(Canvas c, Size s) {
    final w = s.width * .17;
    for (final i in g._its) {
      c.save();
      c.translate(i.x * s.width, i.y * s.height);
      if (i.k == 7) {
        c.rotate(math.sin(i.a) * .25);
        _Wasabi.draw(c, w * .95);
      } else {
        c.rotate(math.sin(i.a) * .5);
        final m = g._img[i.k], h = w * m.height / m.width;
        c.drawImageRect(m, Rect.fromLTWH(0, 0, m.width + .0, m.height + .0), Rect.fromCenter(center: Offset.zero, width: w, height: h), Paint()..filterQuality = FilterQuality.medium);
      }
      c.restore();
    }
    // табақ
    final o = Offset(g._x * s.width, s.height * .85 + g._bump * 6), pw = s.width * .31, ph = pw * .2;
    c.drawOval(Rect.fromCenter(center: o + Offset(0, ph * .9), width: pw * .8, height: ph * .7), Paint()..color = const Color(0x55200208)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    c.drawPath(Path()..moveTo(o.dx - pw / 2, o.dy)..quadraticBezierTo(o.dx - pw * .3, o.dy + ph * 1.25, o.dx, o.dy + ph * 1.25)..quadraticBezierTo(o.dx + pw * .3, o.dy + ph * 1.25, o.dx + pw / 2, o.dy)..close(), Paint()..color = const Color(0xFFD9BFB2));
    c.drawOval(Rect.fromCenter(center: o, width: pw, height: ph), Paint()..color = const Color(0xFFFFF3EA));
    c.drawOval(Rect.fromCenter(center: o, width: pw * .84, height: ph * .72), Paint()..color = const Color(0xFFEBD6CA));
    for (final p in g._pops) {
      final k = p.t / .8;
      final x = TextPainter(text: TextSpan(text: p.n > 0 ? '+${p.n}' : '−${-p.n}', style: tx(27, w: FontWeight.w800, c: (p.n > 0 ? Colors.white : const Color(0xFFC9EE74)).withValues(alpha: 1 - k), h: 1)), textDirection: TextDirection.ltr)..layout();
      x.paint(c, Offset(p.x * s.width - x.width / 2, p.y * s.height - 50 * Curves.easeOut.transform(k)));
    }
  }

  @override
  bool shouldRepaint(_Field o) => true;
}
