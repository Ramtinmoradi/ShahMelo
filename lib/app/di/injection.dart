import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

void configureDependencies() {
  if (!getIt.isRegistered<String>(instanceName: 'appName')) {
    getIt.registerSingleton<String>('Melora', instanceName: 'appName');
  }
}
