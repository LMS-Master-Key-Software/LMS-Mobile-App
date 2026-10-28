# تقرير التقاط الشاشات

- مجموعة الالتقاط السابقة: iPhone 16 Pro simulator (iOS)، التُقطت عبر Flutter integration test / `flutter drive`.
- التحقق الحالي الإضافي: لقطة مباشرة من iPhone 16 Pro simulator بعد تشغيل `com.example.cources`: [`current_simulator_notifications_demo_fixture.png`](screenshots/current_simulator_notifications_demo_fixture.png), 1206×2622.
- عدد ملفات PNG الموجودة الآن: **65**. تشمل ملفات الحالات الإضافية واللقطة الجديدة، لذلك لا يساوي هذا العدد عدد الشاشات المختلفة.
- تغطية المسارات في سجل الالتقاط السابق: شاشات الإنتاج في الجرد **50**؛ صور المسارات الافتراضية **50**؛ مسارات بلا صورة **0**. هذا يوثق فتح route والتقاطه، وليس صحة كل تفاعل أو تكامل API.
- الصور من Flutter renderer الفعلي؛ مستخدم وحالة مرشح محليان للاختبار. لا اتصال بخادم إنتاج ولا بيانات مستخدمين حقيقيين. اللقطة الجديدة تعرض عناصر إشعار نموذجية، وليست إشعارات خادم.
- ملفات الصور المعروفة صالحة PNG؛ لا تستخدم الصور كدليل على استجابة backend أو entitlement فعلي.
- الصور التي تُظهر محتوى مرشح/مقرر/اختبار موسومة `fixture` في الاسم. Firebase login لم يُنفّذ بحساب حقيقي؛ هوية fake auth provider في test فقط.
- التغطية هنا هي **capture على route** وليست إثباتًا لصحة كل زر أو API. حالات loading/error/empty/unauthorized لا تُعد ملتقطة إلا إذا وُجد ملف مستقل موسوم بالحالة.

## الشاشات التي لم تُلتقط

لا توجد شاشة من الـ50 بدون ملف PNG؛ يلزم فحص الصور بصريًا قبل اعتماد التغطية الوظيفية.

## فحص الملفات

| File | Size |
|---|---|
| `current_simulator_notifications_demo_fixture.png` | 1206×2622 |
| `S001_document_verification_fixture_default.png` | 1206×2622 |
| `S002_candidate_profile_fixture_default.png` | 1206×2622 |
| `S003_profile_review_fixture_default.png` | 1206×2622 |
| `S004_verification_status_fixture_default.png` | 1206×2622 |
| `S005_candidate_welcome_fixture_default.png` | 1206×2622 |
| `S006_forgot_password_fixture_default.png` | 1206×2622 |
| `S007_login_fixture_default.png` | 1206×2622 |
| `S008_onboarding_fixture_default.png` | 1206×2622 |
| `S009_change_password_fixture_default.png` | 1206×2622 |
| `S010_reset_password_fixture_default.png` | 1206×2622 |
| `S011_signup_fixture_default.png` | 1206×2622 |
| `S012_splash_fixture_default.png` | 1206×2622 |
| `S013_verify_email_fixture_default.png` | 1206×2622 |
| `S014_dental_home_tab_fixture_default.png` | 1206×2622 |
| `S015_dental_level_tab_fixture_default.png` | 1206×2622 |
| `S016_dental_learning_tab_fixture_default.png` | 1206×2622 |
| `S017_dental_discussions_tab_fixture_default.png` | 1206×2622 |
| `S018_dental_profile_tab_fixture_default.png` | 1206×2622 |
| `S019_dental_dashboard_fixture_default.png` | 1206×2622 |
| `S020_learning_history_fixture_default.png` | 1206×2622 |
| `S021_level_library_fixture_default.png` | 1206×2622 |
| `S022_course_details_fixture_default.png` | 1206×2622 |
| `S023_my_level_fixture_default.png` | 1206×2622 |
| `S024_content_protection_fixture_default.png` | 1206×2622 |
| `S025_lecture_details_fixture_default.png` | 1206×2622 |
| `S026_player_fixture_default.png` | 1206×2622 |
| `S026_player_fullscreen_fixture_default.png` | 1206×2622 |
| `S027_lecture_quiz_fixture_default.png` | 1206×2622 |
| `S028_quiz_result_fixture_default.png` | 1206×2622 |
| `S029_course_conversation_fixture_default.png` | 1206×2622 |
| `S030_lecture_ask_fixture_default.png` | 1206×2622 |
| `S031_ask_detail_fixture_default.png` | 1206×2622 |
| `S032_ask_compose_fixture_default.png` | 1206×2622 |
| `S033_announcements_fixture_default.png` | 1206×2622 |
| `S034_announcement_detail_fixture_default.png` | 1206×2622 |
| `S035_notifications_fixture_default.png` | 1206×2622 |
| `S036_notification_detail_fixture_default.png` | 1206×2622 |
| `S037_notification_settings_fixture_default.png` | 1206×2622 |
| `S038_about_academy_fixture_default.png` | 1206×2622 |
| `S039_auth_required_fixture_default.png` | 1206×2622 |
| `S040_device_info_fixture_default.png` | 1206×2622 |
| `S041_legal_privacy_fixture_default.png` | 1206×2622 |
| `S041_legal_terms_fixture_default.png` | 1206×2622 |
| `S042_account_deletion_fixture_default.png` | 1206×2622 |
| `S043_edit_profile_fixture_default.png` | 1206×2622 |
| `S044_account_settings_fixture_default.png` | 1206×2622 |
| `S045_help_support_fixture_default.png` | 1206×2622 |
| `S046_contact_support_fixture_default.png` | 1206×2622 |
| `S047_faq_fixture_default.png` | 1206×2622 |
| `S048_application_status_fixture_default.png` | 1206×2622 |
| `S049_update_required_fixture_default.png` | 1206×2622 |
| `S050_unknown_route_fixture_default.png` | 1206×2622 |

## صور متطابقة البصمة

- `S012_splash_fixture_default.png` = `S019_dental_dashboard_fixture_default.png`؛ راجع إعادة التوجيه أو الحالة المتشابهة.
