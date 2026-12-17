import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'main_original.dart' as original;
import 'tubes/modul3_demo.dart';

Future<void> main() async {
  if (const bool.fromEnvironment('PPBL_DEMO')) {
    runApp(ChangeNotifierProvider(create: (_) => SensorPracticeModel(), child: const TubesDemoApp()));
  } else {
    await original.main();
  }
}
