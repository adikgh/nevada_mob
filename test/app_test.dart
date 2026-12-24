import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nevada/store.dart';
import 'package:nevada/t.dart';
import 'package:nevada/widgets/ui.dart';

void main() {
  test('телефон форматы', () {
    expect(PhoneFmt.show('7000000000'), '8 (700) 000-00-00');
    expect(PhoneFmt.digits('+7 700 000 00 00'), '7000000000');
    expect(PhoneFmt.digits('8 (700) 000-00-00'), '7000000000');
    expect(PhoneFmt.show('700'), '8 (700');
    expect(PhoneFmt.show(''), '');
  });

  test('сан мен жалғау', () {
    App.i.lang = 'ru';
    expect([1, 2, 5, 11, 21, 112].map(pts), ['1 балл', '2 балла', '5 баллов', '11 баллов', '21 балл', '112 баллов']);
    App.i.lang = 'kz';
    expect([3, 5, 6, 9, 10, 15, 20, 50].map((n) => nth(n).split(' ').first), ['3-ші', '5-ші', '6-шы', '9-шы', '10-шы', '15-ші', '20-шы', '50-ші']);
    expect(money(12490), '12\u00A0490\u00A0₸');
  });

  test('ашық тапсырыс', () {
    final now = DateTime.now().toIso8601String();
    expect(App.open({'status': 1, 'dt': now}), true);
    expect(App.open({'status': 4, 'dt': now}), false);
    expect(App.open({'status': 5, 'dt': now}), false);
  });

  test('әр тағамға сурет файлы бар', () {
    for (var id = 0; id < 10; id++) {
      for (final (n, c) in [('Пепперони', 'Пицца'), ('Маргарита', 'Пицца'), ('Грибная', 'Пицца'), ('Мясная', 'Пицца'), ('Филадельфия', 'Роллы'), ('Калифорния', 'Роллы'), ('Каппа', 'Суши'), ('Цезарь ролл', 'Роллы'), ('Темпура', 'Роллы'), ('Запечённый', 'Роллы'), ('Другой', 'Роллы'), ('Амина', 'Сеты'), ('Фри', ''), ('Наггетсы', ''), ('Крылышки', ''), ('Кола', ''), ('Соевый', ''), ('Соус', '')]) {
        expect(File('assets/food/${DishPic.art(n, c, id)}.webp').existsSync(), true, reason: '$n $id');
      }
    }
  });
}
