import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../look.dart';
import '../store.dart';
import '../t.dart';
import '../widgets/ui.dart';

class DishCard extends StatelessWidget {
  final Dish d;
  const DishCard(this.d, {super.key});
  @override
  Widget build(BuildContext context) {
    final q = App.i.cart[d.id] ?? 0;
    return Tap(
      onTap: () => openDish(context, d),
      child: Box(
        pad: EdgeInsets.zero,
        child: ClipRSuperellipse(
          borderRadius: BorderRadius.circular(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Opacity(opacity: d.stop ? .45 : 1, child: SizedBox(width: double.infinity, child: DishPic.of(d)))),
            Padding(
              padding: const EdgeInsets.fromLTRB(13, 6, 9, 9),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(height: 37, child: Text(d.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: tx(14.5, w: FontWeight.w600, h: 1.25))),
                const SizedBox(height: 4),
                SizedBox(
                  height: 36,
                  child: Row(children: [
                    Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(d.stop ? t('stop') : money(d.price), style: tx(d.stop ? 13.5 : 15.5, w: d.stop ? FontWeight.w500 : FontWeight.w700, c: d.stop ? cText2 : cInk)))),
                    if (!d.stop) const SizedBox(width: 6),
                    if (!d.stop)
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                        child: q == 0
                            ? Tap(key: const ValueKey(0), label: '${t('add')}: ${d.name}', onTap: () => App.i.add(d.id), child: Container(width: 36, height: 36, decoration: ShapeDecoration(color: cRed, shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(14))), child: const Icon(Ic.plus, size: 15, color: Colors.white)))
                            : Qty(q, (n) => App.i.add(d.id, n), key: const ValueKey(1), s: 29),
                      ),
                  ]),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

Future<void> openDish(BuildContext context, Dish d) {
  var n = 1;
  return sheet(
    context,
    (c) => StatefulBuilder(builder: (c, set) {
      final a = App.i;
      final rec = [for (final id in a.data!['recommend']) a.dishes[id]].whereType<Dish>().toList();
      final more = (rec.isNotEmpty ? rec : (a.dishes.values.where((x) => x.price <= 1300).toList()..sort((x, y) => x.price - y.price))).where((x) => x.id != d.id && !x.stop).take(8).toList();
      return Column(mainAxisSize: MainAxisSize.min, children: [
        Flexible(
          child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 4, 20, 14), children: [
            TweenAnimationBuilder(
              tween: Tween(begin: .82, end: 1.0),
              duration: const Duration(milliseconds: 520),
              curve: Curves.easeOutBack,
              builder: (_, v, w) => Transform.scale(scale: v, child: w),
              child: d.img == '' ? SizedBox(height: 252, child: DishPic.of(d, pad: 0)) : ClipRSuperellipse(borderRadius: BorderRadius.circular(26), child: SizedBox(height: 290, child: DishPic.of(d))),
            ),
            if (d.img == '') Padding(padding: const EdgeInsets.only(top: 4), child: Text(t('art_note'), textAlign: TextAlign.center, style: tx(12.5, c: cText2))),
            const SizedBox(height: 14),
            Text(d.name, style: tx(25, w: FontWeight.w800, h: 1.15, ls: -.3)),
            if (d.desc != '') Padding(padding: const EdgeInsets.only(top: 9), child: Text(d.desc.replaceAll(RegExp(r'\*{3,}'), '').replaceAll('\r', '').replaceAll(RegExp(r'\s*\n\s*'), '\n').trim(), style: tx(15, c: cText2, h: 1.5))),
            if (a.earn(d.price) > 0) Padding(padding: const EdgeInsets.only(top: 12), child: Row(children: [const Coin(22), const SizedBox(width: 8), Text('+${pts(a.earn(d.price * n))}', style: tx(14.5, w: FontWeight.w600, c: cRoeT))])),
            if (more.isNotEmpty) ...[
              Padding(padding: const EdgeInsets.only(top: 24, bottom: 10), child: Text(t('more'), style: tx(16.5, w: FontWeight.w700))),
              SizedBox(
                height: 74,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  itemCount: more.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 9),
                  itemBuilder: (_, i) => MiniDish(more[i]),
                ),
              ),
            ],
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: d.stop
              ? Btn(t('stop'))
              : Row(children: [
                  Qty(n, (k) => set(() => n = (n + k).clamp(1, 99)), s: 50),
                  const SizedBox(width: 10),
                  Expanded(child: Btn(t('add'), right: money(d.price * n), onTap: () { HapticFeedback.mediumImpact(); a.add(d.id, n); Navigator.pop(c); })),
                ]),
        ),
      ]);
    }),
  );
}

/// «Тағы қосасыз ба?» қатарындағы шағын карта
class MiniDish extends StatelessWidget {
  final Dish d;
  const MiniDish(this.d, {super.key});
  @override
  Widget build(BuildContext context) {
    final q = App.i.cart[d.id] ?? 0;
    return Tap(
      onTap: () => App.i.add(d.id),
      child: Box(
        r: 19,
        pad: const EdgeInsets.fromLTRB(7, 7, 13, 7),
        child: Row(children: [
          SizedBox(width: 58, height: 58, child: ClipRSuperellipse(borderRadius: BorderRadius.circular(14), child: DishPic.of(d, pad: 0))),
          const SizedBox(width: 9),
          ConstrainedBox(constraints: const BoxConstraints(maxWidth: 112), child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(d.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: tx(14, w: FontWeight.w600)), const SizedBox(height: 2), Text(money(d.price), style: tx(13.5, c: cText2))])),
          const SizedBox(width: 11),
          Container(width: 28, height: 28, alignment: Alignment.center, decoration: ShapeDecoration(color: q > 0 ? cRed : cRedBg, shape: const CircleBorder()), child: q > 0 ? Text('$q', style: tx(13, w: FontWeight.w700, c: Colors.white, h: 1)) : Icon(Ic.plus, size: 12, color: cRedT)),
        ]),
      ),
    );
  }
}
