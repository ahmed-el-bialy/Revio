import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revio/core/theming/app_themes.dart';

/// Reads translations synchronously so widget tests never race asset loading.
class _TestAssetLoader extends AssetLoader {
  const _TestAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    final file = File('$path/${locale.languageCode}.json');
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }
}

Future<void> initTestLocalization() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  EasyLocalization.logger.enableLevels = [];
}

Widget wrapTestApp(
  Widget child, {
  ThemeData? theme,
  Locale locale = const Locale('en'),
}) {
  return EasyLocalization(
    supportedLocales: const [Locale('en'), Locale('ar')],
    path: 'assets/translations',
    assetLoader: const _TestAssetLoader(),
    fallbackLocale: const Locale('en'),
    saveLocale: false,
    startLocale: locale,
    child: Builder(
      builder: (context) {
        return ScreenUtilInit(
          designSize: const Size(360, 690),
          minTextAdapt: true,
          builder: (_, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme ?? AppThemes.lightTheme,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: [
              ...GlobalMaterialLocalizations.delegates,
              ...context.localizationDelegates,
            ],
            home: child,
          ),
        );
      },
    ),
  );
}

Widget wrapTestRouterApp(
  RouterConfig<Object> routerConfig, {
  ThemeData? theme,
  Locale locale = const Locale('en'),
}) {
  return EasyLocalization(
    supportedLocales: const [Locale('en'), Locale('ar')],
    path: 'assets/translations',
    assetLoader: const _TestAssetLoader(),
    fallbackLocale: const Locale('en'),
    saveLocale: false,
    startLocale: locale,
    child: Builder(
      builder: (context) {
        return ScreenUtilInit(
          designSize: const Size(360, 690),
          minTextAdapt: true,
          builder: (_, _) => MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: theme ?? AppThemes.lightTheme,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: [
              ...GlobalMaterialLocalizations.delegates,
              ...context.localizationDelegates,
            ],
            routerConfig: routerConfig,
          ),
        );
      },
    ),
  );
}

Future<void> pumpTestRouterApp(
  WidgetTester tester,
  RouterConfig<Object> routerConfig, {
  Size size = const Size(360, 800),
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(wrapTestRouterApp(routerConfig, locale: locale));
  await tester.pumpAndSettle(const Duration(milliseconds: 100));
}

Future<void> pumpTestApp(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(360, 800),
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(wrapTestApp(child, locale: locale));
  await tester.pumpAndSettle(const Duration(milliseconds: 100));
}
