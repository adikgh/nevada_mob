import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../look.dart';
import '../store.dart';
import '../t.dart';
import '../widgets/scene.dart';
import '../widgets/ui.dart';
import 'cart.dart';
import 'dish.dart';
import 'login.dart';
import 'order.dart';
import 'shell.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    final a = App.i, top = MediaQuery.viewPaddingOf(context).top, act = a.active;
    List<Dish> list(String k) => [for (final id in a.data![k]) a.dishes[id]].whereType<Dish>().where((d) => !d.stop).toList();
    final top30 = list('top'), few = top30.length < 3, pop = few ? list('recommend') : top30;
    final last = a.allOrders.cast<Map?>().firstWhere((o) => !App.open(o!) && !App.refused(o), orElse: () => null);
    final name = '${a.me?['name'] ?? ''}'.split(' ').first;
    return RefreshIndicator(
      color: cRedT,
      backgroundColor: cCard,
      edgeOffset: top,
      onRefresh: a.refresh,
      child: ListView(
        padding: EdgeInsets.only(bottom: bottomGap(context)),
        children: [
          SizedBox(
            height: top + 262,
            child: Stack(children: [
              Positioned.fill(bottom: 62, child: ClipRSuperellipse(borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)), child: const Scene())),
              Positioned(
                left: 20,
                right: 20,
                top: top + 14,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Wordmark(17),
                  const SizedBox(height: 24),
                  Text(name == '' ? '${t('hello')}!' : '${t('hello')}, $name!', maxLines: 1, overflow: TextOverflow.ellipsis, style: tx(29, w: FontWeight.w800, c: Colors.white, h: 1.1, ls: -.4)),
                  const SizedBox(height: 7),
                  SizedBox(width: 215, child: Text(t('hello_q'), style: tx(15.5, c: const Color(0xFFFFE3DD)))),
                ]),
              ),
              Positioned(left: 16, right: 16, bottom: 0, child: _Points()),
            ]),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            child: act == null ? const SizedBox(width: double.infinity) : Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: ActiveOrder(act)),
          ),
          if (a.gift != null) const Padding(padding: EdgeInsets.fromLTRB(16, 12, 16, 0), child: GiftRoad()),
          if (last != null) Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: _Last(last)),
          if (pop.length > 1) ...[
            H(t(few ? 'advise' : 'popular'), right: Tap(onTap: () => Shell.go(1), child: Text(t('all_menu'), style: tx(14.5, w: FontWeight.w600, c: cRedT)))),
            SizedBox(
              height: 232,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: pop.length,
                separatorBuilder: (_, __) => const SizedBox(width: 11),
                itemBuilder: (_, i) => SizedBox(width: 166, child: DishCard(pop[i])),
              ),
            ),
          ],
          H(t('cats')),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: LayoutBuilder(
              builder: (_, box) => Wrap(spacing: 11, runSpacing: 11, children: [
                for (final (i, c) in a.cats.indexed)
                  Tap(
                    onTap: () {
                      Shell.cat.value = c.id;
                      Shell.go(1);
                    },
                    child: Box(
                      pad: EdgeInsets.zero,
                      child: ClipRSuperellipse(
                        borderRadius: BorderRadius.circular(24),
                        child: SizedBox(
                        width: a.cats.length.isOdd && i == a.cats.length - 1 ? box.maxWidth : (box.maxWidth - 11) / 2,
                        height: 98,
                        child: Stack(children: [
                          Positioned(right: -20, bottom: -26, child: SizedBox(width: 104, height: 104, child: DishPic(img: '', name: c.items.first.ru, cat: c.ru, id: i * 3 + 1, pad: 0))),
                          Padding(padding: const EdgeInsets.fromLTRB(15, 14, 48, 10), child: Text(c.name, maxLines: 3, overflow: TextOverflow.ellipsis, style: tx(15, w: FontWeight.w600, h: 1.25))),
                        ]),
                      ),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
          for (final b in a.data!['branches'])
            if ('${b['address']}' != '')
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Row(children: [Icon(Ic.pin, size: 19, color: cRedT), const SizedBox(width: 11), Expanded(child: Text('${t('where')}: ${b['address']}', style: tx(14.5, c: cText2)))]),
              ),
        ],
      ),
    );
  }
}

/// Ұпай мен деңгей картасы. Кірмеген адамға — кіруге шақыру
class _Points extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final a = App.i, g = a.game;
    if (!a.signed) {
      return Tap(
        onTap: () => openLogin(context),
        child: Box(
          child: Row(children: [
            const Coin(50),
            const SizedBox(width: 13),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t('join'), style: tx(16.5, w: FontWeight.w700)), const SizedBox(height: 2), Text(t('join2'), style: tx(13.5, c: cText2))])),
            const SizedBox(width: 8),
            Icon(Ic.right, size: 17, color: cRedT),
          ]),
        ),
      );
    }
    if (g == null) return Box(child: Row(children: [const Coin(50), const SizedBox(width: 13), Expanded(child: Text(PhoneFmt.show('${a.me?['phone'] ?? ''}'), style: tx(17, w: FontWeight.w600)))]));
    return Tap(onTap: () => Shell.go(2), child: Box(child: LevelRow(g)));
  }
}

class LevelRow extends StatelessWidget {
  final Map g;
  const LevelRow(this.g, {super.key});
  @override
  Widget build(BuildContext context) {
    final l = g['level'] as Map, n = g['orders'] as int, next = l['next'] as int, from = l['from'] as int;
    final v = next == 0 ? 1.0 : ((n - from) / (next - from)).clamp(0.0, 1.0);
    return Row(children: [
      SizedBox(
        width: 66,
        height: 66,
        child: TweenAnimationBuilder(
          tween: Tween(begin: 0.0, end: v),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (_, x, c) => CustomPaint(painter: _Ring(x, cSoft), child: c),
          child: const Center(child: Coin(47)),
        ),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Count(g['points'], (n) => pts(n), tx(22, w: FontWeight.w800, h: 1.1))),
            Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5), decoration: ShapeDecoration(color: cRoeBg, shape: const StadiumBorder()), child: Text(t('lv_${l['key']}'), style: tx(13, w: FontWeight.w600, c: cRoeT, h: 1.2))),
          ]),
          const SizedBox(height: 6),
          Text(next == 0 ? t('lv_top') : t('lv_left', {'l': t('lv_${l['next_key']}'), 'n': next - n}), style: tx(13.5, c: cText2)),
        ]),
      ),
    ]);
  }
}

/// Санның біртіндеп өсуі
class Count extends StatelessWidget {
  final int n;
  final String Function(int) f;
  final TextStyle style;
  const Count(this.n, this.f, this.style, {super.key});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(tween: IntTween(begin: 0, end: n), duration: const Duration(milliseconds: 800), curve: Curves.easeOutCubic, builder: (_, v, __) => Text(f(v), maxLines: 1, overflow: TextOverflow.ellipsis, style: style));
}

class _Ring extends CustomPainter {
  final double v;
  final Color bg;
  _Ring(this.v, this.bg);
  @override
  void paint(Canvas c, Size s) {
    final r = (Offset.zero & s).deflate(3), p = Paint()..style = PaintingStyle.stroke..strokeWidth = 5.5..strokeCap = StrokeCap.round;
    c.drawArc(r, 0, 6.2832, false, p..color = bg);
    if (v > 0) c.drawArc(r, -math.pi / 2, 6.2832 * v, false, p..color = cRoe);
  }

  @override
  bool shouldRepaint(_Ring o) => o.v != v || o.bg != bg;
}

/// Әр N-ші тапсырысқа сыйлық (админдегі «Сыйлық» баптауы, company_gift_tier)
class GiftRoad extends StatelessWidget {
  const GiftRoad({super.key});
  @override
  Widget build(BuildContext context) {
    final g = App.i.gift!, tiers = (g['tiers'] as List), next = g['next'] as Map?;
    if (next == null) return const SizedBox.shrink();
    final max = tiers.map((e) => e['every'] as int).reduce(math.max), n = (g['count'] as int) % max, left = next['left'] as int;
    return Box(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Icon(Ic.gift, size: 19, color: cRedT), const SizedBox(width: 10), Expanded(child: Text(left == 0 ? t('gift_now') : t('gift_left', {'n': left}), style: tx(16, w: FontWeight.w700)))]),
        const SizedBox(height: 4),
        Text('${nth(next['k'])}: ${next['name']}', style: tx(14, c: cText2)),
        const SizedBox(height: 17),
        SizedBox(
          height: 34,
          child: LayoutBuilder(builder: (_, b) {
            double x(int k) => (b.maxWidth - 34) * k / max;
            return Stack(clipBehavior: Clip.none, children: [
              Positioned(left: 0, right: 0, top: 13.5, child: Container(height: 7, decoration: ShapeDecoration(color: cSoft, shape: const StadiumBorder()))),
              TweenAnimationBuilder(
                tween: Tween(begin: 0.0, end: x(n) + (n > 0 ? 17 : 0)),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (_, w, __) => Positioned(left: 0, top: 13.5, child: Container(height: 7, width: w, decoration: ShapeDecoration(color: cRed, shape: const StadiumBorder()))),
              ),
              for (final s in tiers)
                Positioned(
                  left: x(s['every']),
                  child: Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: n >= (s['every'] as int) ? cRed : cCard, border: Border.all(color: n >= (s['every'] as int) || s['every'] == (next['k'] as int) % max || (s['every'] == max && (next['k'] as int) % max == 0) ? cRed : cLine, width: 2)),
                    child: Text('${s['every']}', style: tx(12.5, w: FontWeight.w700, c: n >= (s['every'] as int) ? Colors.white : cInk, h: 1)),
                  ),
                ),
            ]);
          }),
        ),
      ]),
    );
  }
}

class _Last extends StatelessWidget {
  final Map o;
  const _Last(this.o);
  @override
  Widget build(BuildContext context) => Box(
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${t('last_order')} · ${money(o['total'])}', style: tx(13.5, c: cText2)),
              const SizedBox(height: 4),
              Text([for (final i in o['items']) '${App.i.dishes[i['id']]?.name ?? i['name']}'].join(', '), maxLines: 1, overflow: TextOverflow.ellipsis, style: tx(15.5, w: FontWeight.w600)),
            ]),
          ),
          const SizedBox(width: 12),
          Btn(t('again'), h: 40, soft: true, onTap: () => orderAgain(context, o)),
        ]),
      );
}

void orderAgain(BuildContext context, Map o) {
  if (!App.i.again(o)) toast(context, t('again_miss'));
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartPage()));
}
