import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'look.dart';
import 'screens/shell.dart';
import 'store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final p = await SharedPreferences.getInstance();
  Look.i.load(p);
  await App.i.load(p);
  runApp(const Root());
}

class Root extends StatelessWidget {
  const Root({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([Look.i, App.i]),
        builder: (_, __) => MaterialApp(
          title: 'Nevada Sushi',
          debugShowCheckedModeBanner: false,
          theme: theme(),
          builder: (c, child) => MediaQuery.withClampedTextScaling(minScaleFactor: .9, maxScaleFactor: 1.25, child: child!),
          home: const Shell(),
        ),
      );
}
