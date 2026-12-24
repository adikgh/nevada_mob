# Nevada Sushi

Мекеменің тұтынушыларына арналған iPhone программасы (Flutter): мәзір, себет, тапсырыс, QR, ұпай, ойын.

- Дерек тікелей Berik базасынан: `berik_my/api/index.php`, мекеме `company.id = 9` (`lib/store.dart`: `kCompany`, `kApi`).
- Мәзір, баға, стоп-лист админде өзгереді, программаны қайта жинау керек емес.
- Ұпай мен сыйлықты тек сервер есептейді: `berik_my/config/game.php`, баптауы `company_game`, сыйлықтары `company_reward`.
- QR ішінде клиенттің телефоны (`8XXXXXXXXXX`), касса сканері клиентті сонымен табады.

## Іске қосу

    flutter pub get
    flutter run --dart-define=API_URL=http://<комп IP>/api/index.php

## iPhone-ға жинау

Actions → **build** → Run workflow. Дайын `nevada-sushi.ipa` Releases бөлімінде, Sideloadly арқылы орнатылады.

## Суреттер

`tools/art.js` тағам суреттері мен иконканы салады (`node tools/art.js`). Тағамның өз фотосы админге жүктелсе, программа соны көрсетеді.
