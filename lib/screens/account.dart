import 'package:flutter/material.dart';

import '../look.dart';
import '../store.dart';
import '../t.dart';
import '../widgets/ui.dart';
import 'cart.dart';
import 'home.dart';
import 'login.dart';
import 'order.dart';
import 'qr.dart';
import 'shell.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});
  @override
  Widget build(BuildContext context) {
    final a = App.i, name = '${a.me?['name'] ?? ''}', phone = PhoneFmt.show('${a.me?['phone'] ?? ''}');
    Widget row(IconData i, String l, VoidCallback on, {String? v}) => Tap(
          onTap: on,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
            child: Row(children: [Icon(i, size: 20, color: cRedT), const SizedBox(width: 14), Expanded(child: Text(l, style: tx(16, w: FontWeight.w600))), if (v != null) Padding(padding: const EdgeInsets.only(right: 9), child: Text(v, style: tx(15, c: cText2))), Icon(Ic.right, size: 13, color: cText2)]),
          ),
        );
    const gap = SizedBox(height: 12);
    return ListView(padding: EdgeInsets.fromLTRB(16, MediaQuery.viewPaddingOf(context).top + 16, 16, bottomGap(context)), children: [
      Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 14), child: Text(t('acc'), style: tx(28, w: FontWeight.w800, h: 1.1))),
      if (!a.signed)
        Box(
          pad: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [const Coin(62), const SizedBox(width: 15), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t('join'), style: tx(18, w: FontWeight.w700)), const SizedBox(height: 3), Text(t('join2'), style: tx(14.5, c: cText2))]))]),
            const SizedBox(height: 17),
            Btn(t('signin'), onTap: () => openLogin(context)),
          ]),
        )
      else ...[
        Box(
          child: Row(children: [
            Container(width: 56, height: 56, alignment: Alignment.center, decoration: const ShapeDecoration(gradient: kNight, shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.all(Radius.circular(21)))), child: name == '' ? const Icon(Ic.user, color: Colors.white, size: 23) : Text(name.characters.first.toUpperCase(), style: tx(24, w: FontWeight.w700, c: Colors.white, h: 1))),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name == '' ? t('name') : name, maxLines: 1, overflow: TextOverflow.ellipsis, style: tx(19, w: FontWeight.w700)), const SizedBox(height: 2), Text(phone, style: tx(15, c: cText2))])),
            Tap(label: t('name'), onTap: () => _editName(context), child: SizedBox(width: 44, height: 44, child: Icon(Ic.pen, size: 18, color: cText2))),
          ]),
        ),
        if (a.game != null) ...[gap, Tap(onTap: () => Shell.go(2), child: Box(child: LevelRow(a.game!)))],
        if (a.gift != null) ...[gap, const GiftRoad()],
      ],
      gap,
      Box(
        pad: const EdgeInsets.symmetric(vertical: 5),
        child: Column(children: [
          row(Ic.receipt, t('orders'), () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OrdersPage())), v: a.allOrders.isEmpty ? null : '${a.allOrders.length}'),
          if (a.signed) row(Ic.qr, t('qr_title'), () => showQr(context)),
          if (a.signed && a.gameOn) row(Ic.gift, t('my_gifts'), () => _gifts(context), v: a.myGifts.isEmpty ? null : '${a.myGifts.length}'),
          if (a.signed) row(Ic.pin, t('addresses'), () => _addr(context)),
        ]),
      ),
      gap,
      Box(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t('lang'), style: tx(14.5, w: FontWeight.w600, c: cText2)),
          const SizedBox(height: 8),
          Seg(langs, a.lang, a.setLang),
          const SizedBox(height: 16),
          Text(t('theme'), style: tx(14.5, w: FontWeight.w600, c: cText2)),
          const SizedBox(height: 8),
          Seg({'auto': t('th_auto'), 'light': t('th_light'), 'dark': t('th_dark')}, Look.i.mode, Look.i.set),
        ]),
      ),
      for (final b in a.data!['branches'])
        if ('${b['address']}' != '') ...[
          gap,
          Box(child: Row(children: [Icon(Ic.pin, size: 20, color: cRedT), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t('where'), style: tx(13.5, c: cText2)), Text('${b['address']}', style: tx(16, w: FontWeight.w600))]))])),
        ],
      if (a.signed) ...[
        gap,
        Box(pad: const EdgeInsets.symmetric(vertical: 5), child: row(Ic.out, t('logout'), () async {
          if (await ask(context, t('logout_q'), t('logout'))) a.logout();
        })),
      ],
    ]);
  }

  void _editName(BuildContext context) {
    final n = TextEditingController(text: '${App.i.me?['name'] ?? ''}');
    var busy = false;
    sheet(
      context,
      (c) => StatefulBuilder(
        builder: (c, set) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Field(n, t('name'), auto: true),
            const SizedBox(height: 14),
            Btn(t('save'), busy: busy, onTap: () async {
              if (n.text.trim() == '') return;
              set(() => busy = true);
              try {
                await App.i.saveMe({'name': n.text.trim()});
                if (c.mounted) Navigator.pop(c);
              } catch (e) {
                if (c.mounted) {
                  set(() => busy = false);
                  toast(c, errText(e));
                }
              }
            }),
          ]),
        ),
      ),
    );
  }

  void _addr(BuildContext context) => sheet(context, (c) {
        final list = (App.i.me?['addresses'] ?? []) as List;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(t('addresses'), style: tx(20, w: FontWeight.w700)),
            const SizedBox(height: 8),
            if (list.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text(t('addr_no'), style: tx(15.5, c: cText2))),
            for (final x in list)
              Row(children: [
                Expanded(child: Text('$x', style: tx(16))),
                Tap(
                  label: t('clear'),
                  onTap: () => App.i.saveMe({'addr_del': x}).catchError((e) {
                    if (c.mounted) toast(c, errText(e));
                  }),
                  child: SizedBox(width: 46, height: 48, child: Icon(Ic.trash, size: 18, color: cText2)),
                ),
              ]),
          ]),
        );
      });

  void _gifts(BuildContext context) => sheet(context, (c) => MyGifts(onUse: () => Navigator.pop(c)));
}

class MyGifts extends StatelessWidget {
  final VoidCallback onUse;
  const MyGifts({super.key, required this.onUse});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(t('my_gifts'), style: tx(20, w: FontWeight.w700)),
          const SizedBox(height: 8),
          if (App.i.myGifts.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text(t('levels2'), style: tx(15.5, c: cText2))),
          for (final g in App.i.myGifts)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(children: [
                giftPic(g, 50),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(giftName(g), style: tx(16, w: FontWeight.w600)), Text(t('gift_till', {'d': dmy(g['exp'])}), style: tx(13.5, c: cText2))])),
              ]),
            ),
          const SizedBox(height: 10),
          Btn(t('to_menu'), onTap: () { onUse(); Shell.go(1); }),
        ]),
      );
}
