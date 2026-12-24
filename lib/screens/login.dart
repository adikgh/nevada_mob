import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../look.dart';
import '../store.dart';
import '../t.dart';
import '../widgets/scene.dart';
import '../widgets/ui.dart';

Future<void> openLogin(BuildContext context) => Navigator.of(context, rootNavigator: true).push(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const LoginPage()));

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phone = TextEditingController(text: PhoneFmt.show(App.i.guestPhone)), _code = TextEditingController(), _pass = TextEditingController(), _name = TextEditingController();
  late bool _byPass = App.i.data?['code'] != true;
  int _step = 0, _wait = 0; // 0 телефон, 1 код, 2 аты
  String _ticket = '';
  String? _err;
  bool _busy = false;
  Timer? _t;

  @override
  void dispose() {
    _t?.cancel();
    for (final c in [_phone, _code, _pass, _name]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _run(Future<void> Function() f) async {
    if (_busy) return;
    setState(() { _busy = true; _err = null; });
    try {
      await f();
    } catch (e) {
      _err = e is ApiError && e.code == 'wrong' ? t(_byPass ? 'e_wrongp' : 'e_wrong') : errText(e);
      if (_step == 1) _code.clear();
    }
    if (mounted) setState(() => _busy = false);
  }

  bool get _ok => PhoneFmt.digits(_phone.text).length == 10 && PhoneFmt.digits(_phone.text).startsWith('7');

  void _go() {
    if (_step < 2 && !_ok) return setState(() => _err = t('fill_phone'));
    switch (_step) {
      case 0 when _byPass:
        _run(() async => _in(await App.i.call('login', post: {'phone': PhoneFmt.digits(_phone.text), 'password': _pass.text})));
      case 0:
        _run(_send);
      case 1:
        _run(() async => _in(await App.i.call('verify', post: {'phone': PhoneFmt.digits(_phone.text), 'ticket': _ticket, 'code': _code.text})));
      default:
        if (_name.text.trim() == '') return;
        _run(() async {
          await App.i.saveMe({'name': _name.text.trim()});
          if (mounted) Navigator.pop(context);
        });
    }
  }

  Future<void> _send() async {
    final j = await App.i.call('code', post: {'phone': PhoneFmt.digits(_phone.text)});
    _ticket = j['ticket'];
    _step = 1;
    _code.clear();
    _wait = 60;
    _t?.cancel();
    _t = Timer.periodic(const Duration(seconds: 1), (x) {
      if (!mounted || --_wait <= 0) x.cancel();
      if (mounted) setState(() {});
    });
  }

  Future<void> _in(Map j) async {
    TextInput.finishAutofillContext();
    await App.i.signIn(j);
    if ('${App.i.me?['name'] ?? ''}' == '') {
      _step = 2;
    } else if (mounted) {
      HapticFeedback.mediumImpact();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final kb = MediaQuery.viewInsetsOf(context).bottom, top = MediaQuery.viewPaddingOf(context).top;
    final code = App.i.data?['code'] == true;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(fit: StackFit.expand, children: [
          const Scene(sun: .5),
          Positioned(top: top + 6, left: 8, child: Tap(label: t('close'), onTap: () => Navigator.pop(context), child: const SizedBox(width: 46, height: 46, child: Icon(Ic.x, size: 20, color: Colors.white)))),
          AnimatedPositioned(duration: const Duration(milliseconds: 260), curve: Curves.easeOut, top: top + (kb > 0 ? 20 : 120), left: 0, right: 0, child: const Center(child: Wordmark(34))),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(22, 26, 22, 18 + (kb > 0 ? kb : MediaQuery.viewPaddingOf(context).bottom)),
              decoration: ShapeDecoration(color: cBg, shape: const RoundedSuperellipseBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(36)))),
              child: AnimatedSize(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: AutofillGroup(
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(t(_step == 0 ? 'login_t' : _step == 1 ? 'code_t' : 'name_t'), style: tx(24, w: FontWeight.w800, h: 1.15)),
                    if (_step < 2) ...[const SizedBox(height: 6), Text(_step == 1 ? t('code_s', {'p': _phone.text}) : t(_byPass ? 'login_p' : 'login_s'), style: tx(15, c: cText2))],
                    const SizedBox(height: 18),
                    if (_step == 0) Field(_phone, t('phone'), hint: '8 (700) 000-00-00', type: TextInputType.phone, fmt: [PhoneFmt()], fill: const [AutofillHints.telephoneNumberNational], on: (_) => setState(() => _err = null)),
                    if (_step == 0 && _byPass) ...[const SizedBox(height: 10), Field(_pass, t('password'), secret: true, fill: const [AutofillHints.password])],
                    if (_step == 1) _CodeField(_code, () => setState(() {}), _go),
                    if (_step == 2) Field(_name, t('name'), auto: true, fill: const [AutofillHints.givenName], on: (_) => setState(() {})),
                    if (_err != null) Padding(padding: const EdgeInsets.only(top: 11), child: Text(_err!, style: tx(14.5, w: FontWeight.w600, c: cRedT))),
                    const SizedBox(height: 16),
                    Btn(t(_step == 2 ? 'save' : _step == 1 || _byPass ? 'signin' : 'get_code'), busy: _busy, onTap: _go),
                    if (_step == 0 && code) Tap(onTap: () => setState(() { _byPass = !_byPass; _err = null; }), child: Padding(padding: const EdgeInsets.fromLTRB(8, 17, 8, 5), child: Text(t(_byPass ? 'by_code' : 'by_pass'), textAlign: TextAlign.center, style: tx(15, w: FontWeight.w600, c: cRedT)))),
                    if (_step == 1) Tap(onTap: _wait > 0 ? null : () => _run(_send), child: Padding(padding: const EdgeInsets.fromLTRB(8, 17, 8, 5), child: Text(_wait > 0 ? '${t('resend')} · $_wait' : t('resend'), textAlign: TextAlign.center, style: tx(15, w: FontWeight.w600, c: _wait > 0 ? cText2 : cRedT)))),
                  ]),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Төрт ұяшық, астында бір көрінбейтін өріс
class _CodeField extends StatelessWidget {
  final TextEditingController c;
  final VoidCallback ch, done;
  const _CodeField(this.c, this.ch, this.done);
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 66,
        child: Stack(children: [
          Row(children: [
            for (var i = 0; i < 4; i++)
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  height: 66,
                  margin: EdgeInsets.only(right: i < 3 ? 10 : 0),
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(color: cSoft, shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: i == c.text.length ? cRedT : cSoft, width: 1.8))),
                  child: Text(i < c.text.length ? c.text[i] : '', style: tx(27, w: FontWeight.w700)),
                ),
              ),
          ]),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: c,
                autofocus: true,
                showCursor: false,
                enableInteractiveSelection: false,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                onChanged: (v) {
                  ch();
                  if (v.length == 4) done();
                },
              ),
            ),
          ),
        ]),
      );
}
