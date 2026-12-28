import 'package:flutter/widgets.dart';
import 'package:shahmelo/app/app.dart';
import 'package:shahmelo/core/di/service_locator.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await init();
  runApp(const ShahmeloApp());
}
