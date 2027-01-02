import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'core/app_cubit/app_cubit.dart';
import 'core/constants/app_constants.dart';
import 'core/localization/locale_transition.dart';
import 'core/routing/app_router.dart';
import 'core/theming/app_themes.dart';
import 'features/cards/data/models/card_model.dart';
import 'features/cards/data/repo/cards_repo.dart';
import 'features/cards/logic/get_all_cards_cubit.dart';
import 'features/quiz/data/repo/quiz_history_repo.dart';
import 'features/quiz/logic/quiz_history_cubit.dart';
import 'hive_registrar.g.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };

  await Hive.initFlutter();
  Hive.registerAdapters();
  await _openHiveBoxes();
  final appCubit = AppCubit();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      // Language is owned by AppCubit/Hive, including the "follow system" mode.
      saveLocale: false,
      child: Revio(appCubit: appCubit),
    ),
  );
}

/// Opens all Hive boxes with per-box error recovery.
/// If a box is corrupted, it is deleted and re-opened cleanly.
Future<void> _openHiveBoxes() async {
  await _safeOpenBox<CardModel>(AppConstants.cardsBox);
  await _safeOpenBox<String>(AppConstants.customCategoriesBox);
  await _safeOpenBox<String>(AppConstants.deletedCoreCategoriesBox);
  await _safeOpenBox<dynamic>(AppConstants.quizHistoryBox);
  await _safeOpenBox<dynamic>(AppConstants.appSettingsBox);
  await _safeOpenBox<dynamic>(AppConstants.fsrsCardsBox);
}

Future<void> _safeOpenBox<T>(String boxName) async {
  try {
    await Hive.openBox<T>(boxName);
  } catch (_) {
    try {
      await Hive.deleteBoxFromDisk(boxName);
    } catch (_) {}
    await Hive.openBox<T>(boxName);
  }
}

class Revio extends StatelessWidget {
  const Revio({super.key, required this.appCubit});

  final AppCubit appCubit;

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, _) {
        return MultiBlocProvider(
          providers: [
            BlocProvider<AppCubit>.value(value: appCubit),
            BlocProvider<GetAllCardsCubit>(
              create: (_) => GetAllCardsCubit(CardsRepo())..fetchAllCards(),
            ),
            BlocProvider<QuizHistoryCubit>(
              create: (_) => QuizHistoryCubit(QuizHistoryRepo())..loadHistory(),
            ),
          ],
          child: BlocBuilder<AppCubit, AppState>(
            builder: (context, appState) {
              return MaterialApp.router(
                title: AppConstants.appName,
                debugShowCheckedModeBanner: false,
                routerConfig: AppRouter.router,
                theme: AppThemes.lightTheme,
                darkTheme: AppThemes.darkTheme,
                themeMode: appState.themeMode,
                localizationsDelegates: [
                  ...GlobalMaterialLocalizations.delegates,
                  ...context.localizationDelegates,
                ],
                supportedLocales: context.supportedLocales,
                locale: context.locale,
                builder: (context, child) =>
                    LocaleTransition(child: child ?? const SizedBox.shrink()),
              );
            },
          ),
        );
      },
    );
  }
}
