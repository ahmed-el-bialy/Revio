# Revio UI Rebuild & Hardening — Implementation Plan

> **For executor:** use `executing-plans` (inline) or `subagent-driven-development` if subagents are available. اتبع المهام بالترتيب، ولا تدمج مهمتين في commit واحد. بعد كل مهمة: format → analyze → tests → commit → push.

**Goal:** إكمال إعادة بناء واجهة Revio الموجودة كـ WIP، وإصلاح الثيم واللغة والتنقل والنسخ الاحتياطي واكتشاف الأخطاء، مع commits صغيرة مدفوعة إلى GitHub.

**Architecture:** Feature-first مع BLoC/Cubit الحالي (`flutter_bloc`) و`GoRouter` (`StatefulShellRoute.indexedStack`) و`hive_ce` للتخزين المحلي. لا نغيّر الـ Stack. نحافظ على طبقات `core/` (theme, routing, widgets, cubits) و`features/` (data/logic/ui)، ونضيف منطق النسخ الاحتياطي كوحدة مستقلة قابلة للاختبار تحت `features/settings/backup/`.

**Tech Stack:** Flutter 3.50.4 / Dart 3.14.4, `material_ui ^1.14.0`, `cupertino_ui ^1.1.8`, `go_router ^18.2.1`, `easy_localization ^3.0.8`, `flutter_bloc ^9.1.4`, `hive_ce ^2.28.2`, `hive_ce_flutter ^2.8.0`, `fsrs ^2.0.1`, `flutter_screenutil ^5.9.3`, `google_fonts ^9.0.0`, `crypto ^3.0.8`, `share_plus ^13.3.1`.

**Spec:** [`docs/superpowers/specs/2026-01-02-revio-ui-rebuild.md`](../specs/2026-01-02-revio-ui-rebuild.md)

**Global Constraints:**
- لا تحذف أو تكتب فوق عمل المستخدم في `/home/uzumaki/Development/Flutter/Revio`؛ اعمل في worktree منفصل.
- حافظ على الألوان الحالية (`AppColors`/`AppThemeExtension`) ولا تستبدلها.
- استخدم `AppSizes`/`AppSpacing`/`AppTextStyles` ولا تضف قيم spacing/radius/font جديدة خارجها.
- استخدم `EdgeInsetsDirectional` و`AlignmentDirectional` و`TextDirection` المنطقي؛ لا hardcoded strings في الشاشات النشطة.
- كل مفتاح ترجمة جديد يُضاف إلى `en.json` و`ar.json` معًا.
- شغّل `dart format .`, `flutter analyze`, `flutter test` قبل كل commit.
- بعد كل commit: `git push` إلى فرع العمل على `origin`.

**Review Focus:**
- عدم كسر بيانات Hive الموجودة (توافق خلفي مع `modeName` القديم و`fsrs_cards_box` الحالي).
- صحة RTL/LTR وعدم وجود overflow على 360px مع `textScaler` 1.3.
- ذرّية الاسترجاع وعدم فقدان بيانات عند الفشل.
- نظافة الـ diff وعدم إدخال ملفات ميتة أو imports غير مستخدمة.

---

## Phase 0 — تجهيز Worktree وحفظ الـ Baseline

### Task 0: إنشاء worktree ونقل الـ WIP الحالي كـ baseline

**Files:**
- Worktree: `/home/uzumaki/Development/Flutter/Revio-worktrees/ui-rebuild`
- Branch: `feat/ui-rebuild` (من `HEAD` الحالي `8b3c642`)

**Steps:**
- [ ] تأكد أن `main` الحالي يحتوي WIP غير ملتزم؛ لا تشغّل `git stash` ولا `git checkout` فيه.
- [ ] أنشئ worktree خارجيًا:
  ```bash
  mkdir -p /home/uzumaki/Development/Flutter/Revio-worktrees
  git worktree add -b feat/ui-rebuild /home/uzumaki/Development/Flutter/Revio-worktrees/ui-rebuild HEAD
  ```
- [ ] انسخ ملفات العمل الحالية (بما فيها untracked) إلى الـ worktree دون نقل `.git` أو مخرجات البناء:
  ```bash
  rsync -a --exclude .git --exclude build --exclude .dart_tool \
    --exclude android/.gradle --exclude ios/Pods \
    /home/uzumaki/Development/Flutter/Revio/ \
    /home/uzumaki/Development/Flutter/Revio-worktrees/ui-rebuild/
  ```
- [ ] في الـ worktree: `flutter pub get && flutter test` للتأكد أن الـ baseline يعمل كما هو.
- [ ] التزم بالـ baseline كـ commit واحد يحفظ عمل المستخدم:
  ```bash
  git add -A
  git commit -m "chore: snapshot existing ui rebuild baseline"
  git push -u origin feat/ui-rebuild
  ```
- [ ] نفّذ كل المهام التالية داخل `/home/uzumaki/Development/Flutter/Revio-worktrees/ui-rebuild`.

---

## Task 1 — ترقية الحزم وتنظيف analyzer

**Files:**
- Modify: `pubspec.yaml`, `pubspec.lock`
- Modify: `test/answer_matcher_test.dart`, `test/quiz_cubit_test.dart`, `test/widget_test.dart` (`package:Revio/` → `package:revio/`)
- Regenerate: `lib/hive_registrar.g.dart` (إن كان يستورد `package:Revio/`)
- Modify: `lib/core/helpers/category_filter/category_filter_sheet_body.dart`, `lib/core/helpers/category_filter/filter_option_tile.dart`, `lib/core/theming/app_text_styles.dart`, `lib/core/widgets/active_filter_banner.dart`, `lib/core/widgets/app_drawer_tile.dart`, `lib/core/widgets/app_sheet.dart`, `lib/core/widgets/genre_chip_picker.dart`, `lib/features/home/ui/widgets/home_daily_goal_card.dart`, `lib/features/home/ui/widgets/home_focus_card.dart`, `lib/features/home/ui/widgets/home_quick_grid.dart`, `lib/features/home/ui/widgets/home_recent_quiz_card.dart`, `lib/features/quiz/ui/widgets/quiz_app_bar.dart`, `lib/features/quiz/ui/widgets/quiz_mode_card.dart`, `lib/features/quiz/ui/widgets/quiz_options_view.dart`, `lib/features/review/ui/widgets/library_empty_state.dart`, `lib/features/study/ui/widgets/study_empty_state.dart`, `lib/features/study/ui/widgets/study_navigation_row.dart`

**Steps:**
- [ ] في `pubspec.yaml`: `name: revio`، وحدّث:
  - `cupertino_ui: ^1.1.8`
  - `hive_ce_flutter: ^2.8.0`
  - أضف `crypto: ^3.0.8` و`share_plus: ^13.3.1` تحت dependencies.
  - dev: `build_runner: ^2.17.2`, `hive_ce_generator: ^1.13.3`.
- [ ] `flutter pub get` ثم استبدل كل `package:Revio/` بـ `package:revio/` في `lib/` و`test/`.
- [ ] `dart run build_runner build --delete-conflicting-outputs` لتحديث `lib/hive_registrar.g.dart` (تحقق من استيراد `package:revio/...`).
- [ ] أزل كل `import 'package:material_ui/material_ui.dart';` الذي أبلغ عنه analyzer كـ `unnecessary_import` (لأن `cupertino_ui` يعيد التصدير)، وأزل `import 'dart:ui'` غير اللازم من `app_text_styles.dart`، وأزل `app_sizes` غير المستخدم من `home_daily_goal_card.dart`.
- [ ] في `lib/core/widgets/app_sheet.dart` استبدل:
  ```dart
  if (headerTrailing != null) headerTrailing,
  ```
  بـ:
  ```dart
  ?headerTrailing,
  ```
- [ ] تحقق: `dart format . && flutter analyze` (صفر issues) و`flutter test` (13 اختبارًا تمر). `flutter pub outdated` يجب ألا يُظهر ترقيات مباشرة متاحة.
- [ ] Commit + push:
  ```bash
  git add -A
  git commit -m "chore: refresh dependencies and clean analyzer"
  git push
  ```

---

## Task 2 — حذف الملفات الميتة وتوطين أسماء أنماط الاختبار

**Files:**
- Delete (35 ملفًا غير قابل للوصول من `lib/main.dart`):
  - `lib/core/constants/app_strings.dart`
  - `lib/core/helpers/routing_extension.dart`
  - `lib/core/helpers/spacing.dart`
  - `lib/core/theming/app_styles.dart`
  - `lib/core/widgets/app_background_glow.dart`
  - `lib/features/add_new_card/logic/add_card_cubit.dart`, `add_card_state.dart`
  - `lib/features/add_new_card/ui/widgets/app_text_form.dart`, `appbar_body.dart`, `card_form_back_scope.dart`
  - `lib/features/cards/ui/widgets/card_action_icon.dart`, `card_face.dart`, `confirm_message.dart`, `flash_card.dart`
  - `lib/features/home/ui/widgets/action_card.dart`, `cards_number_container.dart`, `genres_wide_card.dart`, `hero_quiz_card.dart`, `home_hero_greeting.dart`, `home_stat_item.dart`
  - `lib/features/quiz/ui/widgets/correct_answer_banner.dart`, `quiz_app_bar.dart`, `quiz_back_chip.dart`, `quiz_favorites_toggle_card.dart`, `quiz_progress_bar.dart`, `quiz_result_stat_row.dart`, `quiz_setup_header.dart`, `quiz_summary_banner.dart`, `quiz_topic_selector_card.dart`
  - `lib/features/review/logic/delete_card/delete_card_cubit.dart`, `delete_card_state.dart`
  - `lib/features/review/logic/edit_card/edit_card_cubit.dart`, `edit_card_state.dart`
  - `lib/features/review/ui/widgets/add_card_modal_bottom_sheet.dart`, `library_cards_list.dart`
- Create: `lib/features/quiz/ui/helpers/quiz_mode_label.dart`
- Modify: `lib/features/quiz/ui/quiz_history_screen.dart`, `lib/features/quiz/ui/widgets/quiz_results_stats_card.dart`, `assets/translations/en.json`, `assets/translations/ar.json`
- Create: `test/quiz_mode_label_test.dart`

**Interfaces:**
```dart
// lib/features/quiz/ui/helpers/quiz_mode_label.dart
String quizModeLabelKey(String modeName);
String localizedQuizModeName(String modeName); // uses quizModeLabelKey(...).tr()
```
`quizModeLabelKey` يرجع:
- `'quiz.mode_mcq'` لـ `'Multiple Choice'`, `'multiple_choice'`, `'mcq'`
- `'quiz.mode_typing'` لـ `'Smart Typing'`, `'smart_typing'`, `'typing'`
- `''` لغير المعروف (والـ UI يعرض `modeName` كما هو).

**Steps (TDD):**
- [ ] اكتب `test/quiz_mode_label_test.dart` أولًا يتحقق من القيم القديمة والجديدة وحالة غير المعروف؛ شغّله وليفشل لأن الملف غير موجود.
- [ ] احذف الملفات الـ 35 عبر `git rm` (أو `rm` ثم `git add -A`)، ثم `grep -R "import.*\\(app_styles\\|routing_extension\\|app_strings\\|app_background_glow\\)" lib` للتأكد من عدم وجود مراجع.
- [ ] أضف helper واربطه في `QuizHistoryScreen` (بدل `result.modeName` الخام) وفي `QuizResultsStatsCard` (بدل عرض اسم الـ enum الخام إن كان موجودًا).
- [ ] أزل الإيموجي `🎉` من `home.goal_completed` في `en.json` و`ar.json` (يصبح `"Daily goal reached!"` / `"اكتمل الهدف اليومي!"`).
- [ ] شغّل سكربت تطابق المفاتيح (كل المفاتيح متطابقة بين الملفين) ثم `dart format .`, `flutter analyze`, `flutter test`.
- [ ] Commit + push: `refactor: remove dead legacy UI and localize quiz modes`.

---

## Task 3 — سمة النظام والهدف اليومي القابل للتخصيص

**Files:**
- Modify: `lib/core/constants/app_constants.dart`
- Modify: `lib/core/app_cubit/app_cubit.dart`, `lib/core/app_cubit/app_state.dart`
- Modify: `lib/main.dart` (إن لزم لتوقيع `AppState`)
- Modify: `lib/features/settings/ui/settings_screen.dart`
- Modify: `lib/features/home/ui/home_screen.dart`
- Modify: `assets/translations/en.json`, `assets/translations/ar.json`
- Create: `test/support/test_app.dart`
- Create: `test/app_cubit_test.dart`, `test/settings_preferences_test.dart`

**Interfaces:**
```dart
// AppConstants
static const String dailyGoalKey = 'daily_goal';
static const int defaultDailyGoal = 20;
static const List<int> dailyGoalOptions = [10, 20, 30, 50];

// AppState: immutable value
class AppState {
  const AppState({this.themeMode = ThemeMode.dark, this.dailyGoal = 20});
  final ThemeMode themeMode;
  final int dailyGoal;
  AppState copyWith({ThemeMode? themeMode, int? dailyGoal});
}

// AppCubit
AppCubit({Box<dynamic>? settingsBox});
Future<void> setThemeMode(ThemeMode mode); // dark|light|system
Future<void> setDailyGoal(int goal);       // يتجاهل القيم غير الموجودة في dailyGoalOptions
Future<void> toggleTheme();                // يبدّل dark<->light فقط
```
- `AppCubit` يقرأ `daily_goal` من الـ box؛ إذا كانت غير صالحة يرجع `20`.
- `setThemeMode`/`setDailyGoal` تحفظ في `app_settings_box` ثم `emit(state.copyWith(...))`.
- اختبارات `test/support/test_app.dart`:
  ```dart
  Future<void> initTestLocalization();
  Widget wrapTestApp(Widget child, {ThemeData? theme, Locale locale = const Locale('en'), GoRouter? router});
  Future<Box<dynamic>> openTestSettingsBox(Directory tempDir);
  ```
  `wrapTestApp` يغلّف بـ `EasyLocalization` (assets/translations, fallback en) و`ScreenUtilInit(designSize: Size(360, 690))` و`MaterialApp`/`MaterialApp.router` مع `AppThemes.lightTheme` و`localizationsDelegates: context.localizationDelegates` عند الحاجة.

**Steps (TDD):**
- [ ] اكتب `test/app_cubit_test.dart` (Hive temp dir): default `dark/20`؛ قراءة `system/30` من box؛ `setThemeMode(ThemeMode.system)` تحفظ `'system'`؛ `setDailyGoal(40)` تحفظ `40` وتبثّ؛ `setDailyGoal(999)` لا تغيّر الحالة ولا تكتب؛ `toggleTheme` من system → light؟ حدّد السلوك: `system -> light` ثم `light -> dark` (أو `dark <-> light` فقط كما هو موثق). اجعل الاختبار يطابق `toggleTheme`: `dark→light`, `light/system→dark`.
- [ ] شغّل الاختبار ليفشل، ثم عدّل `AppConstants`, `AppState`, `AppCubit` حتى يمر.
- [ ] في `SettingsScreen`:
  - استبدل `Switch` الثيم بـ `SegmentedButton<ThemeMode>` بثلاثة خيارات (`ThemeMode.system`, `.light`, `.dark`) بتسميات `settings.theme_system`, `settings.theme_light`, `settings.theme_dark`، مع `showSelectedIcon: false` وتخطيط عمودي يمنع overflow على 360px.
  - استبدل `SegmentedButton<String>` اللغة باختيار مترجم يستخدم `settings.lang_en` / `settings.lang_ar` بدل النصين الصلبين `EN`/`عربي`، وضعه في تخطيط عمودي مشابه.
  - أضف بطاقة/قسم "الهدف اليومي" (`home.daily_goal`) مع `SegmentedButton<int>` من `AppConstants.dailyGoalOptions` يقرأ `appState.dailyGoal` ويستدعي `context.read<AppCubit>().setDailyGoal(...)`.
- [ ] في `HomeScreen` اقرأ الهدف اليومي:
  ```dart
  final dailyGoal = context.select<AppCubit, int>((c) => c.state.dailyGoal);
  ```
  ومرّره إلى `HomeDailyGoalCard(reviewedToday: ..., targetGoal: dailyGoal)`.
- [ ] اكتب `test/settings_preferences_test.dart`: pump `SettingsScreen` داخل `BlocProvider.value(value: cubit)` مع `MultiBlocProvider` لـ `GetAllCardsCubit`/`QuizHistoryCubit` إن احتاجها البناء؛ اضغط على `System` ثم على `30` وتأكد من `cubit.state.themeMode == ThemeMode.system` و`dailyGoal == 30`؛ وتحقق من عدم overflow.
- [ ] ترجمات جديدة إن لزم (`home.daily_goal_options` غير ضروري؛ الأرقام تُعرض كأرقام).
- [ ] `dart format . && flutter analyze && flutter test`.
- [ ] Commit + push: `feat: add system theme and daily goal preferences`.

---

## Task 4 — نواة النسخ الاحتياطي الموثّق (Codec + Store + Repository)

**Files:**
- Create: `lib/features/settings/backup/backup_data.dart`
- Create: `lib/features/settings/backup/backup_codec.dart`
- Create: `lib/features/settings/backup/backup_store.dart`
- Create: `lib/features/settings/backup/hive_backup_store.dart`
- Create: `lib/features/settings/backup/backup_repository.dart`
- Modify: `lib/features/cards/data/repo/cards_repo.dart` (إضافة `replaceAll`/`mergeMissing`/`putAllCards` إن لزم)
- Modify: `lib/features/study/data/fsrs_repo.dart` (إضافة `exportRawState`/`replaceRawState`/`mergeMissingRawState`)
- Modify: `lib/core/helpers/category_manager.dart` (إضافة `exportRawState`/`replaceRawState`/`mergeRawState`)
- Modify: `lib/features/quiz/data/repo/quiz_history_repo.dart` (إضافة `exportRawState`/`replaceRawState`/`mergeMissingRawState`)
- Modify: `lib/core/constants/app_constants.dart` (`backupFormat = 'revio.backup'`, `backupFormatVersion = 2`)
- Create: `test/backup_codec_test.dart`, `test/backup_repository_test.dart`, `test/hive_backup_store_test.dart`

**Interfaces:**
```dart
class BackupData {
  const BackupData({
    required this.cards,
    required this.fsrsState,
    required this.customCategories,
    required this.deletedCoreCategories,
    required this.quizHistory,
  });
  final List<CardModel> cards;
  final Map<String, dynamic> fsrsState;          // includes __reviewed_days__ and today counters
  final List<String> customCategories;
  final List<String> deletedCoreCategories;
  final List<Map<String, dynamic>> quizHistory;
}

enum BackupErrorCode {
  unreadable, notOurFormat, unsupportedFormatVersion,
  corrupt, newerThanApp, malformedPayload, writeFailed,
}
class BackupException implements Exception {
  const BackupException(this.code, {this.detail});
  final BackupErrorCode code;
  final String? detail;
}

class BackupCodec {
  const BackupCodec();
  String encode(BackupData data, {DateTime? nowUtc});
  BackupData decode(String raw); // throws BackupException
}

enum RestoreMode { merge, replace }
class RestoreReport {
  const RestoreReport({required this.mode, required this.cardsImported,
    required this.cardsSkipped, required this.categoriesImported,
    required this.historyImported});
  final RestoreMode mode;
  final int cardsImported, cardsSkipped, categoriesImported, historyImported;
}

abstract interface class BackupStore {
  Future<BackupData> read();
  Future<void> apply(BackupData data, RestoreMode mode);
}

class HiveBackupStore implements BackupStore { const HiveBackupStore(); ... }

class BackupRepository {
  BackupRepository({BackupStore? store, BackupCodec codec = const BackupCodec()});
  Future<String> exportBackup({DateTime? nowUtc});
  Future<RestoreReport> restoreBackup(String raw, {required RestoreMode mode});
}
```

**سلوك التحقق (`BackupCodec.decode`) بالترتيب:**
1. النص فارغ/غير JSON → `unreadable`.
2. ليس Map أو `format != 'revio.backup'` → `notOurFormat`.
3. `formatVersion` غير رقم أو > 2 → `unsupportedFormatVersion`.
4. `checksum` مفقود أو لا يساوي `'sha256:' + sha256(utf8(canonicalJson(payload)))` → `corrupt`.
5. `schemaVersion` غير رقم أو > `AppConstants.backupSchemaVersion` → `newerThanApp`.
6. `payload` ليس Map، أو الحقول المطلوبة ناقصة/خاطئة النوع → `malformedPayload`:
   - `cards`: قائمة عناصرها Maps؛ `id/front/back` نصوص، `id` غير فارغ وفريد؛ `createdAt` ISO-8601 أو null؛ `isFavorite` bool أو null؛ `difficulty` int أو null.
   - `fsrs`: Map، وكل قيمة فيه Map أو List أو num/bool/String؛ يقبل `__reviewed_days__` (قائمة تواريخ ISO) و`__today_count_*` (int).
   - `customCategories`/`deletedCoreCategories`: قائمة نصوص؛ لا تحتوي `deletedCoreCategories` على `No Topic` (تجاهله أو ارفض؟ اختر: تجاهل `No Topic` عند الاسترجاع مع عدم فشل).
   - `quizHistory`: قائمة Maps قابلة لـ `QuizResultModel.fromMap`؛ `id` غير فارغ وفريد.
- `canonicalJson`: يرتّب مفاتيح كل Map أبجديًا (`key.compareTo`) بشكل متكرر ويستخدم `utf8.encode`، ليصبح الـ checksum مستقلًا عن ترتيب الإدخال.

**سلوك `BackupRepository.restoreBackup`:**
- يفك الترميز أولًا (أي فشل لا يمس المتجر).
- يأخذ لقطة `before = await store.read()`.
- يحسب `RestoreReport` بمقارنة `before.cards` مع `data.cards` ومعرفات السجل:
  - `replace`: `cardsImported = data.cards.length`, `cardsSkipped = 0`, `categoriesImported = data.customCategories.length`, `historyImported = data.quizHistory.length`.
  - `merge`: `cardsImported` = عدد المعرفات الجديدة، `cardsSkipped` = عدد المعرفات الموجودة مسبقًا (تُترك القديمة)، وكذلك `historyImported` للجديد فقط، و`categoriesImported` للتصنيفات الجديدة.
- يستدعي `store.apply(data, mode)`.
- عند أي exception: يحاول `store.apply(before, RestoreMode.replace)` للـ rollback ثم يرمي `BackupException(writeFailed)` (إذا فشل الـ rollback أيضًا أضف detail).

**Hive extensions:**
- `FsrsRepo`: `exportRawState()` يعيد نسخة deep من كل المفاتيح/القيم (وليس فقط Maps)، `replaceRawState(map)` يمسح الـ box ثم يكتب، `mergeMissingRawState(map)` يضيف المفاتيح الغائبة فقط؛ لـ `__reviewed_days__` يدمج القوائم بلا تكرار، ولـ `__today_count_*` يأخذ الأكبر.
- `CategoryManager`: `exportRawState` يعيد `{custom: [...], deletedCore: [...]}`؛ `replaceRawState`/`mergeRawState` مع الحفاظ على عدم حذف/إضافة `No Topic` في المحذوفة، وفتح الصناديق عند الحاجة.
- `QuizHistoryRepo`: `exportRawState` قائمة Maps منسوخة؛ `replaceRawState` يمسح ويكتب؛ `mergeMissingRawState` يضيف فقط ما id غير موجود.
- `CardsRepo`: `replaceAll` تمسح الـ box ثم تكتب الخريطة، `mergeMissing` تضيف فقط المعرفات الغائبة.

**Steps (TDD):**
- [ ] اكتب `test/backup_codec_test.dart`: round-trip كامل، استقلال ترتيب المفاتيح، tamper checksum، format خاطئ، formatVersion أحدث، schemaVersion أحدث، payload تالف/معرف مكرر/فراغ، نص فارغ.
- [ ] اكتب `test/backup_repository_test.dart` مع `InMemoryBackupStore` و`FailingBackupStore`: export/restore round-trip، merge يُبقي الموجود ويضيف الجديد ويحسب التقرير، replace يستبدل، فشل `apply` يُعيد `before` ويرمي `writeFailed`، فشل decode لا يلمس المتجر.
- [ ] اكتب `test/hive_backup_store_test.dart` مع Hive مؤقت و`CardModelAdapter`: حالة FSRS (بما فيها `__reviewed_days__` وعدّادات اليوم)، التصنيفات، وسجل الاختبارات تُصدَّر وتُسترجع بدقة؛ merge لا يكرر.
- [ ] شغّل الاختبارات لتفشل، ثم نفّذ الملفات حتى تمر.
- [ ] `dart format . && flutter analyze && flutter test`.
- [ ] Commit + push: `feat: add versioned checksummed backup pipeline`.

---

## Task 5 — ربط النسخ الاحتياطي بواجهة الإعدادات والمشاركة

**Files:**
- Create: `lib/features/settings/backup/backup_share_gateway.dart`
- Create: `lib/features/settings/ui/widgets/backup_actions_card.dart`
- Modify: `lib/features/settings/ui/settings_screen.dart`
- Modify: `assets/translations/en.json`, `assets/translations/ar.json`
- Create: `test/backup_settings_test.dart`

**Interfaces:**
```dart
abstract interface class BackupShareGateway {
  Future<bool> shareBackup(String json); // true إذا شارك المستخدم/بدأت المشاركة
}
class SystemBackupShareGateway implements BackupShareGateway {
  const SystemBackupShareGateway();
  // SharePlus.instance.share(ShareParams(text: json, subject: 'Revio backup'))
}
```
- `SettingsScreen` يقبل اختياريًا:
  ```dart
  const SettingsScreen({super.key, BackupRepository? backupRepository, BackupShareGateway? shareGateway});
  ```
  القيم الافتراضية: `BackupRepository()` و`const SystemBackupShareGateway()`.

**خطوات الواجهة:**
- قسم البيانات يستخدم `BackupActionsCard` (widget منفصل صغير) بدل الكود الموجود داخل `SettingsScreen`:
  - زر **نسخ النسخة الاحتياطية**: `exportBackup()` → `Clipboard.setData` → snackbar نجاح مع عدد البطاقات.
  - زر **مشاركة النسخة الاحتياطية**: `exportBackup()` → `shareGateway.shareBackup(json)` → snackbar عند `true`، بلا رسالة عند الإلغاء.
  - زر **استيراد**: يفتح Dialog يحتوي `TextField(maxLines: 8)` + `SegmentedButton<RestoreMode>` (الافتراضي merge) مع وصف مختصر لكل وضع + تحذير واضح عند replace؛ عند التأكيد يستدعي `repo.restoreBackup(raw, mode: mode)`.
  - بعد النجاح: `context.read<GetAllCardsCubit>().fetchAllCards();` و`context.read<QuizHistoryCubit>().loadHistory();` (إن كانا متاحين في الشجرة) وعرض snackbar بعدد البطاقات المستوردة/المتجاهلة.
  - عند `BackupException`: عرض snackbar برسالة مترجمة حسب `code` (أضف مفاتيح: `settings.backup_error_unreadable`, `_not_ours`, `_unsupported_version`, `_corrupt`, `_newer_version`, `_malformed`, `_write_failed`).
- مفاتيح ترجمة جديدة (EN/AR): `settings.share_backup`, `settings.restore_mode`, `settings.restore_mode_merge`, `settings.restore_mode_merge_desc`, `settings.restore_mode_replace`, `settings.restore_mode_replace_desc`, `settings.restore_success`, `settings.restore_report`, `settings.restore_warning`، ورسائل الأخطاء السبعة.

**Steps (TDD):**
- [ ] اكتب `test/backup_settings_test.dart` مع `InMemoryBackupStore` و`FakeShareGateway` و`FakeClipboard` غير مطلوب (اختبر المشاركة): 
  - اضغط زر المشاركة → `FakeShareGateway.lastJson` يحتوي `"format": "revio.backup"` و`"checksum": "sha256:`.
  - أدخل JSON صالحًا في الاستيراد واختر Merge ثم Import → المتجر استقبل البيانات وظهر تقرير النجاح.
  - أدخل JSON تالف → رسالة الخطأ المترجمة تظهر والبيانات القديمة لم تتغير.
- [ ] شغّل الاختبار ليفشل ثم نفّذ الـ gateway/widget/الترجمات حتى يمر.
- [ ] `dart format . && flutter analyze && flutter test`.
- [ ] Commit + push: `feat: wire verified backup share and restore in settings`.

---

## Task 6 — التنقل المتجاوب (NavigationBar / NavigationRail)

**Files:**
- Create: `lib/core/widgets/app_navigation_frame.dart`
- Modify: `lib/core/widgets/app_shell_scaffold.dart`
- Modify: `lib/core/widgets/app_navigation_bar.dart` (إعادة استخدام نفس بيانات الوجهات إن أمكن)
- Create: `test/navigation_frame_test.dart`

**Interfaces:**
```dart
class AppNavigationFrame extends StatelessWidget {
  const AppNavigationFrame({
    super.key,
    required this.child,
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.onOpenDrawer,
    this.scaffoldKey,
    this.drawer,
  });
  final Widget child;
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onOpenDrawer;
  final GlobalKey<ScaffoldState>? scaffoldKey;
  final Widget? drawer;
}
```
- الوجهات الأربع: الرئيسية/المذاكرة/الاختبار/المكتبة بأيقونات `CupertinoIcons` الحالية وتسميات `nav.*`.
- العتبات:
  - `constraints.maxWidth < 600`: `Scaffold.bottomNavigationBar` = `NavigationBar` (مع الحفاظ على `AppNavigationBar`).
  - `600 <= width < 1200`: `NavigationRail` مع `labelType: NavigationRailLabelType.all`، وزر قائمة علوي يستدعي `onOpenDrawer`.
  - `width >= 1200`: `NavigationRail(extended: true)` مع زر قائمة/فتح Drawer.
- `AppShellScaffold` يصبح غلافًا رقيقًا يحوّل `navigationShell` و`goBranch` إلى `AppNavigationFrame` ويحتفظ بـ `shellScaffoldKey` و`openDrawer()`.
- `onDestinationSelected`: `navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex)` (نفس السلوك الحالي).

**Steps (TDD):**
- [ ] اكتب `test/navigation_frame_test.dart`:
  - عند عرض 390px: يوجد `NavigationBar` ولا يوجد `NavigationRail`.
  - عند 900px: يوجد `NavigationRail` مضغوط ولا يوجد `NavigationBar`.
  - عند 1300px: يوجد `NavigationRail` مع `extended == true`.
  - الضغط على وجهة يستدعي `onDestinationSelected` بالفهرس الصحيح.
  - لا overflow عند 360px مع `textScaler: 1.3`.
- [ ] شغّل الاختبار ليفشل ثم نفّذ `AppNavigationFrame` وعدّل `AppShellScaffold`.
- [ ] `dart format . && flutter analyze && flutter test`.
- [ ] Commit + push: `feat: adapt shell navigation to screen width`.

---

## Task 7 — تصغير أزرار الرئيسية وإزالة الظل الملوّن

**Files:**
- Modify: `lib/core/widgets/app_buttons.dart`
- Modify: `lib/features/home/ui/widgets/home_focus_card.dart`
- Modify: `lib/features/home/ui/home_screen.dart` (تمرير `dailyGoal` إن لم يتم في Task 3)
- Create: `test/home_focus_card_test.dart`

**Steps (TDD):**
- [ ] اكتب `test/home_focus_card_test.dart`:
  - مع `totalCards: 10, dueCards: 4` على عرض 360 و`textScaler: 1.3`: لا overflow، وارتفاع `AppPrimaryButton` و`AppSecondaryButton` ≤ 44 (المتوقع 40)، والاثنان ظاهران.
  - حالة `totalCards == 0`: يظهر زر إضافة أول بطاقة ولا يظهر زر الاختبار.
  - تحقق أن `AppPrimaryButton` لا يحتوي `BoxDecoration.boxShadow` غير فارغ (أو اختبر عبر `find.descendant` لأي `DecoratedBox` له ظل).
- [ ] في `AppPrimaryButton`: أزل `boxShadow` الملوّن من الـ `BoxDecoration` (أبقِ الخلفية الصلبة و`PressScaleWidget`).
- [ ] في `HomeFocusCard`: مرّر `height: AppSizes.buttonHeightSm` للزرين في صف CTA واستخدم `AppSpacing.hSm` بدل `hMd`؛ إن تسبب الضيق في overflow فاستخدم `Wrap`/تخطيط عمودي على العرض الصغير مع الحفاظ على الارتفاع المضغوط.
- [ ] شغّل الاختبار ليفشل ثم نفّذ التعديلات.
- [ ] `dart format . && flutter analyze && flutter test`.
- [ ] Commit + push: `fix: compact home study actions and quiet primary buttons`.

---

## Task 8 — مراجعة أخطاء الاختبار في جلسة مذاكرة

**Files:**
- Modify: `lib/features/quiz/logic/quiz_cubit.dart`, `lib/features/quiz/logic/quiz_state.dart`
- Modify: `lib/features/quiz/ui/quiz_screen.dart`
- Modify: `lib/features/quiz/ui/quiz_results_screen.dart`
- Modify: `lib/core/routing/route_arguments.dart`
- Modify: `lib/core/routing/app_router.dart`
- Modify: `lib/features/study/logic/study_cubit.dart`
- Modify: `lib/features/study/ui/study_screen.dart`
- Modify: `assets/translations/en.json`, `assets/translations/ar.json` (إن لزم مفتاح فرعي للجلسة)
- Modify: `test/quiz_cubit_test.dart`; Create: `test/study_cubit_test.dart`, `test/quiz_results_review_test.dart`

**Interfaces:**
```dart
// quiz_state.dart
final class QuizCompleted extends QuizState {
  const QuizCompleted({..., this.missedCards = const []});
  final List<CardModel> missedCards;
}

// Route arguments
class StudyRouteArgs {
  const StudyRouteArgs({this.initialCategory, this.favoritesOnly = false,
    this.dueOnly = true, this.cardIds = const []});
  final List<String> cardIds;
}

// StudyCubit
StudyCubit({..., List<String>? initialCardIds});
// _applyFilters includes: initialCardIds == null || initialCardIds.isEmpty || initialCardIds.contains(card.id)

// StudyScreen
const StudyScreen({..., this.initialCardIds = const []});
```
**السلوك:**
- `QuizCubit`:
  - `_missedCards` تُصفَّر عند `emitStartQuiz`.
  - عند إجابة خاطئة في `emitSubmitAnswer`: أضف `currentCard` إلى `_missedCards`.
  - عند `emitSkipCard`: أضف `currentCard` إلى `_missedCards`.
  - `QuizCompleted` تحمل `List.unmodifiable(_missedCards)`.
  - الحفاظ على حفظ `QuizResultModel` و`modeName` القديم كما هو (لا تغيير في صيغة البيانات).
- `QuizScreen`: عند `QuizCompleted` مرّر `missedCards: state.missedCards` في `QuizResultsArgs`. لا تعرض زر المراجعة إذا كانت فارغة.
- `QuizResultsScreen`: إذا `args.missedCards.isNotEmpty` اعرض زر `AppSecondaryButton(label: 'results.review_mistakes'.tr(), ...)` قبل زر الإعادة/الرئيسية، ينتقل:
  ```dart
  context.goNamed(
    RouteNames.study,
    extra: StudyRouteArgs(cardIds: args.missedCards.map((c) => c.id).toList(), dueOnly: false),
  );
  ```
- `AppRouter` study branch:
  - يمرّر `initialCardIds: args?.cardIds ?? const []` إلى `StudyScreen`.
  - أعطِ `StudyScreen` `key: ValueKey('study-${args?.cardIds?.join(',') ?? ''}')` (أو أعد التهيئة عند تغيّر القائمة) لضمان عمل الجلسة الجديدة عند إعادة استخدام الـ branch.
- `StudyCubit`: `_initialCardIds` تطبَّق في `_applyFilters`؛ عند `restartSession` تبقى الفلترة؛ إذا كانت القائمة فارغة تُعامل كعدم وجود فلتر.
- `StudyScreen`: انسخ `initialCardIds` في `initState` ومرّرها إلى `StudyCubit`؛ أكمل `dispose` للـ `FlipCardPlusController` و`StudyCubit` إذا لم يكونا مُنفَّذين.

**Steps (TDD):**
- [ ] أضف اختبارات في `test/quiz_cubit_test.dart`: سيناريو إجابة خاطئة ثم صحيحة (باستخدام `emitAdvanceNext` لتجاوز المؤقت) → `QuizCompleted.missedCards` تحتوي البطاقة الخاطئة فقط؛ سيناريو `emitSkipCard` → تحتوي البطاقة المتخطاة.
- [ ] أنشئ `test/study_cubit_test.dart`: 3 بطاقات مع `initialCardIds: ['a']` و`initialDueOnly: false` → الـ deck بطاقة واحدة فقط؛ بعد `restartSession` يبقى الفلتر؛ مع `cardIds` فارغة يعود كل شيء.
- [ ] أنشئ `test/quiz_results_review_test.dart`: مع `missedCards` غير فارغة يظهر زر `results.review_mistakes` والضغط عليه يصل إلى مسار `/study` مع `extra` يحمل `cardIds` الصحيحة؛ مع `missedCards` فارغة لا يظهر الزر.
- [ ] نفّذ التعديلات حتى تمر الاختبارات.
- [ ] `dart format . && flutter analyze && flutter test`.
- [ ] Commit + push: `feat: review missed quiz cards in focused study`.

---

## Task 9 — التحقق النهائي

**Files:** أي إصلاحات أخيرة فقط.

**Steps:**
- [ ] `dart format .` ثم `git diff --exit-code` (لا تنسيق متبقٍ).
- [ ] `flutter analyze` (صفر issues).
- [ ] `flutter test` (كل الاختبارات تمر).
- [ ] تحقق من تطابق مفاتيح `en.json` و`ar.json` وعدم وجود نصوص صلبة في الشاشات النشطة (grep سريع).
- [ ] تحقق يدوي/آلي سريع من: تبديل الثيم (system/light/dark)، تغيير اللغة، تعديل الهدف اليومي، نسخ/مشاركة/استيراد نسخة احتياطية، الانتقال من نتائج الاختبار إلى مراجعة الأخطاء.
- [ ] إذا لزم إصلاح: commit + push برسالة `fix: final qa polish`. إن لم يلزم، أبلغ المستخدم بالنتائج وفرع `feat/ui-rebuild` الجاهز للدمج.
