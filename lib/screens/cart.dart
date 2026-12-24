import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../look.dart';
import '../store.dart';
import '../t.dart';
import '../widgets/ui.dart';
import 'order.dart';
import 'shell.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> with WidgetsBindingObserver {
  final a = App.i;
  late final types = (a.data!['types'] as List).cast<int>();
  late int type = types.isEmpty ? 0 : types.first;
  late final _addr = TextEditingController(text: _saved.isEmpty ? '' : _saved.first);
  final _flat = TextEditingController(), _note = TextEditingController();
  late final _name = TextEditingController(text: a.guestName), _phone = TextEditingController(text: PhoneFmt.show(a.guestPhone));
  late int _zone = _zones.length == 1 ? _zones.first['id'] : 0;
  int _branch = 0;
  bool _cb = false, _busy = false;
  String? _err;
  late String _pay = _payOpts.isEmpty ? 'later' : _payOpts.keys.first;
  Map? _draft; // Kaspi төлемін күтіп тұрған тапсырыс

  List<String> get _saved => ((a.me?['addresses'] ?? []) as List).cast<String>();
  Map<String, String> get _payOpts {
    final p = a.data!['pay'];
    if (p == null) return {};
    return {if (p['pre'] > 0) 'pre': '${t('pay_pre')} · ${money(p['pre'])}', if (p['full'] == true) 'full': t('pay_full'), if (p['later'] == true) 'later': t('pay_later')};
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _branch = a.data!['branch'];
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final c in [_addr, _flat, _note, _name, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) _check();
  }

  List get _zones => a.data!['zones'];
  int get _dlv => type != 1 ? 0 : (_zones.isEmpty ? a.data!['delivery'] : (_zones.firstWhere((z) => z['id'] == _zone, orElse: () => {'price': 0})['price']));
  int get _cbSum {
    if (!_cb || a.cb == null) return 0;
    final tot = a.sum + _dlv, m = a.cb!['max'] as int, cap = m > 0 ? tot * m ~/ 100 : tot;
    return cap < (a.cb!['bal'] as int) ? cap : a.cb!['bal'];
  }

  Future<void> _check() async {
    final d = _draft;
    if (d == null || _busy) return;
    try {
      final j = await a.call('draft', q: {'d': '${d['draft']}', 'key': d['key']});
      if (j['order'] != null && mounted) {
        _draft = null;
        await a.placed(j['order']);
        _done(j['order']);
      }
    } on ApiError catch (_) {}
  }

  void _done(Map o) {
    if (mounted) Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => OrderPage(o, fresh: true)));
  }

  Future<void> _send() async {
    String? e;
    final min = a.data!['min'] as int;
    if (type == 1 && _zones.isNotEmpty && _zone == 0) e = t('fill_zone');
    if (type == 1 && _addr.text.trim() == '') e ??= t('fill_addr');
    if (type == 1 && min > 0 && a.sum < min) e ??= t('min_sum', {'s': money(min)});
    if (!a.signed && (PhoneFmt.digits(_phone.text).length != 10 || !PhoneFmt.digits(_phone.text).startsWith('7'))) e ??= t('fill_phone');
    setState(() {
      _err = e;
      _busy = e == null;
    });
    if (e != null) return;
    try {
      final j = await a.send({
        'type': type,
        'branch': _branch,
        'items': {for (final x in a.cart.entries) '${x.key}': x.value},
        'address': _addr.text.trim(),
        'floor_apt': _flat.text.trim(),
        'zone': _zone,
        'comment': _note.text.trim(),
        'name': _name.text.trim(),
        'phone': PhoneFmt.digits(_phone.text),
        'use_cb': _cb ? 1 : 0,
        'reward': a.reward,
        'pay': _pay,
      });
      _busy = false;
      if (j['order'] != null) return _done(j['order']);
      _draft = j;
      if (mounted) setState(() {});
      await launchUrl(Uri.parse(kApi).replace(queryParameters: {'a': 'pay', 'c': kCompany, 'd': '${j['draft']}', 'key': j['key']}), mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) setState(() { _busy = false; _err = errText(e); });
      if (e is ApiError && e.msg != '') a.refresh(); // стопқа түскен не бағасы өзгерген тағам болуы мүмкін
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: a, builder: _page);

  Widget _page(BuildContext context, _) {
    final gifts = a.myGifts, total = a.sum + _dlv - _cbSum, earn = a.earn(a.sum - _cbSum);
    Widget line(String l, String r, {bool big = false, Color? c}) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [Expanded(child: Text(l, style: tx(big ? 18 : 15, w: big ? FontWeight.w700 : FontWeight.w500, c: c ?? (big ? cInk : cText2)))), Text(r, style: tx(big ? 20 : 15, w: big ? FontWeight.w800 : FontWeight.w600, c: c ?? cInk))]));
    return Scaffold(
      body: Column(children: [
        TopBar(t('cart'), right: a.cart.isEmpty ? null : Tap(label: t('clear'), onTap: a.clear, child: SizedBox(width: 44, height: 44, child: Icon(Ic.trash, size: 19, color: cText2)))),
        if (a.cart.isEmpty)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(40, 0, 40, 90),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Image.asset('assets/food/set0.webp', width: 190),
                const SizedBox(height: 16),
                Text(t('cart_empty'), style: tx(21, w: FontWeight.w700)),
                const SizedBox(height: 5),
                Text(t('cart_empty2'), textAlign: TextAlign.center, style: tx(15, c: cText2)),
                const SizedBox(height: 22),
                Btn(t('to_menu'), onTap: () { Navigator.of(context).popUntil((r) => r.isFirst); Shell.go(1); }),
              ]),
            ),
          )
        else ...[
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 20), keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, children: [
              Box(
                pad: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                child: Column(children: [
                  for (final e in a.cart.entries)
                    Padding(
                      key: ValueKey(e.key),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(children: [
                        SizedBox(width: 62, height: 62, child: ClipRSuperellipse(borderRadius: BorderRadius.circular(16), child: DishPic.of(a.dishes[e.key]!, pad: 0))),
                        const SizedBox(width: 11),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(a.dishes[e.key]!.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: tx(15, w: FontWeight.w600, h: 1.2)), const SizedBox(height: 3), Text(money(a.dishes[e.key]!.price * e.value), style: tx(14.5, c: cText2))])),
                        const SizedBox(width: 8),
                        Qty(e.value, (n) => a.add(e.key, n), s: 35),
                      ]),
                    ),
                ]),
              ),
              if (gifts.isNotEmpty) ...[
                _h(t('my_gifts')),
                for (final g in gifts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Tap(
                      onTap: () => a.setReward(a.reward == g['id'] ? 0 : g['id']),
                      child: Box(
                        r: 21,
                        pad: const EdgeInsets.fromLTRB(9, 9, 15, 9),
                        color: a.reward == g['id'] ? cRoeBg : null,
                        child: Row(children: [
                          giftPic(g, 50),
                          const SizedBox(width: 11),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(giftName(g), style: tx(15, w: FontWeight.w600)), Text('${t('gift_put')} · ${t('gift_till', {'d': dmy(g['exp'])})}', style: tx(13, c: cText2))])),
                          Dot(a.reward == g['id']),
                        ]),
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 18),
              if (types.isEmpty) Box(child: Text(t('closed_order'), style: tx(15.5, w: FontWeight.w600))),
              if (types.length > 1) Seg({for (final x in types) '$x': t(x == 1 ? 'delivery' : 'pickup')}, '$type', (v) => setState(() => type = int.parse(v))),
              const SizedBox(height: 10),
              AnimatedSize(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: type == 1
                    ? Column(children: [
                        if (_saved.length > 1)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: SizedBox(
                              height: 38,
                              child: ListView(scrollDirection: Axis.horizontal, children: [
                                for (final s in _saved)
                                  Padding(padding: const EdgeInsets.only(right: 7), child: Tap(onTap: () => setState(() => _addr.text = s), child: Container(alignment: Alignment.center, padding: const EdgeInsets.symmetric(horizontal: 14), decoration: ShapeDecoration(color: _addr.text == s ? cRedBg : cCard, shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(14))), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 210), child: Text(s, maxLines: 1, overflow: TextOverflow.ellipsis, style: tx(13.5, w: FontWeight.w600, c: _addr.text == s ? cRedT : cInk)))))),
                              ]),
                            ),
                          ),
                        if (_zones.isNotEmpty) ...[
                          Tap(
                            onTap: _pickZone,
                            child: Container(
                              height: 56,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              decoration: ShapeDecoration(color: cSoft, shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(17))),
                              child: Row(children: [Expanded(child: Text(_zone == 0 ? '${t('zone')}: ${t('choose')}' : '${_zones.firstWhere((z) => z['id'] == _zone)['name']} · ${money(_dlv)}', style: tx(16, c: _zone == 0 ? cText2 : cInk))), Icon(Ic.right, size: 15, color: cText2)]),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Field(_addr, t('address'), hint: t('address_h'), fill: const [AutofillHints.streetAddressLine1], on: (_) => setState(() {})),
                        const SizedBox(height: 10),
                        Field(_flat, t('floor')),
                        const SizedBox(height: 10),
                      ])
                    : Column(children: [
                        for (final b in a.data!['branches'])
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Tap(
                              onTap: () => setState(() => _branch = b['id']),
                              child: Box(child: Row(children: [Icon(Ic.pin, size: 19, color: cRedT), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t('pickup_at'), style: tx(13, c: cText2)), Text('${b['address'] == '' ? b['name'] : b['address']}', style: tx(15.5, w: FontWeight.w600))])), if ((a.data!['branches'] as List).length > 1) Dot(_branch == b['id'])])),
                            ),
                          ),
                      ]),
              ),
              if (!a.signed) ...[
                Field(_name, t('name'), fill: const [AutofillHints.givenName]),
                const SizedBox(height: 10),
                Field(_phone, t('phone'), hint: '8 (700) 000-00-00', type: TextInputType.phone, fmt: [PhoneFmt()]),
                const SizedBox(height: 10),
              ],
              Field(_note, t('comment'), hint: t('comment_h')),
              _h(t('pay')),
              if (_payOpts.isEmpty)
                Box(child: Row(children: [Expanded(child: Text(t('pay_later'), style: tx(15.5, w: FontWeight.w600))), Text(t('pay_later2'), style: tx(13.5, c: cText2))]))
              else
                for (final p in _payOpts.entries) Padding(padding: const EdgeInsets.only(bottom: 8), child: Tap(onTap: () => setState(() => _pay = p.key), child: Box(r: 21, child: Row(children: [Expanded(child: Text(p.value, style: tx(15.5, w: FontWeight.w600))), Dot(_pay == p.key)])))),
              if (a.cb != null && _pay == 'later') Padding(padding: const EdgeInsets.only(top: 8), child: Tap(onTap: () => setState(() => _cb = !_cb), child: Box(r: 21, child: Row(children: [Expanded(child: Text('${t('cb_use')} · ${money(a.cb!['bal'])}', style: tx(15.5, w: FontWeight.w600))), Dot(_cb)])))),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(children: [
                  line(t('food'), money(a.sum)),
                  if (type == 1) line(t('delivery'), _zones.isNotEmpty && _zone == 0 ? '—' : money(_dlv)),
                  if (_cbSum > 0) line(t('cb_use'), money(-_cbSum)),
                  if (a.reward != 0) line(giftName(gifts.firstWhere((g) => g['id'] == a.reward)), t('free'), c: cRoeT),
                  if (earn > 0 && a.signed) Padding(padding: const EdgeInsets.only(top: 6), child: Row(children: [const Coin(21), const SizedBox(width: 8), Expanded(child: Text(t('will_get', {'p': pts(earn)}), style: tx(14, w: FontWeight.w600, c: cRoeT)))])),
                ]),
              ),
            ]),
          ),
          Container(
            color: cBg,
            padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + MediaQuery.viewPaddingOf(context).bottom * (MediaQuery.viewInsetsOf(context).bottom > 0 ? 0 : .7)),
            child: Column(children: [
              AnimatedSize(duration: const Duration(milliseconds: 220), child: _err == null ? const SizedBox(width: double.infinity) : Padding(padding: const EdgeInsets.only(bottom: 9), child: Text(_err!, textAlign: TextAlign.center, style: tx(14.5, w: FontWeight.w600, c: cRedT)))),
              Btn(t('send'), right: money(total), busy: _busy, onTap: types.isEmpty ? null : _send),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _h(String s) => Padding(padding: const EdgeInsets.fromLTRB(4, 22, 4, 10), child: Text(s, style: tx(17, w: FontWeight.w700)));

  Future<void> _pickZone() async {
    final z = await sheet<int>(context, (c) => ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), children: [
          for (final z in _zones) Tap(onTap: () => Navigator.pop(c, z['id'] as int), child: Padding(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6), child: Row(children: [Expanded(child: Text('${z['name']}', style: tx(16, w: FontWeight.w600))), Text(money(z['price']), style: tx(15, c: cText2))]))),
        ]));
    if (z != null) setState(() => _zone = z);
  }
}

String giftName(Map g) => App.i.dishes[g['product_id']]?.name ?? '${g['name']}';

/// Сыйлық тағамның суреті. Мәзірде жоқ болса да (жасырын), атынан табылады
Widget giftPic(Map m, double s) {
  final d = App.i.dishes[m['product_id']];
  return SizedBox(width: s, height: s, child: d != null ? DishPic.of(d, pad: 0) : DishPic(img: m['img'] ?? '', name: '${m['name']}', cat: '${m['cat'] ?? ''}', id: m['product_id'], pad: 0));
}

String dmy(String s) => s.length < 10 ? s : '${s.substring(8, 10)}.${s.substring(5, 7)}';

class Dot extends StatelessWidget {
  final bool on;
  const Dot(this.on, {super.key});
  @override
  Widget build(BuildContext context) => AnimatedContainer(duration: const Duration(milliseconds: 200), width: 25, height: 25, decoration: BoxDecoration(shape: BoxShape.circle, color: on ? cRed : Colors.transparent, border: Border.all(color: on ? cRed : cText2.withValues(alpha: .5), width: 1.8)), child: AnimatedScale(scale: on ? 1 : 0, duration: const Duration(milliseconds: 200), child: const Icon(Ic.check, size: 12, color: Colors.white)));
}

class TopBar extends StatelessWidget {
  final String title;
  final Widget? right;
  const TopBar(this.title, {super.key, this.right});
  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(8, MediaQuery.viewPaddingOf(context).top + 4, 8, 6),
        child: Row(children: [
          Tap(label: t('close'), onTap: () => Navigator.of(context).maybePop(), child: SizedBox(width: 44, height: 44, child: Icon(Ic.left, size: 19, color: cInk))),
          Expanded(child: Text(title, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: tx(17.5, w: FontWeight.w700))),
          right ?? const SizedBox(width: 44),
        ]),
      );
}
