import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../look.dart';
import '../store.dart';
import '../t.dart';
import '../widgets/scene.dart';
import '../widgets/ui.dart';
import 'cart.dart';
import 'catch.dart';
import 'home.dart';
import 'login.dart';
import 'shell.dart';

/// Сервердегі ойын әрекеті. Ұпайды тек сервер есептейді
Future<Map?> play(BuildContext context, Map post) async {
  try {
    final j = await App.i.call('game', post: post);
    if (post['do'] != 'spin') App.i.setGame(j['game']); // дөңгелек тоқтаған соң ғана ұпай өседі
    return j;
  } catch (e) {
    if (context.mounted) toast(context, errText(e));
    return null;
  }
}

void _won(BuildContext c, Map? j) {
  if (j == null || (j['won'] ?? 0) == 0 || !c.mounted) return;
  HapticFeedback.heavyImpact();
  toast(c, '+${pts(j['won'])}', icon: Ic.award);
}

class GamePage extends StatelessWidget {
  const GamePage({super.key});

  @override
  Widget build(BuildContext context) {
    final a = App.i, g = a.game, conf = a.data!['game'] as Map?, top = MediaQuery.viewPaddingOf(context).top;
    if (conf == null) return const SizedBox.shrink();
    const gap = SizedBox(height: 12);
    return ListView(padding: EdgeInsets.only(bottom: bottomGap(context)), children: [
      SizedBox(
        height: top + 218,
        child: Stack(children: [
          Positioned.fill(bottom: 60, child: ClipRSuperellipse(borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)), child: const Scene(sun: .7))),
          Positioned(left: 20, right: 20, top: top + 18, child: Text(t('game'), style: tx(30, w: FontWeight.w800, c: Colors.white, h: 1.1))),
          Positioned(left: 20, right: 90, top: top + 60, child: Text(t('how', {'s': money(conf['per'])}), style: tx(14.5, c: const Color(0xFFFFE3DD)))),
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,
            child: g != null
                ? Tap(onTap: () => _levels(context), child: Box(child: LevelRow(g)))
                : Tap(onTap: () => openLogin(context), child: Box(child: Row(children: [const Coin(50), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t('join'), style: tx(16.5, w: FontWeight.w700)), Text(t('join2'), style: tx(13.5, c: cText2))])), Icon(Ic.right, size: 17, color: cRedT)]))),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          gap,
          Daily(g?['daily'], (conf['daily'] as List).cast<int>()),
          gap,
          WheelCard((conf['wheel'] as List).cast<int>(), g?['spins'] ?? 0),
          gap,
          Tap(
            onTap: () => g == null ? openLogin(context) : Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CatchPage())),
            child: Container(
              height: 148,
              clipBehavior: Clip.antiAlias,
              decoration: const ShapeDecoration(gradient: kNight, shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.all(Radius.circular(24)))),
              child: Stack(children: [
                Positioned(right: 14, top: 12, child: Transform.rotate(angle: .3, child: Image.asset('assets/food/one0.webp', width: 74))),
                Positioned(right: 88, top: 62, child: Transform.rotate(angle: -.4, child: Image.asset('assets/food/one2.webp', width: 54))),
                Positioned(right: 22, bottom: -8, child: Transform.rotate(angle: .1, child: Image.asset('assets/food/one4.webp', width: 66))),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 17, 146, 14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t('catch'), style: tx(20, w: FontWeight.w800, c: Colors.white, h: 1.15)),
                    const SizedBox(height: 5),
                    Expanded(child: Text(g?['played'] == true ? t('catch_done') : t('catch3', {'n': g?['play_max'] ?? 20}), maxLines: 4, overflow: TextOverflow.ellipsis, style: tx(13.5, c: const Color(0xFFFFD9D2)))),
                  ]),
                ),
              ]),
            ),
          ),
          if (g != null) ...[
            _h(t('quests')),
            for (final q in g['quests']) Padding(padding: const EdgeInsets.only(bottom: 9), child: _Quest(q)),
          ],
          if (a.myGifts.isNotEmpty) ...[
            _h(t('my_gifts')),
            for (final m in a.myGifts)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Tap(
                  onTap: () {
                    a.setReward(m['id']);
                    a.cart.isEmpty ? Shell.go(1) : Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartPage()));
                  },
                  child: Box(color: cRoeBg, pad: const EdgeInsets.fromLTRB(10, 10, 16, 10), child: Row(children: [giftPic(m, 54), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(giftName(m), style: tx(16, w: FontWeight.w600)), Text('${t('gift_put')} · ${t('gift_till', {'d': dmy(m['exp'])})}', style: tx(13, c: cText2))])), Icon(Ic.right, size: 14, color: cRoeT)])),
                ),
              ),
          ],
          if ((conf['rewards'] as List).isNotEmpty) ...[
            _h(t('shop')),
            LayoutBuilder(
              builder: (_, b) => Wrap(spacing: 11, runSpacing: 11, children: [
                for (final r in conf['rewards']) SizedBox(width: (b.maxWidth - 11) / 2, child: _Gift(r)),
              ]),
            ),
          ],
        ]),
      ),
    ]);
  }

  Widget _h(String s) => Padding(padding: const EdgeInsets.fromLTRB(4, 26, 4, 12), child: Text(s, style: tx(20, w: FontWeight.w700)));

  void _levels(BuildContext context) => sheet(context, (c) {
        final g = App.i.game;
        return ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 10, 20, 14), children: [
          Text(t('levels'), style: tx(22, w: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(t('levels2'), style: tx(15, c: cText2)),
          const SizedBox(height: 14),
          for (final (i, l) in (App.i.data!['levels'] as List).indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Box(
                r: 21,
                color: g?['level']['i'] == i ? cRoeBg : null,
                pad: const EdgeInsets.fromLTRB(11, 10, 16, 10),
                child: Row(children: [
                  Opacity(opacity: (g?['level']['i'] ?? 0) >= i ? 1 : .35, child: Image.asset('assets/food/one${const [3, 1, 2, 4, 0][i]}.webp', width: 46)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t('lv_${l['key']}'), style: tx(16.5, w: FontWeight.w700)), if (l['n'] > 0) Text(t('from_n', {'n': l['n']}), style: tx(13.5, c: cText2))])),
                  Text('×${'${l['x']}'.replaceAll('.', App.i.lang == 'en' ? '.' : ',')}', style: tx(17, w: FontWeight.w700, c: cRoeT)),
                ]),
              ),
            ),
        ]);
      });
}

class Daily extends StatefulWidget {
  final Map? d;
  final List<int> plan;
  const Daily(this.d, this.plan, {super.key});
  @override
  State<Daily> createState() => _DailyState();
}

class _DailyState extends State<Daily> {
  bool _busy = false;
  @override
  Widget build(BuildContext context) {
    final d = widget.d, done = d?['done'] == true, pos = (d?['pos'] ?? 0) as int, streak = (d?['streak'] ?? 0) as int;
    return Box(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t('daily'), style: tx(17.5, w: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(streak > 0 ? t('daily2', {'n': streak}) : t('daily0'), style: tx(14, c: cText2)),
        const SizedBox(height: 14),
        Row(children: [
          for (final (i, n) in widget.plan.indexed)
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                height: 62,
                margin: EdgeInsets.only(right: i < widget.plan.length - 1 ? 5 : 0),
                decoration: ShapeDecoration(color: i < pos || (i == pos && done) ? cRoeBg : cSoft, shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: i == pos && !done ? cRoe : Colors.transparent, width: 2))),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  SizedBox(height: 24, child: i < pos || (i == pos && done) ? const Coin(24) : Center(child: Text('${i + 1}', style: tx(14.5, w: FontWeight.w600, c: cText2, h: 1)))),
                  const SizedBox(height: 5),
                  Text('+$n', style: tx(13, w: FontWeight.w700, c: i <= pos ? cRoeT : cText2, h: 1)),
                ]),
              ),
            ),
        ]),
        const SizedBox(height: 14),
        Btn(done ? t('taken') : '${t('take')} +${widget.plan[pos]}', h: 48, busy: _busy, onTap: done ? null : () async {
          if (d == null) return openLogin(context);
          setState(() => _busy = true);
          final j = await play(context, {'do': 'daily'});
          if (context.mounted) _won(context, j);
          if (mounted) setState(() => _busy = false);
        }),
      ]),
    );
  }
}

class WheelCard extends StatefulWidget {
  final List<int> w;
  final int spins;
  const WheelCard(this.w, this.spins, {super.key});
  @override
  State<WheelCard> createState() => _WheelCardState();
}

class _WheelCardState extends State<WheelCard> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 4600));
  double _from = 0, _to = 0;
  bool _busy = false;
  int _last = 0;

  double get _ang => _from + (_to - _from) * Curves.easeOutQuart.transform(_a.value);

  @override
  void initState() {
    super.initState();
    _a.addListener(() {
      final s = (_ang / (2 * math.pi / widget.w.length)).floor();
      if (s != _last) HapticFeedback.selectionClick();
      _last = s;
    });
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  Future<void> _spin() async {
    if (App.i.game == null) return openLogin(context);
    setState(() => _busy = true);
    final j = await play(context, {'do': 'spin'});
    if (j != null && mounted) {
      final n = widget.w.length, step = 2 * math.pi / n;
      _from = _to % (2 * math.pi);
      // сектордың ортасы жоғарғы көрсеткішке келеді
      _to = 2 * math.pi * 6 - (j['sector'] + .5) * step + (math.Random().nextDouble() - .5) * step * .6;
      if (MediaQuery.disableAnimationsOf(context)) {
        _a.value = 1;
      } else {
        await _a.forward(from: 0);
      }
      App.i.setGame(j['game']);
      if (mounted) _won(context, j);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Box(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [Expanded(child: Text(t('wheel'), style: tx(17.5, w: FontWeight.w700))), if (App.i.game != null) Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5), decoration: ShapeDecoration(color: widget.spins > 0 ? cRoeBg : cSoft, shape: const StadiumBorder()), child: Text(t('spins', {'n': widget.spins}), style: tx(13, w: FontWeight.w600, c: widget.spins > 0 ? cRoeT : cText2, h: 1.2)))]),
          const SizedBox(height: 2),
          Text(t('wheel2'), style: tx(14, c: cText2)),
          const SizedBox(height: 14),
          Center(
            child: SizedBox(
              width: 252,
              height: 262,
              child: Stack(alignment: Alignment.bottomCenter, children: [
                RepaintBoundary(child: AnimatedBuilder(animation: _a, builder: (_, c) => Transform.rotate(angle: _ang, child: c), child: CustomPaint(size: const Size(252, 252), painter: _Wheel(widget.w)))),
                const Positioned(bottom: 95, child: Coin(62)),
                Positioned(top: 0, child: CustomPaint(size: const Size(28, 30), painter: _Pin(cInk, cCard))),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          Btn(widget.spins > 0 || App.i.game == null ? t('spin') : t('spin_no'), h: 48, busy: _busy, onTap: widget.spins > 0 || App.i.game == null ? _spin : null),
        ]),
      );
}

class _Pin extends CustomPainter {
  final Color c, line;
  _Pin(this.c, this.line);
  @override
  void paint(Canvas v, Size s) {
    final p = Path()
      ..moveTo(s.width / 2, s.height)
      ..quadraticBezierTo(0, s.height * .55, 0, s.height * .36)
      ..arcToPoint(Offset(s.width, s.height * .36), radius: Radius.circular(s.width / 2))
      ..quadraticBezierTo(s.width, s.height * .55, s.width / 2, s.height);
    v.drawPath(p, Paint()..color = line..style = PaintingStyle.stroke..strokeWidth = 5);
    v.drawPath(p, Paint()..color = c);
  }

  @override
  bool shouldRepaint(_Pin o) => o.c != c || o.line != line;
}

class _Wheel extends CustomPainter {
  final List<int> w;
  _Wheel(this.w);
  static const _cl = [Color(0xFF9B0A1B), Color(0xFFFFE9DC), Color(0xFFF26A21), Color(0xFFFFF6F0)];
  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero), r = s.width / 2, n = w.length, step = 2 * math.pi / n;
    c.drawCircle(o, r, Paint()..color = const Color(0xFF3A0610));
    final box = Rect.fromCircle(center: o, radius: r - 9);
    for (var i = 0; i < n; i++) {
      c.drawArc(box, -math.pi / 2 + i * step, step, true, Paint()..color = w[i] == w.reduce(math.max) ? const Color(0xFF24121A) : _cl[i % 4]);
    }
    for (var i = 0; i < n; i++) {
      final dark = w[i] == w.reduce(math.max) || i % 4 == 0;
      final p = TextPainter(text: TextSpan(text: '${w[i]}', style: tx(w[i] == w.reduce(math.max) ? 25 : 22, w: FontWeight.w800, c: dark ? Colors.white : const Color(0xFF3A0610), h: 1)), textDirection: TextDirection.ltr)..layout();
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate((i + .5) * step);
      p.paint(c, Offset(-p.width / 2, -r + 26));
      c.restore();
      final a = -math.pi / 2 + i * step;
      c.drawCircle(o + Offset(math.cos(a), math.sin(a)) * (r - 4.5), 2.3, Paint()..color = const Color(0xFFFFC79E));
    }
    c.drawCircle(o, 40, Paint()..color = const Color(0xFF3A0610));
    c.drawCircle(o, 36, Paint()..color = const Color(0xFFFFF6F0));
  }

  @override
  bool shouldRepaint(_Wheel o) => o.w != w;
}

class _Quest extends StatefulWidget {
  final Map q;
  const _Quest(this.q);
  @override
  State<_Quest> createState() => _QuestState();
}

class _QuestState extends State<_Quest> {
  bool _busy = false;
  @override
  Widget build(BuildContext context) {
    final q = widget.q, have = q['have'] as int, need = q['need'] as int, ok = have >= need, taken = q['taken'] == true;
    return Box(
      r: 21,
      pad: const EdgeInsets.fromLTRB(16, 13, 13, 13),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t('q_${q['key']}'), style: tx(15.5, w: FontWeight.w600, c: taken ? cText2 : cInk)),
            const SizedBox(height: 9),
            Row(children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: TweenAnimationBuilder(tween: Tween(begin: 0.0, end: (have / need).clamp(0.0, 1.0)), duration: const Duration(milliseconds: 700), curve: Curves.easeOutCubic, builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 6, backgroundColor: cSoft, color: cRoe)),
                ),
              ),
              const SizedBox(width: 10),
              Text(need > 100 ? '' : '${math.min(have, need)}/$need', style: tx(13, w: FontWeight.w600, c: cText2, h: 1)),
            ]),
          ]),
        ),
        const SizedBox(width: 12),
        taken
            ? SizedBox(width: 62, child: Icon(Ic.check, size: 18, color: cGreen))
            : ok
                ? Btn('+${q['points']}', h: 40, busy: _busy, onTap: () async {
                    setState(() => _busy = true);
                    final j = await play(context, {'do': 'quest', 'key': q['key']});
                    if (context.mounted) _won(context, j);
                    if (mounted) setState(() => _busy = false);
                  })
                : Row(children: [Text('+${q['points']}', style: tx(16, w: FontWeight.w700, c: cRoeT)), const SizedBox(width: 6), const Coin(22)]),
      ]),
    );
  }
}

class _Gift extends StatelessWidget {
  final Map r;
  const _Gift(this.r);
  @override
  Widget build(BuildContext context) {
    final bal = (App.i.game?['points'] ?? 0) as int, p = r['points'] as int, ok = bal >= p, name = giftName(r);
    return Tap(
      onTap: () async {
        if (App.i.game == null) return openLogin(context);
        if (!ok) return toast(context, t('need_more', {'p': pts(p - bal)}), icon: Ic.lock);
        if (!await ask(context, t('shop_ask', {'p': pts(p), 'n': name}), t('exchange')) || !context.mounted) return;
        final j = await play(context, {'do': 'buy', 'id': r['id']});
        if (j != null && context.mounted) toast(context, t('shop_ok'), icon: Ic.gift);
      },
      child: Box(
        pad: const EdgeInsets.fromLTRB(13, 10, 13, 13),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: giftPic(r, 104)),
          const SizedBox(height: 8),
          SizedBox(height: 39, child: Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: tx(15, w: FontWeight.w600))),
          const SizedBox(height: 7),
          Row(children: [const Coin(21), const SizedBox(width: 6), Expanded(child: Text('$p', style: tx(16.5, w: FontWeight.w700, c: ok ? cRoeT : cInk, h: 1.1))), Icon(ok ? Ic.gift : Ic.lock, size: 15, color: ok ? cRoeT : cText2)]),
          const SizedBox(height: 9),
          ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: (bal / p).clamp(0.0, 1.0), minHeight: 5, backgroundColor: cSoft, color: cRoe)),
        ]),
      ),
    );
  }
}
