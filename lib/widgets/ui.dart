import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../look.dart';
import '../store.dart';
import '../t.dart';

class Ic {
  static const _f = 'BerikRegular';
  static const home = IconData(0xf54f, fontFamily: _f), menu = IconData(0xf2e7, fontFamily: _f), qr = IconData(0xf029, fontFamily: _f), play = IconData(0xf890, fontFamily: _f), user = IconData(0xf007, fontFamily: _f);
  static const plus = IconData(0xf067, fontFamily: _f), minus = IconData(0xf068, fontFamily: _f), x = IconData(0xf00d, fontFamily: _f), check = IconData(0xf00c, fontFamily: _f), search = IconData(0xf002, fontFamily: _f);
  static const left = IconData(0xf053, fontFamily: _f), right = IconData(0xf054, fontFamily: _f), bag = IconData(0xf290, fontFamily: _f), gift = IconData(0xf06b, fontFamily: _f), pin = IconData(0xf3c5, fontFamily: _f), redo = IconData(0xf01e, fontFamily: _f);
  static const moto = IconData(0xf21c, fontFamily: _f), walk = IconData(0xf554, fontFamily: _f), chef = IconData(0xf86b, fontFamily: _f), send = IconData(0xf135, fontFamily: _f), flag = IconData(0xf024, fontFamily: _f), globe = IconData(0xf0ac, fontFamily: _f);
  static const pal = IconData(0xf53f, fontFamily: _f), out = IconData(0xf08b, fontFamily: _f), receipt = IconData(0xf543, fontFamily: _f), trash = IconData(0xf2ed, fontFamily: _f), pen = IconData(0xf304, fontFamily: _f), award = IconData(0xf559, fontFamily: _f), lock = IconData(0xf023, fontFamily: _f), link = IconData(0xf08e, fontFamily: _f);
}

/// Басқанда сәл кішірейетін кез келген блок
class Tap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final String? label;
  const Tap({super.key, required this.child, this.onTap, this.label});
  @override
  State<Tap> createState() => _TapState();
}

class _TapState extends State<Tap> {
  bool _d = false;
  void _s(bool v) => widget.onTap == null ? null : setState(() => _d = v);
  @override
  Widget build(BuildContext context) => Semantics(
        button: widget.onTap != null,
        label: widget.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _s(true),
          onTapUp: (_) => _s(false),
          onTapCancel: () => _s(false),
          onTap: widget.onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  widget.onTap!();
                },
          child: AnimatedScale(scale: _d ? .965 : 1, duration: const Duration(milliseconds: 140), curve: Curves.easeOut, child: widget.child),
        ),
      );
}

class Box extends StatelessWidget {
  final Widget child;
  final EdgeInsets pad;
  final Color? color;
  final double r;
  const Box({super.key, required this.child, this.pad = const EdgeInsets.all(16), this.color, this.r = 24});
  @override
  Widget build(BuildContext context) => Container(padding: pad, decoration: ShapeDecoration(color: color ?? cCard, shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(r))), child: child);
}

class Btn extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final bool busy, soft;
  final String? right;
  final IconData? icon;
  final double h;
  const Btn(this.text, {super.key, this.onTap, this.busy = false, this.soft = false, this.right, this.icon, this.h = 54});
  @override
  Widget build(BuildContext context) {
    final off = onTap == null && !busy, fg = off ? cText2 : (soft ? cRedT : Colors.white);
    return Tap(
      onTap: busy ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: h,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: ShapeDecoration(color: off ? cSoft : (soft ? cRedBg : cRed), shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(h / 2.6))),
        child: busy
            ? Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.4, color: fg)))
            : Row(mainAxisAlignment: right == null ? MainAxisAlignment.center : MainAxisAlignment.spaceBetween, children: [
                Flexible(
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (icon != null) Padding(padding: const EdgeInsets.only(right: 9), child: Icon(icon, size: 18, color: fg)),
                    Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: tx(h < 48 ? 14.5 : 16, w: FontWeight.w600, c: fg))),
                  ]),
                ),
                if (right != null) Text(right!, style: tx(16, w: FontWeight.w700, c: fg)),
              ]),
      ),
    );
  }
}

/// − 2 +
class Qty extends StatelessWidget {
  final int n;
  final ValueChanged<int> on;
  final double s;
  const Qty(this.n, this.on, {super.key, this.s = 38});
  @override
  Widget build(BuildContext context) {
    Widget b(IconData i, int d, String l) => Tap(label: l, onTap: () => on(d), child: SizedBox(width: s, height: s, child: Icon(i, size: s * .38, color: cRedT)));
    return Container(
      decoration: ShapeDecoration(color: cRedBg, shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(s / 2.4))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        b(Ic.minus, -1, '−1'),
        SizedBox(width: s * .62, child: AnimatedSwitcher(duration: const Duration(milliseconds: 180), transitionBuilder: (c, a) => ScaleTransition(scale: a, child: FadeTransition(opacity: a, child: c)), child: Text('$n', key: ValueKey(n), textAlign: TextAlign.center, style: tx(15.5, w: FontWeight.w700, c: cRedT)))),
        b(Ic.plus, 1, '+1'),
      ]),
    );
  }
}

/// Тағам суреті: өз фотосы, болмаса сол түрдің салынған суреті (tools/art.js)
class DishPic extends StatelessWidget {
  final String img, name, cat;
  final int id;
  final double pad;
  const DishPic({super.key, required this.img, required this.name, required this.cat, required this.id, this.pad = 8});
  DishPic.of(Dish d, {super.key, this.pad = 8})
      : img = d.img,
        name = d.ru,
        cat = d.catRu,
        id = d.id;

  static String art(String name, String cat, int id) {
    final n = name.toLowerCase(), c = cat.toLowerCase();
    bool h(String re) => RegExp(re).hasMatch(n);
    if (h('кола|фанта|спрайт|сок|чай|вода|пепси')) return 'cola';
    if (h('соев')) return 'sauce_soy';
    if (h('соус')) return 'sauce_white';
    if (h('фри')) return 'fries';
    if (h('наггет')) return 'nuggets';
    if (h('крыл')) return 'wings';
    if (c.contains('пицц') || h('пицц')) return h('пепер|пеппер|чили') ? 'pizza0' : h('маргар|сыр') ? 'pizza1' : h('гриб|айсберг') ? 'pizza2' : 'pizza3';
    if (c.contains('ролл') || c.contains('суши')) {
      if (h('запеч')) return 'roll5';
      if (h('филад|сяке|лосос|аляск|альяск')) return 'roll1';
      if (h('калиф')) return 'roll0';
      if (h('т[еэ]мпур|краб')) return 'roll4';
      if (h('каппа')) return 'roll8';
      if (h('цезар|фреш')) return 'roll2';
      return 'roll${id % 10}';
    }
    return 'set${id % 10}';
  }

  @override
  Widget build(BuildContext context) {
    final a = Padding(padding: EdgeInsets.all(pad), child: Image.asset('assets/food/${art(name, cat, id)}.webp', fit: BoxFit.contain));
    if (img == '') return a;
    return Image.network(img, fit: BoxFit.cover, width: double.infinity, height: double.infinity, errorBuilder: (_, __, ___) => a, frameBuilder: (_, c, f, s) => AnimatedOpacity(opacity: f == null && !s ? 0 : 1, duration: const Duration(milliseconds: 300), child: c));
  }
}

class H extends StatelessWidget {
  final String text;
  final Widget? right;
  const H(this.text, {super.key, this.right});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(20, 28, 20, 12), child: Row(children: [Expanded(child: Text(text, style: tx(20, w: FontWeight.w700, h: 1.2))), ?right]));
}

class Field extends StatefulWidget {
  final TextEditingController c;
  final String label;
  final String? hint;
  final TextInputType? type;
  final List<TextInputFormatter>? fmt;
  final bool secret, auto;
  final ValueChanged<String>? on;
  final Iterable<String>? fill;
  const Field(this.c, this.label, {super.key, this.hint, this.type, this.fmt, this.secret = false, this.auto = false, this.on, this.fill});
  @override
  State<Field> createState() => _FieldState();
}

class _FieldState extends State<Field> {
  late final _f = FocusNode()..addListener(() => setState(() {}));
  @override
  void dispose() {
    _f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: ShapeDecoration(color: cSoft, shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(17), side: BorderSide(color: _f.hasFocus ? cRedT : cSoft, width: 1.6))),
        child: TextField(
          controller: widget.c,
          focusNode: _f,
          keyboardType: widget.type,
          inputFormatters: widget.fmt,
          obscureText: widget.secret,
          autofocus: widget.auto,
          onChanged: widget.on,
          autofillHints: widget.fill,
          scrollPadding: const EdgeInsets.all(90),
          style: tx(16.5),
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
            labelStyle: tx(16, c: cText2),
            floatingLabelStyle: tx(16, c: cText2),
            hintStyle: tx(16, c: cText2),
            contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 9),
            border: InputBorder.none,
          ),
        ),
      );
}

/// 8 (700) 000-00-00
class PhoneFmt extends TextInputFormatter {
  static String digits(String s) {
    var d = s.replaceAll(RegExp(r'\D'), '');
    if (d.startsWith('8') || (d.startsWith('7') && d.length > 10)) d = d.substring(1);
    return d.length > 10 ? d.substring(0, 10) : d;
  }

  static String show(String p) {
    final d = digits(p), b = StringBuffer('8 (');
    for (var i = 0; i < d.length; i++) {
      b.write(d[i]);
      if (i == 2) b.write(') ');
      if (i == 5 || i == 7) b.write('-');
    }
    return d == '' ? '' : '$b'.replaceAll(RegExp(r'[)\s-]+$'), '');
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue a, TextEditingValue b) {
    final s = b.text == '8' && a.text.isEmpty ? '8 (' : (RegExp(r'^\D*8?\D*$').hasMatch(b.text) ? '' : show(b.text));
    return TextEditingValue(text: s, selection: TextSelection.collapsed(offset: s.length));
  }
}

class Seg extends StatelessWidget {
  final Map<String, String> items;
  final String v;
  final ValueChanged<String> on;
  const Seg(this.items, this.v, this.on, {super.key});
  @override
  Widget build(BuildContext context) {
    final keys = items.keys.toList(), i = keys.indexOf(v);
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: ShapeDecoration(color: cSoft, shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(18))),
      child: Stack(children: [
        AnimatedAlign(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          alignment: Alignment(keys.length < 2 ? 0 : -1 + 2 * i / (keys.length - 1), 0),
          child: FractionallySizedBox(widthFactor: 1 / keys.length, heightFactor: 1, child: DecoratedBox(decoration: ShapeDecoration(color: cCard, shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(14))))),
        ),
        Row(children: [
          for (final k in keys)
            Expanded(child: Semantics(selected: k == v, button: true, child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () { HapticFeedback.selectionClick(); on(k); }, child: Center(child: Text(items[k]!, maxLines: 1, style: tx(14.5, w: k == v ? FontWeight.w600 : FontWeight.w500, c: k == v ? cInk : cText2)))))),
        ]),
      ]),
    );
  }
}

Future<T?> sheet<T>(BuildContext context, Widget Function(BuildContext) b, {bool full = false}) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x99180409),
      sheetAnimationStyle: const AnimationStyle(duration: Duration(milliseconds: 340), reverseDuration: Duration(milliseconds: 240)),
      builder: (c) => ListenableBuilder(
        listenable: App.i,
        builder: (c, _) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
          child: Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(c).height * .92),
            clipBehavior: Clip.antiAlias,
            decoration: ShapeDecoration(color: cBg, shape: const RoundedSuperellipseBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(34)))),
            child: Column(mainAxisSize: full ? MainAxisSize.max : MainAxisSize.min, children: [
              Container(width: 38, height: 5, margin: const EdgeInsets.only(top: 9, bottom: 5), decoration: BoxDecoration(color: cLine, borderRadius: BorderRadius.circular(9))),
              Flexible(child: SafeArea(top: false, child: b(c))),
            ]),
          ),
        ),
      ),
    );

Future<bool> ask(BuildContext context, String text, String yes) async =>
    await sheet<bool>(
        context,
        (c) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(text, textAlign: TextAlign.center, style: tx(18, w: FontWeight.w600)),
                const SizedBox(height: 20),
                Row(children: [Expanded(child: Btn(t('cancel'), soft: true, onTap: () => Navigator.pop(c, false))), const SizedBox(width: 10), Expanded(child: Btn(yes, onTap: () => Navigator.pop(c, true)))]),
              ]),
            )) ??
    false;

/// Үстінен түсетін қысқа хабар
void toast(BuildContext context, String text, {IconData? icon}) {
  final o = Overlay.of(context, rootOverlay: true);
  late OverlayEntry e;
  e = OverlayEntry(builder: (_) => _Toast(text, icon, () => e.remove()));
  o.insert(e);
}

class _Toast extends StatefulWidget {
  final String text;
  final IconData? icon;
  final VoidCallback done;
  const _Toast(this.text, this.icon, this.done);
  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 320));
  @override
  void initState() {
    super.initState();
    _a.forward();
    Future.delayed(const Duration(milliseconds: 2800), () async {
      if (mounted) await _a.reverse();
      widget.done();
    });
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned(
        top: MediaQuery.viewPaddingOf(context).top + 8,
        left: 16,
        right: 16,
        child: IgnorePointer(
          child: FadeTransition(
            opacity: _a,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, -.5), end: Offset.zero).animate(CurvedAnimation(parent: _a, curve: Curves.easeOutCubic)),
              child: Material(
                type: MaterialType.transparency,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: ShapeDecoration(color: const Color(0xFF2D131A), shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(22))),
                  child: Row(children: [if (widget.icon != null) Padding(padding: const EdgeInsets.only(right: 11), child: Icon(widget.icon, size: 19, color: const Color(0xFFFFA36B))), Expanded(child: Text(widget.text, style: tx(15, c: Colors.white)))]),
                ),
              ),
            ),
          ),
        ),
      );
}

String errText(Object e) {
  if (e is! ApiError) return t('e_server');
  if (e.msg != '') return e.msg;
  return switch (e.code) { 'net' => t('e_net'), 'limit' => t('e_limit'), 'auth' => t('e_auth'), 'phone' => t('fill_phone'), 'expired' => t('e_expired'), 'wait' => t('e_wait'), 'send' => t('e_send'), 'no_code' => t('e_no_code'), _ => t('e_server') };
}

class Glass extends StatelessWidget {
  final Widget child;
  final double r;
  const Glass({super.key, required this.child, this.r = 32});
  @override
  Widget build(BuildContext context) => ClipRSuperellipse(
        borderRadius: BorderRadius.circular(r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: DecoratedBox(
            decoration: ShapeDecoration(color: cCard.withValues(alpha: Look.i.dark ? .74 : .8), shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(r), side: BorderSide(color: Colors.white.withValues(alpha: Look.i.dark ? .09 : .7)))),
            child: child,
          ),
        ),
      );
}

/// Ұпай белгісі: кішкентай ролл
class Coin extends StatelessWidget {
  final double s;
  const Coin([this.s = 20, Key? key]) : super(key: key);
  @override
  Widget build(BuildContext context) => Image.asset('assets/food/one0.webp', width: s, height: s);
}

class Wordmark extends StatelessWidget {
  final double s;
  const Wordmark(this.s, {super.key});
  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Nevada Sushi',
        excludeSemantics: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
          Text('NEVADA', style: TextStyle(fontFamily: 'Unbounded', fontVariations: const [FontVariation('wght', 800)], fontSize: s, height: 1, color: Colors.white)),
          SizedBox(height: s * .24),
          Padding(padding: EdgeInsets.only(left: s * .3), child: Text('SUSHI', style: TextStyle(fontFamily: 'Unbounded', fontVariations: const [FontVariation('wght', 250)], fontSize: s * .62, height: 1, letterSpacing: s * .3, color: Colors.white))),
        ]),
      );
}
