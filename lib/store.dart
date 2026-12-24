import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Мекеме Berik базасында: company.id = 9 (Nevada). Мәзір, баға, тапсырыс, ұпай — бәрі тікелей сол базадан (berik_my: api/index.php)
const kCompany = '9';
const kApi = String.fromEnvironment('API_URL', defaultValue: 'https://myb.gprog.kz/api/');

class ApiError implements Exception {
  final String code, msg;
  ApiError(this.code, [this.msg = '']);
}

class Dish {
  final int id, price, cat;
  final String kz, ru, desc, img, catRu;
  final bool stop;
  Dish(Map j, this.cat, this.catRu)
      : id = j['id'],
        price = j['price'],
        kz = j['name'],
        ru = j['ru'] ?? j['name'],
        desc = j['desc'] ?? '',
        img = j['img'] ?? '',
        stop = j['stop'] == 1;
  String get name => App.i.lang == 'kz' ? kz : ru;
}

class Cat {
  final int id;
  final String kz, ru;
  final List<Dish> items;
  Cat(Map j)
      : id = j['id'],
        kz = j['name'],
        ru = j['ru'],
        items = [for (final i in j['items']) Dish(i, j['id'], j['ru'])];
  String get name => App.i.lang == 'kz' ? kz : ru;
}

class App extends ChangeNotifier {
  App._();
  static final i = App._();

  late SharedPreferences _p;
  String lang = 'kz', token = '';
  Map? data; // мәзір сұрауының жауабы
  List<Cat> cats = [];
  Map<int, Dish> dishes = {};
  Map<int, int> cart = {};
  int reward = 0; // осы тапсырысқа салынатын сыйлық
  Map? me, gift, cb, game;
  List orders = [];
  List<Map> guest = []; // кірмей берілген тапсырыстар: осы телефонда ғана
  String guestName = '', guestPhone = '';
  String? error;
  Timer? _poll;

  bool get signed => token != '';
  bool get gameOn => data?['game'] != null;

  Future<void> load(SharedPreferences p) async {
    _p = p;
    lang = p.getString('lang') ?? switch (PlatformDispatcher.instance.locale.languageCode) { 'ru' => 'ru', 'en' => 'en', _ => 'kz' };
    token = p.getString('token') ?? '';
    guestName = p.getString('g_name') ?? '';
    guestPhone = p.getString('g_phone') ?? '';
    try {
      guest = [for (final g in jsonDecode(p.getString('guest') ?? '[]')) g as Map];
      final m = p.getString('menu');
      if (m != null) _menu(jsonDecode(m)); // соңғы мәзір бірден шығады, жаңасы артынан келеді
      (jsonDecode(p.getString('cart') ?? '{}') as Map).forEach((k, v) => cart[int.parse(k)] = v);
      _trim();
    } catch (_) {
      await p.remove('menu');
    }
    unawaited(refresh());
  }

  Future<Map> call(String a, {Map? post, Map<String, String> q = const {}}) async {
    final u = Uri.parse(kApi).replace(queryParameters: {'a': a, 'c': kCompany, ...q});
    final h = {'Content-Type': 'application/json', if (signed) ...{'Authorization': 'Bearer $token', 'X-Token': token}};
    http.Response r;
    try {
      r = await (post == null ? http.get(u, headers: h) : http.post(u, headers: h, body: jsonEncode(post))).timeout(const Duration(seconds: 25));
    } catch (_) {
      throw ApiError('net');
    }
    Map j;
    try {
      j = jsonDecode(utf8.decode(r.bodyBytes));
    } catch (_) {
      throw ApiError('server');
    }
    if (j['ok'] != true) {
      if (j['error'] == 'auth' && signed) logout();
      throw ApiError('${j['error']}', '${j['msg'] ?? ''}');
    }
    return j;
  }

  Future<void> refresh() async {
    try {
      final j = await call('menu');
      _menu(j);
      _trim();
      error = null;
      await _p.setString('menu', jsonEncode(j));
    } on ApiError catch (e) {
      error = e.code;
    }
    notifyListeners();
    await refreshMe();
  }

  void _menu(Map j) {
    data = j;
    cats = [for (final c in j['cats']) Cat(c)];
    dishes = {for (final c in cats) for (final d in c.items) d.id: d};
  }

  void _trim() => cart.removeWhere((id, q) => dishes[id] == null || dishes[id]!.stop);

  Future<void> refreshMe() async {
    if (!signed) return _refreshGuest();
    try {
      _me(await call('me'));
    } on ApiError catch (_) {}
  }

  Future<void> _refreshGuest() async {
    var ch = false;
    for (final g in guest.where((o) => open(o))) {
      try {
        final j = await call('order', q: {'id': '${g['id']}', 'key': g['key']});
        guest[guest.indexOf(g)] = j['order'];
        ch = true;
      } on ApiError catch (_) {}
      if (ch) break;
    }
    if (ch) {
      await _p.setString('guest', jsonEncode(guest));
      notifyListeners();
    }
    _plan();
  }

  void _me(Map j) {
    me = j['me'];
    gift = j['gift'];
    cb = j['cb'];
    game = j['game'];
    orders = j['orders'];
    if (reward != 0 && !myGifts.any((r) => r['id'] == reward)) reward = 0;
    notifyListeners();
    _plan();
  }

  List get myGifts => game?['mine'] ?? [];

  static bool refused(Map o) => const [5, 6, 10].contains(o['status']);
  static bool open(Map o) => o['status'] != 4 && !refused(o) && DateTime.now().difference(DateTime.parse(o['dt'])).inHours < 12;

  List get allOrders => signed ? orders : guest;
  Map? get active => allOrders.cast<Map?>().firstWhere((o) => open(o!), orElse: () => null);

  /// Ашық тапсырыс болса, күйі әр 20 секундта жаңарады
  void _plan() {
    _poll?.cancel();
    if (active != null) _poll = Timer(const Duration(seconds: 20), refreshMe);
  }

  void setGame(Map g) {
    game = g;
    notifyListeners();
  }

  Future<void> signIn(Map j) async {
    token = j['token'];
    me = j['me'];
    await _p.setString('token', token);
    notifyListeners();
    await refreshMe();
  }

  void logout() {
    token = '';
    me = gift = cb = game = null;
    orders = [];
    reward = 0;
    _p.remove('token');
    notifyListeners();
  }

  Future<void> saveMe(Map post) async => _me(await call('me', post: post));

  void setLang(String l) {
    lang = l;
    _p.setString('lang', l);
    notifyListeners();
  }

  int get count => cart.values.fold(0, (a, b) => a + b);
  int get sum => cart.entries.fold(0, (a, e) => a + dishes[e.key]!.price * e.value);

  void add(int id, [int n = 1]) {
    final q = ((cart[id] ?? 0) + n).clamp(0, 99);
    q == 0 ? cart.remove(id) : cart[id] = q;
    _saveCart();
  }

  void clear() {
    cart.clear();
    reward = 0;
    _saveCart();
  }

  void setReward(int id) {
    reward = id;
    notifyListeners();
  }

  void _saveCart() {
    _p.setString('cart', jsonEncode({for (final e in cart.entries) '${e.key}': e.value}));
    notifyListeners();
  }

  /// Бұрынғы тапсырысты себетке салу. Бәрі мәзірде болса true
  bool again(Map o) {
    var all = true;
    for (final i in o['items']) {
      final d = dishes[i['id']];
      if (i['price'] == 0) continue; // сыйлық
      d == null || d.stop ? all = false : cart[d.id] = i['q'];
    }
    _saveCart();
    return all;
  }

  /// Жаңа тапсырыс: {order} не Kaspi төлемі керек болса {draft, key}
  Future<Map> send(Map post) async {
    if (!signed) {
      guestName = post['name'];
      guestPhone = post['phone'];
      await _p.setString('g_name', guestName);
      await _p.setString('g_phone', guestPhone);
    }
    final j = await call('order', post: post);
    if (j['order'] != null) await placed(j['order']);
    return j;
  }

  Future<void> placed(Map o) async {
    clear();
    if (!signed) {
      guest = [o, ...guest].take(20).toList();
      await _p.setString('guest', jsonEncode(guest));
    }
    unawaited(refreshMe());
  }

  int earn(int food) {
    if (!gameOn) return 0;
    final x = (game?['level']?['x'] as num? ?? 1).toDouble();
    return (food / (data!['game']['per'] as int) * x).floor();
  }
}
