import 'package:flutter/material.dart';

import '../look.dart';
import '../store.dart';
import '../t.dart';
import '../widgets/ui.dart';
import 'dish.dart';
import 'shell.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});
  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final _sc = ScrollController(), _chips = ScrollController(), _q = TextEditingController();
  int _on = 0;
  bool _jump = false;
  static const _head = 52.0, _gap = 11.0;

  double get _cw => (MediaQuery.sizeOf(context).width - 32 - _gap) / 2;
  double get _ch => _cw * .74 + 92;
  double _secH(Cat c) => _head + ((c.items.length + 1) ~/ 2) * (_ch + _gap);

  @override
  void initState() {
    super.initState();
    _sc.addListener(_track);
    Shell.cat.addListener(_open);
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  @override
  void dispose() {
    Shell.cat.removeListener(_open);
    _sc.dispose();
    _chips.dispose();
    _q.dispose();
    super.dispose();
  }

  void _open() {
    if (Shell.cat.value == 0 || !mounted) return;
    final i = App.i.cats.indexWhere((c) => c.id == Shell.cat.value);
    Shell.cat.value = 0;
    if (i < 0) return;
    _q.clear();
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) => _to(i, now: true));
  }

  double _top(int i) => App.i.cats.take(i).fold(0.0, (a, c) => a + _secH(c));

  Future<void> _to(int i, {bool now = false}) async {
    if (!_sc.hasClients) return;
    _set(i);
    final y = _top(i).clamp(0.0, _sc.position.maxScrollExtent);
    if (now) return _sc.jumpTo(y);
    _jump = true;
    await _sc.animateTo(y, duration: const Duration(milliseconds: 420), curve: Curves.easeInOutCubic);
    _jump = false;
  }

  void _track() {
    if (_jump) return;
    var i = 0;
    while (i < App.i.cats.length - 1 && _top(i + 1) <= _sc.offset + 60) {
      i++;
    }
    if (i != _on) _set(i);
  }

  final _keys = <int, GlobalKey>{};
  void _set(int i) {
    setState(() => _on = i);
    final c = _keys[i]?.currentContext;
    if (c != null) Scrollable.ensureVisible(c, alignment: .5, duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final a = App.i, s = _q.text.trim().toLowerCase();
    final found = s == '' ? <Dish>[] : a.dishes.values.where((d) => '${d.kz} ${d.ru} ${d.desc}'.toLowerCase().contains(s)).toList();
    final grid = SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: _gap, crossAxisSpacing: _gap, mainAxisExtent: _ch);
    return Column(children: [
      SizedBox(height: MediaQuery.viewPaddingOf(context).top + 10),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: TextField(
          controller: _q,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          style: tx(16),
          decoration: InputDecoration(
            hintText: t('search'),
            hintStyle: tx(16, c: cText2),
            prefixIcon: Icon(Ic.search, size: 18, color: cText2),
            suffixIcon: s == '' ? null : Tap(label: t('clear'), onTap: () => setState(_q.clear), child: Icon(Ic.x, size: 17, color: cText2)),
            filled: true,
            fillColor: cCard,
            contentPadding: EdgeInsets.zero,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
          ),
        ),
      ),
      if (s == '')
        SizedBox(
          height: 58,
          child: SingleChildScrollView(
            controller: _chips,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(children: [
              for (final (i, c) in a.cats.indexed)
                Padding(
                  key: _keys[i] ??= GlobalKey(),
                  padding: const EdgeInsets.only(right: 7),
                  child: Tap(
                    onTap: () => _to(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      height: 38,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      decoration: ShapeDecoration(color: i == _on ? cRed : cCard, shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(15))),
                      child: Text(c.name, style: tx(14, w: FontWeight.w600, c: i == _on ? Colors.white : cInk)),
                    ),
                  ),
                ),
            ]),
          ),
        )
      else
        const SizedBox(height: 12),
      Expanded(
        child: s != '' && found.isEmpty
            ? Center(child: Padding(padding: const EdgeInsets.only(bottom: 130), child: Column(mainAxisSize: MainAxisSize.min, children: [Opacity(opacity: .5, child: Image.asset('assets/food/one3.webp', width: 96)), const SizedBox(height: 14), Text(t('nothing'), style: tx(16, c: cText2))])))
            : CustomScrollView(
                controller: _sc,
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  if (s != '')
                    SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 16), sliver: SliverGrid.builder(gridDelegate: grid, itemCount: found.length, itemBuilder: (_, i) => DishCard(found[i])))
                  else
                    for (final c in a.cats) ...[
                      SliverToBoxAdapter(child: Container(height: _head, alignment: Alignment.centerLeft, padding: const EdgeInsets.symmetric(horizontal: 20), child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: tx(20, w: FontWeight.w700)))),
                      SliverPadding(padding: const EdgeInsets.fromLTRB(16, 0, 16, _gap), sliver: SliverGrid.builder(gridDelegate: grid, itemCount: c.items.length, itemBuilder: (_, i) => DishCard(c.items[i]))),
                    ],
                  SliverToBoxAdapter(child: SizedBox(height: bottomGap(context))),
                ],
              ),
      ),
    ]);
  }
}
