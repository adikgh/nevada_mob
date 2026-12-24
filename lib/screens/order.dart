import 'dart:async';

import 'package:flutter/material.dart';

import '../look.dart';
import '../store.dart';
import '../t.dart';
import '../widgets/ui.dart';
import 'cart.dart';
import 'home.dart';

/// Базадағы күй (retail_orders_status) → клиентке көрінетін қадам
int orderStep(Map o) => switch (o['status']) { 8 => 1, 2 || 9 || 11 => 2, 3 => 3, 4 => 4, _ => 0 };
List<(int, IconData, String)> orderSteps(Map o) => [
      (0, Ic.send, 's_new'),
      (1, Ic.chef, 's_cook'),
      (2, Ic.bag, 's_ready'),
      if (o['type'] == 1) (3, Ic.moto, 's_way'),
      (4, Ic.check, o['type'] == 1 ? 's_done' : 's_done2'),
    ];
String orderWord(Map o) => App.refused(o) ? t('s_no') : t(orderSteps(o).lastWhere((s) => s.$1 <= orderStep(o)).$3);

DateTime _dt(String s) => DateTime.parse(s).toLocal();
String hm(String s) => '${_dt(s).hour.toString().padLeft(2, '0')}:${_dt(s).minute.toString().padLeft(2, '0')}';
String dayHm(String s) => '${_dt(s).day.toString().padLeft(2, '0')}.${_dt(s).month.toString().padLeft(2, '0')}, ${hm(s)}';

void openOrder(BuildContext c, Map o) => Navigator.of(c).push(MaterialPageRoute(builder: (_) => OrderPage(o)));

/// Басты беттегі жүріп жатқан тапсырыс
class ActiveOrder extends StatelessWidget {
  final Map o;
  const ActiveOrder(this.o, {super.key});
  @override
  Widget build(BuildContext context) {
    final steps = orderSteps(o), at = steps.lastIndexWhere((s) => s.$1 <= orderStep(o));
    return Tap(
      onTap: () => openOrder(context, o),
      child: Box(
        color: cRedBg,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(steps[at].$2, size: 21, color: cRedT),
            const SizedBox(width: 11),
            Expanded(child: Text(orderWord(o), style: tx(18, w: FontWeight.w700))),
            Text('№${o['num']}', style: tx(14.5, w: FontWeight.w600, c: cRedT)),
          ]),
          const SizedBox(height: 14),
          Row(children: [for (var i = 0; i < steps.length; i++) Expanded(child: AnimatedContainer(duration: const Duration(milliseconds: 500), height: 6, margin: EdgeInsets.only(right: i < steps.length - 1 ? 5 : 0), decoration: ShapeDecoration(color: i <= at ? cRed : cRedT.withValues(alpha: .18), shape: const StadiumBorder())))]),
        ]),
      ),
    );
  }
}

class OrderPage extends StatefulWidget {
  final Map o;
  final bool fresh;
  const OrderPage(this.o, {super.key, this.fresh = false});
  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  late Map o = widget.o;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _load();
    _t = Timer.periodic(const Duration(seconds: 20), (_) => App.open(o) ? _load() : _t?.cancel());
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final j = await App.i.call('order', q: {'id': '${o['id']}', 'key': o['key']});
      if (mounted) setState(() => o = j['order']);
    } on ApiError catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final steps = orderSteps(o), at = steps.lastIndexWhere((s) => s.$1 <= orderStep(o)), no = App.refused(o);
    final log = (o['log'] ?? []) as List;
    String? time(int step) {
      if (step == 0) return hm(o['dt']);
      for (final l in log) {
        if (orderStep({'status': l['st']}) == step) return hm(l['dt']);
      }
      return null;
    }

    return Scaffold(
      body: Column(children: [
        TopBar('${t('order')} №${o['num']}'),
        Expanded(
          child: ListView(padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + MediaQuery.viewPaddingOf(context).bottom), children: [
            if (widget.fresh && !no)
              TweenAnimationBuilder(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutBack,
                builder: (_, v, c) => Transform.scale(scale: .7 + .3 * v, child: c),
                child: Padding(padding: const EdgeInsets.only(bottom: 18), child: Column(children: [Image.asset('assets/food/set1.webp', width: 170), const SizedBox(height: 10), Text(t('accepted'), style: tx(24, w: FontWeight.w800))])),
              ),
            Box(
              child: no
                  ? Row(children: [Icon(Ic.x, size: 20, color: cRedT), const SizedBox(width: 12), Text(t('s_no'), style: tx(18, w: FontWeight.w700))])
                  : Column(children: [
                      for (final (i, s) in steps.indexed)
                        IntrinsicHeight(
                          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                            Column(children: [
                              AnimatedContainer(duration: const Duration(milliseconds: 400), width: 40, height: 40, decoration: ShapeDecoration(color: i <= at ? cRed : cSoft, shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(15))), child: Icon(s.$2, size: 17, color: i <= at ? Colors.white : cText2)),
                              if (i < steps.length - 1) Expanded(child: Container(width: 3, constraints: const BoxConstraints(minHeight: 16), margin: const EdgeInsets.symmetric(vertical: 4), decoration: BoxDecoration(color: i < at ? cRed : cSoft, borderRadius: BorderRadius.circular(3)))),
                            ]),
                            const SizedBox(width: 14),
                            Expanded(child: Padding(padding: const EdgeInsets.only(top: 9), child: Text(t(s.$3), style: tx(16, w: i == at ? FontWeight.w700 : FontWeight.w500, c: i <= at ? cInk : cText2)))),
                            Padding(padding: const EdgeInsets.only(top: 10), child: Text(i <= at ? time(s.$1) ?? '' : '', style: tx(14.5, c: cText2))),
                          ]),
                        ),
                    ]),
            ),
            const SizedBox(height: 12),
            Box(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (final i in o['items'])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 11),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      SizedBox(width: 34, child: Text('${i['q']} ×', style: tx(15, w: FontWeight.w600, c: cText2))),
                      Expanded(child: Text('${App.i.dishes[i['id']]?.name ?? i['name']}', style: tx(15.5, w: FontWeight.w500))),
                      const SizedBox(width: 10),
                      Text(i['price'] == 0 ? t('free') : money(i['price'] * i['q']), style: tx(15.5, w: FontWeight.w600, c: i['price'] == 0 ? cRoeT : cInk)),
                    ]),
                  ),
                if (o['type'] == 1) Padding(padding: const EdgeInsets.only(bottom: 11), child: Row(children: [Expanded(child: Text(t('delivery'), style: tx(15.5, c: cText2))), Text(money(o['delivery']), style: tx(15.5, w: FontWeight.w600))])),
                Row(children: [Expanded(child: Text(t('total'), style: tx(18, w: FontWeight.w700))), Text(money(o['total']), style: tx(20, w: FontWeight.w800))]),
              ]),
            ),
            if ('${o['address']}' != '') ...[
              const SizedBox(height: 12),
              Box(child: Row(children: [Icon(Ic.pin, size: 18, color: cRedT), const SizedBox(width: 12), Expanded(child: Text('${o['address']}', style: tx(15.5)))])),
            ],
            const SizedBox(height: 18),
            if (!App.open(o)) Btn(t('again'), icon: Ic.redo, onTap: () => orderAgain(context, o)),
          ]),
        ),
      ]),
    );
  }
}

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: App.i,
        builder: (context, _) {
          final list = App.i.allOrders;
          return Scaffold(
            body: Column(children: [
              TopBar(t('orders')),
              Expanded(
                child: list.isEmpty
                    ? Center(child: Padding(padding: const EdgeInsets.only(bottom: 90), child: Column(mainAxisSize: MainAxisSize.min, children: [Image.asset('assets/food/set3.webp', width: 170), const SizedBox(height: 14), Text(t('orders_no'), style: tx(17, c: cText2))])))
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + MediaQuery.viewPaddingOf(context).bottom),
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final o = list[i] as Map, open = App.open(o);
                          return Tap(
                            onTap: () => openOrder(context, o),
                            child: Box(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Row(children: [Expanded(child: Text('№${o['num']} · ${dayHm(o['dt'])}', style: tx(14, c: cText2))), Text(orderWord(o), style: tx(14, w: FontWeight.w600, c: open ? cRoeT : App.refused(o) ? cText2 : cGreen))]),
                                const SizedBox(height: 7),
                                Text([for (final x in o['items']) '${App.i.dishes[x['id']]?.name ?? x['name']}'].join(', '), maxLines: 2, overflow: TextOverflow.ellipsis, style: tx(15.5, w: FontWeight.w600)),
                                const SizedBox(height: 9),
                                Row(children: [Expanded(child: Text(money(o['total']), style: tx(17, w: FontWeight.w700))), if (!open) Btn(t('again'), soft: true, h: 38, onTap: () => orderAgain(context, o))]),
                              ]),
                            ),
                          );
                        },
                      ),
              ),
            ]),
          );
        },
      );
}
