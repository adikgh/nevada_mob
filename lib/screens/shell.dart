import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../look.dart';
import '../store.dart';
import '../t.dart';
import '../widgets/scene.dart';
import '../widgets/ui.dart';
import 'account.dart';
import 'cart.dart';
import 'game.dart';
import 'home.dart';
import 'menu.dart';
import 'qr.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  static final tab = ValueNotifier(0);

  /// «Мәзір» бетін осы санаттан ашу
  static final cat = ValueNotifier(0);
  static void go(int i) => tab.value = i;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  bool _splash = true;
  final _seen = {0};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Shell.tab.addListener(_ch);
    App.i.addListener(_ch);
    Future.delayed(const Duration(milliseconds: 1500), () => mounted ? setState(() => _splash = false) : null);
  }

  void _ch() => setState(() => _seen.add(Shell.tab.value));

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) App.i.refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    Shell.tab.removeListener(_ch);
    App.i.removeListener(_ch);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final i = Shell.tab.value, a = App.i;
    final Widget body;
    if (a.data == null) {
      body = _Wait(a.error);
    } else {
      body = Stack(children: [
        for (var k = 0; k < 4; k++)
          if (_seen.contains(k))
            Positioned.fill(
              key: ValueKey(k),
              child: IgnorePointer(
                ignoring: k != i,
                child: AnimatedOpacity(opacity: k == i ? 1 : 0, duration: const Duration(milliseconds: 220), child: TickerMode(enabled: k == i, child: ExcludeSemantics(excluding: k != i, child: switch (k) {
                  // const емес: App өзгергенде бет қайта салынуы керек
                  0 => HomePage(),
                  1 => MenuPage(),
                  2 => GamePage(),
                  _ => AccountPage(),
                }))),
              ),
            ),
        Positioned(left: 0, right: 0, bottom: 0, child: _Bottom(i)),
      ]);
    }
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Look.i.dark || i == 0 || i == 2 || _splash || a.data == null ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(fit: StackFit.expand, children: [
          body,
          IgnorePointer(
            ignoring: !_splash,
            child: AnimatedOpacity(
              opacity: _splash ? 1 : 0,
              duration: const Duration(milliseconds: 550),
              curve: Curves.easeInOut,
              child: TickerMode(enabled: _splash, child: const _Splash()),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        const Scene(sun: .5),
        Center(
          child: TweenAnimationBuilder(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, v, c) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 26 * (1 - v)), child: c)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [Image.asset('assets/food/one0.webp', width: 168), const SizedBox(height: 18), const Wordmark(38)]),
          ),
        ),
      ]);
}

/// Алғаш ашылғанда мәзір әлі келмеген не интернет жоқ
class _Wait extends StatelessWidget {
  final String? err;
  const _Wait(this.err);
  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        const Scene(sun: .5),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Image.asset('assets/food/one0.webp', width: 132),
              const SizedBox(height: 16),
              const Wordmark(32),
              const SizedBox(height: 34),
              if (err == null) const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.6)),
              if (err != null) ...[
                Text(err == 'net' ? t('e_net') : t('e_server'), textAlign: TextAlign.center, style: tx(17, c: Colors.white)),
                const SizedBox(height: 18),
                SizedBox(width: 210, child: Btn(t('retry'), soft: true, onTap: App.i.refresh)),
              ],
            ]),
          ),
        ),
      ]);
}

class _Bottom extends StatelessWidget {
  final int i;
  const _Bottom(this.i);
  @override
  Widget build(BuildContext context) {
    final a = App.i, b = MediaQuery.viewPaddingOf(context).bottom;
    Widget item(int k, IconData ic, String l) {
      final on = i == k, dot = k == 2 && a.game != null && (a.game!['daily']['done'] == false || a.game!['spins'] > 0);
      return Expanded(
        child: Tap(
          label: l,
          onTap: () => Shell.go(k),
          child: SizedBox(
            height: 62,
            child: ExcludeSemantics(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Stack(clipBehavior: Clip.none, children: [
                  TweenAnimationBuilder(tween: ColorTween(end: on ? cRedT : cText2), duration: const Duration(milliseconds: 220), builder: (_, c, __) => Icon(ic, size: 22, color: c)),
                  if (dot) const Positioned(right: -5, top: -3, child: CircleAvatar(radius: 4.5, backgroundColor: cRoe)),
                ]),
                const SizedBox(height: 5),
                Text(l, maxLines: 1, style: tx(11.5, w: on ? FontWeight.w600 : FontWeight.w500, c: on ? cRedT : cText2, h: 1.1)),
              ]),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(14, 0, 14, b > 18 ? b - 8 : 12),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (c, an) => SizeTransition(sizeFactor: an, alignment: Alignment.topCenter, child: FadeTransition(opacity: an, child: c)),
          child: a.cart.isEmpty || i > 1
              ? const SizedBox(width: double.infinity)
              : Padding(
                  key: const ValueKey('cart'),
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Btn('${t('cart')} · ${a.count}', icon: Ic.bag, right: money(a.sum), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartPage()))),
                ),
        ),
        Glass(
          child: Row(children: [
            item(0, Ic.home, t('home')),
            item(1, Ic.menu, t('menu')),
            Tap(
              label: 'QR',
              onTap: () => showQr(context),
              child: Container(width: 54, height: 54, margin: const EdgeInsets.symmetric(horizontal: 5), decoration: const ShapeDecoration(gradient: kNight, shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.all(Radius.circular(20)))), child: const Icon(Ic.qr, color: Colors.white, size: 25)),
            ),
            a.gameOn ? item(2, Ic.play, t('game')) : const SizedBox.shrink(),
            item(3, Ic.user, t('acc')),
          ]),
        ),
      ]),
    );
  }
}

/// Беттің төменгі жағы мәзірдің астында қалмасын
double bottomGap(BuildContext c) => MediaQuery.viewPaddingOf(c).bottom + 96 + (App.i.cart.isEmpty ? 0 : 63);
