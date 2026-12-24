import 'package:flutter/material.dart';
import 'package:qr/qr.dart';

import '../look.dart';
import '../store.dart';
import '../t.dart';
import '../widgets/scene.dart';
import '../widgets/ui.dart';
import 'home.dart';
import 'login.dart';

/// Касса сканері оқитын QR: ішінде клиенттің телефоны (8XXXXXXXXXX), касса клиентті сонымен табады
Future<void> showQr(BuildContext context) => sheet(context, (c) {
      final a = App.i, d = PhoneFmt.digits('${a.me?['phone'] ?? ''}');
      if (!a.signed || d.length != 10) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 14),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Image.asset('assets/food/one0.webp', width: 104),
            const SizedBox(height: 14),
            Text(t('qr_login'), textAlign: TextAlign.center, style: tx(18, w: FontWeight.w600)),
            const SizedBox(height: 20),
            Btn(t('signin'), onTap: () { Navigator.pop(c); openLogin(context); }),
          ]),
        );
      }
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ClipRSuperellipse(
            borderRadius: BorderRadius.circular(32),
            child: SizedBox(
              height: 402,
              child: Stack(fit: StackFit.expand, children: [
                const Scene(sun: .5),
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Wordmark(20),
                  const SizedBox(height: 20),
                  Container(
                    width: 256,
                    height: 256,
                    padding: const EdgeInsets.all(31),
                    decoration: ShapeDecoration(color: Colors.white, shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(30))),
                    child: Semantics(label: t('qr_title'), child: CustomPaint(painter: QrPaint('8$d'))),
                  ),
                  const SizedBox(height: 18),
                  Text(PhoneFmt.show(d), style: tx(20, w: FontWeight.w700, c: Colors.white, ls: .3)),
                ]),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(t('qr_text'), textAlign: TextAlign.center, style: tx(15, c: cText2))),
          if (a.game != null) ...[const SizedBox(height: 14), Box(child: LevelRow(a.game!))],
        ]),
      );
    });

class QrPaint extends CustomPainter {
  final String data;
  late final _q = QrImage(QrCode(payload: QrPayload.fromString(data), errorCorrectLevel: QrErrorCorrectLevel.medium));
  QrPaint(this.data);
  @override
  void paint(Canvas c, Size s) {
    final n = _q.moduleCount, m = s.width / n, p = Paint()..color = const Color(0xFF24060D);
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        // .4: көрші шаршылардың арасында сызық қалмасын
        if (_q.isDark(y, x)) c.drawRect(Rect.fromLTWH(x * m, y * m, m + .4, m + .4), p);
      }
    }
  }

  @override
  bool shouldRepaint(QrPaint o) => o.data != data;
}
