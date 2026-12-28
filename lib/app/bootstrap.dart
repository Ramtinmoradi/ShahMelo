import 'package:flutter/widgets.dart';
import 'package:melora/app/app.dart';
import 'package:melora/core/di/service_locator.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await init();
  runApp(const MeloraApp());
}
