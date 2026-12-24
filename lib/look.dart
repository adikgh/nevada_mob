import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Тақырып: auto (телефондікі), light, dark. Ауысқанда түстер біртіндеп өтеді.
class Look extends ChangeNotifier with WidgetsBindingObserver {
  Look._();
  static final i = Look._();

  String mode = 'auto';
  double k = 0, _from = 0;
  bool _dark = false;
  bool get dark => _dark;
  late final Ticker _ticker = Ticker(_step);

  bool get _want => mode == 'auto' ? WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark : mode == 'dark';

  void load(SharedPreferences p) {
    mode = p.getString('theme') ?? 'auto';
    WidgetsBinding.instance.addObserver(this);
    _dark = _want;
    k = _dark ? 1 : 0;
  }

  Future<void> set(String m) async {
    mode = m;
    notifyListeners();
    _apply();
    await (await SharedPreferences.getInstance()).setString('theme', m);
  }

  @override
  void didChangePlatformBrightness() => _apply();

  void _apply() {
    if (_dark == _want) return;
    _dark = _want;
    _from = k;
    _ticker.stop();
    if (WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations) return _paint(_dark ? 1 : 0);
    _ticker.start();
  }

  void _step(Duration t) {
    final x = (t.inMilliseconds / 420).clamp(0.0, 1.0);
    if (x == 1) _ticker.stop();
    _paint(_from + ((_dark ? 1 : 0) - _from) * Curves.easeInOut.transform(x));
  }

  void _paint(double v) {
    k = v;
    notifyListeners();
    void again(Element e) {
      e.markNeedsBuild();
      e.visitChildren(again);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(again);
  }
}

Color _c(int light, int dark) => Color.lerp(Color(light), Color(dark), Look.i.k)!;

Color get cBg => _c(0xFFF5F3F4, 0xFF150C0F);
Color get cCard => _c(0xFFFFFFFF, 0xFF22151A);
Color get cSoft => _c(0xFFECE7E9, 0xFF301F25);
Color get cInk => _c(0xFF24121A, 0xFFF6ECEE);
Color get cText2 => _c(0xFF6A5660, 0xFFC2AEB5);
Color get cLine => _c(0xFFE5DEE1, 0xFF38252C);

/// Невада күрең қызылы: толтыру (үстінде ақ жазу) және жазу түсі
Color get cRed => _c(0xFF9B0A1B, 0xFFB81D31);
Color get cRedT => _c(0xFF9B0A1B, 0xFFFF8794);
Color get cRedBg => _c(0xFFF8E6E9, 0xFF42161F);

/// Уылдырық қызғылт сарысы: ұпай мен ойын
const cRoe = Color(0xFFF26A21);
Color get cRoeT => _c(0xFFB8430A, 0xFFFFA36B);
Color get cRoeBg => _c(0xFFFDEADF, 0xFF43230F);
Color get cGreen => _c(0xFF2F7D3B, 0xFF86CF8C);

const kNight = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFA50F22), Color(0xFF5E0613), Color(0xFF35030B)], stops: [0, .62, 1]);

ThemeData theme() {
  final b = Look.i.dark ? Brightness.dark : Brightness.light;
  return ThemeData(
    brightness: b,
    fontFamily: 'Onest',
    scaffoldBackgroundColor: cBg,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF9B0A1B), brightness: b, primary: cRed, surface: cBg),
    textSelectionTheme: TextSelectionThemeData(cursorColor: cRedT, selectionHandleColor: cRed),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {TargetPlatform.iOS: CupertinoPageTransitionsBuilder(), TargetPlatform.android: CupertinoPageTransitionsBuilder(), TargetPlatform.linux: CupertinoPageTransitionsBuilder()}),
  );
}

TextStyle tx(double size, {FontWeight w = FontWeight.w500, Color? c, double h = 1.3, double ls = 0}) => TextStyle(fontSize: size, fontWeight: w, fontVariations: [FontVariation('wght', w.value.toDouble())], color: c ?? cInk, height: h, letterSpacing: ls, fontFeatures: const [FontFeature.tabularFigures()]);
