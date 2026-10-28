# نظرة عامة على Master Key Academy

## ما هو التطبيق؟

تطبيق Flutter لطلاب وخريجي طب الأسنان الذين يتابعون محاضرات مسجلة للتحضير لمسارات fellowship. رحلة المرشح: حساب Firebase، ملف شخصي ووثيقة للتحقق، قرار موافقة من الإدارة، ثم تفعيل مقررات فردية داخل Level 1 أو Level 2. لكل محاضرة تشغيل واختبار وأسئلة Ask، ولكل مقرر محادثة عامة. الإشعارات، التقدم والحساب موجودة كواجهات، ومعظم بياناتها الحية تنتظر Backend.

## المعمارية الحالية

- Flutter Android/iOS؛ بنية `feature-first clean` مع `BLoC/Cubit` و`GoRouter` مركزي في `lib/src/routing/app_router.dart`؛ `easy_localization` عربي/إنجليزي وتصميم Light Mode.
- الدخول الفعلي في مسار التطبيق عبر `AuthRepositoryImpl` و`FirebaseAuthDataSource` و`SessionBloc`، لا Laravel Auth. HTTP عبر Dio المشترك، Firebase ID token، وعقود `CandidateApiGateway` المقترحة.
- `CandidateCubit` يحفظ سيناريوهات debug وتقدمًا محليًا؛ `DentalAccessGate` يفحص حالة المرشح والمقرر محليًا للعرض. في real لا يجوز لهذه الحالة أن تحل محل تفويض Laravel.
- release يختار API حقيقيًا ويفشل بوضوح عند غياب URL صالح؛ لا fallback إلى `DentalCatalog` التعليمي. المسارات القديمة للمقررات/الدراسة تُحوّل إلى maintenance، وواجهات debug لا تُسجّل في release.

## الحالة الحالية بالأرقام

- **103** واجهات Flutter موثقة: **50** ضمن نطاق الإصدار، **45** legacy، **8** debug. تحتوي الـ50 على واجهات واجهة محلية ناجحة وأخرى mock/محجوبة؛ العدد ليس عدد ميزات إنتاج مكتملة.
- **45** عقد HTTP مرشح مقترح في المصدر، **0** endpoint مرشح حي تم التحقق منه في هذا المستودع.
- التقرير السابق سجل `flutter analyze` دون مشكلات و99 اختبارًا ناجحًا و4 اختبارات انتقال قديمة فاشلة. لم تُشغّل اختبارات لهذا العمل الوثائقي.

## المكتمل فعليًا

- مسار تسجيل الدخول/التسجيل/استعادة كلمة المرور وبقاء الجلسة وتسجيل الخروج مبني على Firebase SDK في Flutter. الحفاظ عليه مطلوب؛ نجاح إعداد Firebase في staging يحتاج تحقق تشغيلي منفصل.
- نماذج المرشح والوثيقة، بوابة استحقاق مقرر فردي، مشغل/اختبار/Ask/محادثة تعليمية محلية، إشعارات وإعدادات ودعم لها شاشات ومسارات. هذه شواهد Flutter/UI، وليست دليل API إنتاج.
- العقود وDTO وأخطاء HTTP والمساعد الخاص بالرفع وحقن التوكن موجودة. طلب الدعم وإعادة ضبط الجهاز يمران بعقد API في real، مع إقرار محلي واضح في debug.

## ما بقي على Flutter وما بقي على Backend

| Flutter | Backend |
|---|---|
|وصل قوائم المقررات والمحاضرات والتقدم والفيديو والاختبار والنقاش والإشعارات بعقود معتمدة، وحالات loading/empty/error.|نفّذ مرشح/وثيقة/مراجعة/استحقاق مقرر فردي، تفويض وسائط، تقييم اختبار، نقاش، إشعار، جهاز، دعم وحذف.|
|اختبر التنقل والصلاحيات مباشرة وحدث اختبارات الضيف القديمة دون تغيير سياسة الدخول.|تحقق Firebase ID token، صلاحيات كل طلب، جهاز واحد، جلسة، وسجلات مراجعة/أخطاء موحدة.|
|اعتمد نصوص قانونية وإصدار التطبيق، ثم QA على أجهزة Android/iOS.|وفّر OpenAPI وstaging وfixtures وسياسات وثائق وفيديو ومحاولات واحتفاظ.|

## رحلة المرشح وعقد الانتقال

| الخطوة | الشاشة (ID) | الموجود | البيانات والعائق | النجاح/الفشل المتوقع |
|---|---|---|---|---|
| Splash/Onboarding | S012/S008 | محدد بدء وتعريف محلي | جلسة Firebase/تفضيل أول تشغيل | الدخول أو التعريف؛ خطأ جلسة واضح |
| Sign Up/Login | S011/S007 | Firebase SDK ومسارات قائمة | مشروع Firebase وإعداد الروابط | هوية صالحة أو رسالة تحقق/خطأ |
| Email Verification | S013 | إرسال/تطبيق action code | Firebase email link | تحديث emailVerified أو بقاء الحساب غير موثق |
| Profile | S002/S003 | نموذج ومراجعة محلية/adapter | GET/PATCH profile | حفظ مؤكد أو 422 وفشل واضح |
| Document | S001 | اختيار وmultipart/محاكاة | POST/PUT document + GET status | pending بعد استجابة/رفض ومراجعة |
| Admin approval | S004 | شاشة حالات | قرار admin عبر GET verification | approved/assigned أو rejected مع سبب |
| Course activation | S015/S021/S022 | بوابة استحقاق محلية | GET entitlements + course/lectures | مقرر مفعل فقط أو 403/مقفل |
| Lecture/video | S025/S026 | معلومات ومشغل محاكاة | تفويض HLS وموقع استئناف | تشغيل/انتهاء/خطأ تصريح |
| Quiz/result | S027/S028 | أسئلة/نتيجة تجريبية | GET quiz, POST/GET attempts | درجة خادم/فشل/حد محاولات |
| Progress | S016/S020 | حالة محلية | GET/PUT progress | استئناف عبر الجلسات أو خطأ حفظ |
| Discussions | S029–S032 | Ask ومحادثة محلية | GET/POST/reports ومراجعة | إرسال مع moderation أو رفض |
| Notifications | S033–S037 | mock debug؛ real غير متاح | feed/read/preferences/push | قائمة حقيقية أو empty/error |
| Profile/settings/logout | S018/S040/S042–S047 | روابط وإعدادات وFirebase logout | device/settings/support/delete | إعدادات مؤكدة أو رفض/جلسة منتهية |

## أين تجد التفاصيل؟

- [دليل كل شاشة](COMPLETE_SCREEN_CATALOG.md)؛ [الأفعال والفجوات](SCREEN_ACTIONS_AND_GAPS.md)؛ [تسليم endpoints](BACKEND_ENDPOINT_HANDOFF.md)؛ [المهام المتبقية](PROJECT_REMAINING_WORK.md).
- المستندات القديمة `FINAL_SCREEN_AUDIT.md` و`MASTER_BACKEND_API_SPEC.md` مرجع تاريخي؛ ما في هذه الحزمة يثبت التغييرات الأخيرة في الدعم، التفضيلات، والبيانات التجريبية في real.
