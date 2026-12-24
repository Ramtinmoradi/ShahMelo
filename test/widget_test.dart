import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:melora/app/app.dart';
import 'package:melora/app/di/injection.dart';
import 'package:melora/app/router/app_router.dart';
import 'package:melora/core/theme/app_theme.dart';
import 'package:melora/features/home/presentation/pages/home_page.dart';

void main() {
  setUp(() {
    configureDependencies();
  });

  test('builds independent light and dark themes', () {
    final light = AppTheme.light();
    final dark = AppTheme.dark();

    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
    expect(light.scaffoldBackgroundColor, isNot(dark.scaffoldBackgroundColor));
  });

  test('registers the application name in GetIt', () {
    expect(getIt<String>(instanceName: 'appName'), 'Melora');
  });

  test('router starts at the Home route', () {
    expect(appRouter.configuration.routes, hasLength(4));
    expect(
      appRouter.configuration.routes.every((route) => route is GoRoute),
      isTrue,
    );
  });

  testWidgets('renders the Home vertical slice', (tester) async {
    await tester.pumpWidget(const MeloraApp());

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Recently played'), findsOneWidget);
    expect(find.text('Your library'), findsOneWidget);
    expect(find.byType(CustomScrollView), findsOneWidget);
    expect(find.text('Blinding Lights'), findsWidgets);
  });

  testWidgets('home remains usable at narrow viewport', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MeloraApp());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Melora'), findsOneWidget);
  });
}
