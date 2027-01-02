# Revio — مواصفات إعادة بناء الواجهة والتحسينات

**التاريخ:** 2026-01-02
**المستودع:** `/home/uzumaki/Development/Flutter/Revio`

## الهدف

إكمال وإصلاح إعادة بناء واجهة Revio الموجودة كتغييرات غير مُلتزَمة في الفرع الحالي، مع الحفاظ على هوية الألوان الحالية وتصحيح الفجوات التالية:

- دعم كامل لسمات `dark / light / system`.
- دعم العربية والإنجليزية عبر `easy_localization` بدون نصوص صلبة في الشاشات النشطة.
- استخدام `GoRouter` مع مسارات وأسماء ووسائط و`StatefulShellRoute`.
- توحيد استخدام مقاسات ومسافات وخطوط التطبيق الموجودة في `AppSizes` / `AppSpacing` / `AppTextStyles`.
- شريط تنقل متجاوب: `NavigationBar` على الهاتف و`NavigationRail` على الشاشات الأوسع مع إبقاء الـ Drawer.
- تصغير أزرار CTA في الرئيسية (`ابدأ المراجعة` و`الاختبار`) وإزالة الظل الملوّن.
- ترقية الحزم إلى أحدث إصدارات مستقرة وإزالة تحذيرات `flutter analyze`.
- إصلاح تصدير/استيراد النسخة الاحتياطية ليكون موثوقًا وقابلًا للتحقق والاسترجاع.
- إضافة ميزتين: هدف مراجعة يومي قابل للتخصيص، ومراجعة أخطاء الاختبار في جلسة مذاكرة مركّزة.

## القيود العامة

- لا نغيّر لوحة الألوان الحالية تغييرًا جوهريًا؛ نكتفي بتحسينات خفيفة للاتساق والتباين.
- لا نستبدل `flutter_bloc` أو `hive_ce` أو `fsrs` أو `go_router` أو `material_ui`.
- نحافظ على التغييرات الحالية غير المُلتزَمة في checkout الرئيسي ولا نكتب فوقها.
- أي عمل تنفيذي يتم في Git worktree معزول، مع commits صغيرة مدفوعة إلى `origin`.
- كل نص جديد يضاف إلى `assets/translations/en.json` و`ar.json` مع تطابق المفاتيح.
- نستخدم `EdgeInsetsDirectional` و`AlignmentDirectional` ونختبر RTL/LTR والأحجام 360px و840px+.

## الافتراضات المفتوحة

- ملف المقاسات/المسافات/الـ cubic النهائي الذي قد يرسله المستخدم لم يصل بعد؛ نعتمد الموجود حاليًا في `lib/core/theming/` كمرجع، ونستبدله إذا أُرسل الملف قبل التنفيذ.
- التغييرات الحالية غير المُلتزَمة تُعامل كأساس (baseline) وتُنقل إلى الـ worktree دون حذفها من الـ checkout الأصلي.

## قرارات التصميم

### 1. الحزم والنظافة

- ترقية: `cupertino_ui ^1.1.8`, `hive_ce_flutter ^2.8.0`, `build_runner ^2.17.2`, `hive_ce_generator ^1.13.3`.
- إضافة: `crypto ^3.0.8` (checksum)، `share_plus ^13.3.1` (مشاركة النسخة الاحتياطية).
- إعادة تسمية حزمة Dart إلى `revio` لإزالة تحذير `package_names` وتحديث الاستيرادات.
- إزالة 35 ملفًا ميتًا غير قابل للوصول من `lib/main.dart` (قائمة محددة في الخطة) بعد التأكد من عدم وجود مراجع.
- إزالة `unnecessary_import` واستخدام `?headerTrailing` في `app_sheet.dart`.

### 2. التفضيلات

- `AppState` immutable واحد يحتوي `themeMode` و`dailyGoal`.
- `AppCubit` يقرأ ويكتب `theme_mode` و`daily_goal` في `app_settings_box`.
- `dailyGoalOptions = [10, 20, 30, 50]` والافتراضي `20`.
- شاشة الإعدادات تستخدم `SegmentedButton<ThemeMode>` بالخيارات: النظام/فاتح/داكن، و`SegmentedButton<int>` للهدف اليومي.
- الرئيسية تقرأ الهدف من `AppCubit` وتعرضه في `HomeDailyGoalCard`.

### 3. النسخ الاحتياطي والاسترجاع

- صيغة `revio.backup` مع:
  - `format: "revio.backup"`, `formatVersion: 2`, `schemaVersion: 1`, `appVersion`, `exportedAtUtc`, `payload`, `checksum: "sha256:<hex>"`.
  - checksum يُحسب على JSON قانوني (مفاتيح مرتبة أبجديًا) لمحتوى `payload`.
- البيانات المشمولة: البطاقات، حالة FSRS كاملة (بما فيها `__reviewed_days__` وعدّادات اليوم)، التصنيفات المخصصة والمحذوفة، وسجل الاختبارات.
- ترتيب التحقق: قابل للقراءة → تنسيقنا → الإصدار مدعوم → checksum → schema ليس أحدث من التطبيق → صحة الحقول.
- وضعان للاسترجاع:
  - `merge`: إضافة فقط؛ العناصر الموجودة بنفس المعرّف تبقى كما هي، والتصنيفات/الأيام تُدمج بلا تكرار.
  - `replace`: استبدال كامل بعد تأكيد المستخدم.
- الاسترجاع ذرّي: نأخذ لقطة قبل التعديل، وعند أي فشل نعيد اللقطة ثم نرمي خطأ مُصنّف.
- واجهة الإعدادات: زر نسخ، زر مشاركة عبر `BackupShareGateway` قابل للحقن، واستيراد عبر لصق JSON مع اختيار الوضع ورسائل أخطاء مترجمة.
- بعد الاسترجاع: تحديث `GetAllCardsCubit` و`QuizHistoryCubit`.

### 4. التنقل المتجاوب

- `< 600px`: `NavigationBar` سفلي + Drawer.
- `600–1199px`: `NavigationRail` مضغوط + Drawer.
- `>= 1200px`: `NavigationRail` موسّع + Drawer.
- استخراج `AppNavigationFrame` قابل للاختبار، ويستخدمه `AppShellScaffold`.

### 5. ميزة مراجعة الأخطاء

- `QuizCompleted` يحمل `missedCards` (الأخطاء + الأسئلة المتخطاة).
- `QuizResultsArgs.missedCards` يُمرَّر من `QuizScreen`.
- زر `results.review_mistakes` يظهر فقط عند وجود أخطاء، وينتقل إلى `/study` مع `StudyRouteArgs(cardIds: [...], dueOnly: false)`.
- `StudyCubit` يدعم فلترة `initialCardIds`، و`AppRouter` يعيد إنشاء `StudyScreen` بمفتاح مناسب عند تغيّر القائمة.

### 6. تسمية أنماط الاختبار

- دالة `localizedQuizModeName(String modeName)` تحوّل القيم القديمة `Multiple Choice` / `Smart Typing` (والجديدة `multiple_choice` / `smart_typing`) إلى `quiz.mode_mcq` / `quiz.mode_typing`.
- تُستخدم في سجل الاختبارات وبطاقة نتائج الاختبار.

## غير المستهدف

- إعادة تصميم لوحة الألوان أو استبدال Material 3.
- إضافة قاعدة بيانات أو مزامنة سحابية.
- تغيير منطق FSRS أو `AnswerMatcher`.
- إضافة منصات جديدة.

## معايير القبول

- `flutter analyze` بدون أي issues.
- `flutter test` يمر بالكامل (بما فيها الاختبارات الجديدة).
- تطابق مفاتيح الترجمة بين `en.json` و`ar.json` وعدم وجود نصوص صلبة في الشاشات النشطة.
- اختبارات النسخ الاحتياطي تثبت: round-trip، كشف التلاعب، رفض الإصدار الأحدث، merge/replace، والـ rollback عند الفشل.
- اختبارات الاستجابة تثبت ظهور `NavigationBar` على 390px و`NavigationRail` على 900px و1300px دون overflow.
- زرّا الرئيسية بارتفاع مضغوط (40) بدون ظل ملوّن.
- اختبارات مراجعة الأخطاء تثبت انتقال البطاقات الخاطئة/المتخطاة إلى جلسة المذاكرة.
