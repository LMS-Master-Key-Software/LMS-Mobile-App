# خريطة الشاشة وواجهات API — Master Key Academy

المصدر: `COMPLETE_SCREEN_CATALOG.md` و`BACKEND_ENDPOINT_HANDOFF.md` وصور Flutter الفعلية في هذه الحزمة. جميع مسارات `/v1` أدناه **PROPOSED_REQUIRED**؛ لا يوجد endpoint Laravel مُتحقَّق منه. الصور الموسومة `fixture` تستخدم هوية وحالة محلية للاختبار فقط.

الشاشات الإنتاجية: **50**؛ الملتقطة: **50**؛ بلا صورة: **0**. صور PNG الصالحة: **52**.

| ID | الشاشة | المسار | الحالة | الصورة |
|---|---|---|---|---|
| S001 | التحقق من المستند / Document Verification | `/dental/document` | `PARTIAL` | [صورة](screenshots/S001_document_verification_fixture_default.png) |
| S002 | الملف الشخصي للمرشح / Candidate Profile | `/dental/profile` | `PARTIAL` | [صورة](screenshots/S002_candidate_profile_fixture_default.png) |
| S003 | مراجعة الملف الشخصي / Candidate Profile Review | `/dental/profile/review` | `MOCK_ONLY` | [صورة](screenshots/S003_profile_review_fixture_default.png) |
| S004 | حالة التحقق / Verification Status | `/dental/verification` | `MOCK_ONLY` | [صورة](screenshots/S004_verification_status_fixture_default.png) |
| S005 | ترحيب المرشح / Candidate Welcome | `/dental/welcome` | `MOCK_ONLY` | [صورة](screenshots/S005_candidate_welcome_fixture_default.png) |
| S006 | نسيت كلمة المرور / Forgot Password | `/forgot-password` | `COMPLETE` | [صورة](screenshots/S006_forgot_password_fixture_default.png) |
| S007 | تسجيل الدخول / Login | `/login` | `COMPLETE` | [صورة](screenshots/S007_login_fixture_default.png) |
| S008 | التعريف الأولي / Onboarding | `/onboarding` | `COMPLETE` | [صورة](screenshots/S008_onboarding_fixture_default.png) |
| S009 | تغيير كلمة المرور / Change Password | `/profile/change-password` | `COMPLETE` | [صورة](screenshots/S009_change_password_fixture_default.png) |
| S010 | إعادة تعيين كلمة المرور / Reset Password | `/reset-password` | `COMPLETE` | [صورة](screenshots/S010_reset_password_fixture_default.png) |
| S011 | إنشاء حساب / Signup | `/signup` | `COMPLETE` | [صورة](screenshots/S011_signup_fixture_default.png) |
| S012 | شاشة البداية / Splash | `/splash` | `COMPLETE` | [صورة](screenshots/S012_splash_fixture_default.png) |
| S013 | تأكيد البريد الإلكتروني / Verify Email | `/verify-email` | `COMPLETE` | [صورة](screenshots/S013_verify_email_fixture_default.png) |
| S014 | الرئيسية السنية / Dental Home | `/` (tab 1)` | `MOCK_ONLY` | [صورة](screenshots/S014_dental_home_tab_fixture_default.png) |
| S015 | مستواي في التبويبات / Dental Level | `/` (tab 2)` | `MOCK_ONLY` | [صورة](screenshots/S015_dental_level_tab_fixture_default.png) |
| S016 | تعلمي في التبويبات / Dental Learning | `/` (tab 3)` | `MOCK_ONLY` | [صورة](screenshots/S016_dental_learning_tab_fixture_default.png) |
| S017 | النقاشات في التبويبات / Dental Discussions | `/` (tab 4)` | `MOCK_ONLY` | [صورة](screenshots/S017_dental_discussions_tab_fixture_default.png) |
| S018 | الملف الشخصي في التبويبات / Dental Profile | `/` (tab 5)` | `MOCK_ONLY` | [صورة](screenshots/S018_dental_profile_tab_fixture_default.png) |
| S019 | لوحة المرشح / Dental Dashboard | `/dental/dashboard` | `MOCK_ONLY` | [صورة](screenshots/S019_dental_dashboard_fixture_default.png) |
| S020 | سجل التعلم السني / Dental Learning History | `/dental/learning-history` | `MOCK_ONLY` | [صورة](screenshots/S020_learning_history_fixture_default.png) |
| S021 | مكتبة المستوى / Level Library | `/dental/level/:level` | `MOCK_ONLY` | [صورة](screenshots/S021_level_library_fixture_default.png) |
| S022 | تفاصيل المقرر السني / Dental Module | `/dental/module/:id` | `MOCK_ONLY` | [صورة](screenshots/S022_course_details_fixture_default.png) |
| S023 | مستواي / My Level | `/dental/my-level` | `MOCK_ONLY` | [صورة](screenshots/S023_my_level_fixture_default.png) |
| S024 | إشعار حماية المحتوى / Content Protection | `/dental/content-protection` | `UI_ONLY` | [صورة](screenshots/S024_content_protection_fixture_default.png) |
| S025 | تفاصيل المحاضرة / Dental Lecture | `/dental/module/:module/lecture/:lecture` | `MOCK_ONLY` | [صورة](screenshots/S025_lecture_details_fixture_default.png) |
| S026 | مشغل المحاضرة / Dental Player | `/dental/module/:module/lecture/:lecture/player, /dental/module/:module/lecture/:lecture/fullscreen` | `MOCK_ONLY` | [صورة](screenshots/S026_player_fixture_default.png), [صورة](screenshots/S026_player_fullscreen_fixture_default.png) |
| S027 | اختبار المحاضرة / Dental Quiz | `/dental/module/:module/lecture/:lecture/quiz` | `MOCK_ONLY` | [صورة](screenshots/S027_lecture_quiz_fixture_default.png) |
| S028 | نتيجة اختبار المحاضرة / Dental Quiz Result | `/dental/module/:module/lecture/:lecture/quiz/result` | `MOCK_ONLY` | [صورة](screenshots/S028_quiz_result_fixture_default.png) |
| S029 | محادثة المقرر / Dental Conversation | `/dental/module/:id/conversation` | `MOCK_ONLY` | [صورة](screenshots/S029_course_conversation_fixture_default.png) |
| S030 | أسئلة المحاضرة / Dental Ask | `/dental/module/:module/lecture/:lecture/ask` | `MOCK_ONLY` | [صورة](screenshots/S030_lecture_ask_fixture_default.png) |
| S031 | تفاصيل سؤال المحاضرة / Dental Ask Detail | `/dental/module/:module/lecture/:lecture/ask/:post` | `MOCK_ONLY` | [صورة](screenshots/S031_ask_detail_fixture_default.png) |
| S032 | كتابة سؤال للمحاضرة / Dental Ask Compose | `/dental/module/:module/lecture/:lecture/ask/compose` | `MOCK_ONLY` | [صورة](screenshots/S032_ask_compose_fixture_default.png) |
| S033 | الإعلانات / Dental Announcements | `/dental/announcements` | `BACKEND_BLOCKED` | [صورة](screenshots/S033_announcements_fixture_default.png) |
| S034 | تفاصيل الإعلان / Dental Announcement Detail | `/dental/announcements/:id` | `BACKEND_BLOCKED` | [صورة](screenshots/S034_announcement_detail_fixture_default.png) |
| S035 | الإشعارات / Notifications | `/notifications` | `BACKEND_BLOCKED` | [صورة](screenshots/S035_notifications_fixture_default.png) |
| S036 | تفاصيل الإشعار / Notification Detail | `/notifications/:id` | `BACKEND_BLOCKED` | [صورة](screenshots/S036_notification_detail_fixture_default.png) |
| S037 | تفضيلات الإشعارات / Notification Settings | `/profile/notifications` | `PARTIAL` | [صورة](screenshots/S037_notification_settings_fixture_default.png) |
| S038 | عن الأكاديمية / About Academy | `/about` | `UI_ONLY` | [صورة](screenshots/S038_about_academy_fixture_default.png) |
| S039 | طلب تسجيل الدخول / Auth Required | `/auth-required` | `UI_ONLY` | [صورة](screenshots/S039_auth_required_fixture_default.png) |
| S040 | الجهاز المسجل / Device Info | `/dental/device` | `BACKEND_BLOCKED` | [صورة](screenshots/S040_device_info_fixture_default.png) |
| S041 | المستند القانوني / Legal Document | `/legal/terms, /legal/privacy` | `UI_ONLY` | [صورة](screenshots/S041_legal_privacy_fixture_default.png), [صورة](screenshots/S041_legal_terms_fixture_default.png) |
| S042 | حذف الحساب / Account Deletion | `/profile/delete-account` | `PARTIAL` | [صورة](screenshots/S042_account_deletion_fixture_default.png) |
| S043 | تعديل الملف الشخصي / Edit Profile | `/profile/edit` | `PARTIAL` | [صورة](screenshots/S043_edit_profile_fixture_default.png) |
| S044 | إعدادات الحساب / Account Settings | `/profile/settings` | `PARTIAL` | [صورة](screenshots/S044_account_settings_fixture_default.png) |
| S045 | المساعدة والدعم / Help Support | `/support` | `UI_ONLY` | [صورة](screenshots/S045_help_support_fixture_default.png) |
| S046 | التواصل مع الدعم / Contact Support | `/support/contact` | `PARTIAL` | [صورة](screenshots/S046_contact_support_fixture_default.png) |
| S047 | الأسئلة الشائعة / Faq | `/support/faq` | `UI_ONLY` | [صورة](screenshots/S047_faq_fixture_default.png) |
| S048 | حالة التطبيق / Application Status | `/status/:issue` | `PARTIAL` | [صورة](screenshots/S048_application_status_fixture_default.png) |
| S049 | تحديث مطلوب / Update Required | `/update-required` | `UI_ONLY` | [صورة](screenshots/S049_update_required_fixture_default.png) |
| S050 | صفحة غير معروفة / Unknown Route | `unmatched URL (errorBuilder)` | `COMPLETE` | [صورة](screenshots/S050_unknown_route_fixture_default.png) |

## S001 — التحقق من المستند / Document Verification

- **المسار:** `/dental/document` · **المصدر:** `lib/src/features/dental/presentation/screens/candidate_screens.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `PARTIAL`.
- **الصورة الفعلية:** [`S001_document_verification_fixture_default.png`](screenshots/S001_document_verification_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** جمع دليل الهوية أو الدراسة قبل قرار المراجع. الوصول: من مراجعة الملف S003 أو حالة الرفض S004.
- **تفاعل المستخدم:** اختيار ملف PDF/صورة ← يفتح منتقي الملفات ويحفظ الاسم/البايتات محليًا؛ رفع/استبدال ← محاكاة في debug أو multipart عبر CandidateApiGateway في real ثم تحديث الحالة؛ إلغاء/إعادة المحاولة ← يلغي CancelToken أو يعيد قراءة حالة التحقق.
- **مصدر البيانات الفعلي:** File picker + CandidateApiGateway / local simulation. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `POST/PUT /v1/candidate/verification/document; GET /v1/candidate/verification`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** مطابقة مخطط الرفع/الإلغاء/التحديث ورسائل 422 و413 و415 مع API الحقيقي. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/verification`` | — | `{status, assigned_level?, document_name?, rejection_reason?, reviewed_at?}` | Owner; reviewer/admin controls status and level |
| `PROPOSED_REQUIRED` | `POST` | ``/v1/candidate/verification/document`` | Multipart `document` | Verification object, normally `pending` | Owner; type/size validation; never approve on upload |
| `PROPOSED_REQUIRED` | `PUT` | ``/v1/candidate/verification/document`` | Multipart `document` | Verification object, normally `pending` | Owner; replacement/resubmission policy |

## S002 — الملف الشخصي للمرشح / Candidate Profile

- **المسار:** `/dental/profile` · **المصدر:** `lib/src/features/dental/presentation/screens/candidate_screens.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `PARTIAL`.
- **الصورة الفعلية:** [`S002_candidate_profile_fixture_default.png`](screenshots/S002_candidate_profile_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** استكمال بيانات المرشح الأساسية والاختيارية مع التحقق. الوصول: من ترحيب المرشح S005 أو إعدادات الحساب S044.
- **تفاعل المستخدم:** مراجعة الملف ← يتحقق من الاسم والبريد ثم يحفظ محليًا أو عبر CandidateBackendRepository.
- **مصدر البيانات الفعلي:** CandidateCubit + unverified candidate API adapter. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET/PATCH /v1/candidate/profile`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** مطابقة حقول التحقق وعرض أخطاء 422 وحالة حفظ الملف. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/profile`` | — | `{id, firebase_uid, name, email, phone?, education?}` | Owner only; bootstrap/current user |
| `PROPOSED_REQUIRED` | `PATCH` | ``/v1/candidate/profile`` | `{name, phone?, education?}` | Updated profile object | Owner; 422 field errors |

## S003 — مراجعة الملف الشخصي / Candidate Profile Review

- **المسار:** `/dental/profile/review` · **المصدر:** `lib/src/features/dental/presentation/screens/candidate_screens.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S003_profile_review_fixture_default.png`](screenshots/S003_profile_review_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** التأكد من بيانات الملف قبل تقديم الوثيقة. الوصول: بعد حفظ نموذج S002.
- **تفاعل المستخدم:** تعديل ← يعود إلى نموذج الملف؛ الاستمرار ← ينتقل إلى المستند.
- **مصدر البيانات الفعلي:** CandidateCubit. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/profile`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** جلب المسودة من الخادم بعد إعادة التشغيل قبل عرض المراجعة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/profile`` | — | `{id, firebase_uid, name, email, phone?, education?}` | Owner only; bootstrap/current user |
| `PROPOSED_REQUIRED` | `PATCH` | ``/v1/candidate/profile`` | `{name, phone?, education?}` | Updated profile object | Owner; 422 field errors |

## S004 — حالة التحقق / Verification Status

- **المسار:** `/dental/verification` · **المصدر:** `lib/src/features/dental/presentation/screens/candidate_screens.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S004_verification_status_fixture_default.png`](screenshots/S004_verification_status_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** إظهار not submitted/pending/approved/rejected والسبب المتاح. الوصول: بعد رفع S001 ومن لوحة المرشح S014 أو صفحة المستوى S023.
- **تفاعل المستخدم:** إعادة الإرسال ← يفتح شاشة المستند عند الرفض؛ فتح المستوى ← ينتقل لمسار المستوى حسب حالة CandidateCubit.
- **مصدر البيانات الفعلي:** CandidateCubit + unverified candidate snapshot. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/verification`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** ربط قرار المراجع والسبب والمستوى من GET؛ منع أي قرار ذاتي. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/verification`` | — | `{status, assigned_level?, document_name?, rejection_reason?, reviewed_at?}` | Owner; reviewer/admin controls status and level |

## S005 — ترحيب المرشح / Candidate Welcome

- **المسار:** `/dental/welcome` · **المصدر:** `lib/src/features/dental/presentation/screens/candidate_screens.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S005_candidate_welcome_fixture_default.png`](screenshots/S005_candidate_welcome_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** شرح الجهاز الواحد والانتقال إلى حساب المرشح. الوصول: من مسار الترحيب `/dental/welcome`؛ رابط المصدر داخل onboarding يحتاج تحقق.
- **تفاعل المستخدم:** إقرار الجهاز الواحد ← يغيّر مربع اختيار محليًا؛ إنشاء حساب/دخول ← ينتقل لمسار Firebase؛ بدء العرض ← سيناريو محلي في debug فقط.
- **مصدر البيانات الفعلي:** Local CandidateCubit. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** Demo entry can begin local candidate flow; production onboarding linkage needs validation. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **التكامل:** `NOT_REQUIRED` / محلي أو محتوى ثابت بحسب الشاشة؛ لا تختلق API لهذا العرض.

## S006 — نسيت كلمة المرور / Forgot Password

- **المسار:** `/forgot-password` · **المصدر:** `lib/src/features/auth/presentation/screens/forgot_password_screen.dart` · **الوحدة:** `auth` · **الحالة الحالية:** `COMPLETE`.
- **الصورة الفعلية:** [`S006_forgot_password_fixture_default.png`](screenshots/S006_forgot_password_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** طلب رابط استعادة كلمة المرور. الوصول: من رابط نسيت كلمة المرور في S007.
- **تفاعل المستخدم:** إرسال رابط الاستعادة ← يستخدم Firebase Auth SDK.
- **مصدر البيانات الفعلي:** Firebase Auth SDK. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `Firebase SDK`؛ حالة العقد Firebase SDK code path.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** لا إعادة بناء للمصادقة؛ فقط تحقق تكاملي/أجهزة عند توفر البيئة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **التكامل:** Firebase Auth SDK داخل التطبيق؛ لا Laravel endpoint مؤكد لهذه الشاشة.

## S007 — تسجيل الدخول / Login

- **المسار:** `/login` · **المصدر:** `lib/src/features/auth/presentation/screens/login_screen.dart` · **الوحدة:** `auth` · **الحالة الحالية:** `COMPLETE`.
- **الصورة الفعلية:** [`S007_login_fixture_default.png`](screenshots/S007_login_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** تسجيل دخول المرشح عبر Firebase. الوصول: من onboarding S008 أو S011 أو طلب المصادقة S039.
- **تفاعل المستخدم:** دخول ← يستخدم AuthBloc/Firebase؛ نسيت كلمة المرور/إنشاء حساب ← انتقال لمسارات المصادقة.
- **مصدر البيانات الفعلي:** Firebase Auth SDK. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `Firebase SDK`؛ حالة العقد Firebase SDK code path.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** لا إعادة بناء للمصادقة؛ فقط تحقق تكاملي/أجهزة عند توفر البيئة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **التكامل:** Firebase Auth SDK داخل التطبيق؛ لا Laravel endpoint مؤكد لهذه الشاشة.

## S008 — التعريف الأولي / Onboarding

- **المسار:** `/onboarding` · **المصدر:** `lib/src/features/onboarding/presentation/screens/onboarding_page.dart` · **الوحدة:** `onboarding` · **الحالة الحالية:** `COMPLETE`.
- **الصورة الفعلية:** [`S008_onboarding_fixture_default.png`](screenshots/S008_onboarding_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** تعريف المستخدم بواجهة التطبيق وتوجيهه للحساب. الوصول: بعد Splash S012 عند أول تشغيل.
- **تفاعل المستخدم:** التالي/تخطي ← يحفظ حالة التعريف ويتابع لمسار الدخول.
- **مصدر البيانات الفعلي:** SharedPreferences. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** لا عمل وظيفي مؤكد لهذه الشاشة بذاتها. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **التكامل:** `NOT_REQUIRED` / محلي أو محتوى ثابت بحسب الشاشة؛ لا تختلق API لهذا العرض.

## S009 — تغيير كلمة المرور / Change Password

- **المسار:** `/profile/change-password` · **المصدر:** `lib/src/features/auth/presentation/screens/change_password_screen.dart` · **الوحدة:** `auth` · **الحالة الحالية:** `COMPLETE`.
- **الصورة الفعلية:** [`S009_change_password_fixture_default.png`](screenshots/S009_change_password_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** تغيير كلمة مرور الحساب الحالي. الوصول: من إعدادات الحساب S044.
- **تفاعل المستخدم:** حفظ كلمة المرور الجديدة ← إعادة تحقق ثم تحديث عبر Firebase SDK.
- **مصدر البيانات الفعلي:** Firebase Auth SDK. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `Firebase SDK`؛ حالة العقد Firebase SDK code path.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** لا إعادة بناء للمصادقة؛ فقط تحقق تكاملي/أجهزة عند توفر البيئة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **التكامل:** Firebase Auth SDK داخل التطبيق؛ لا Laravel endpoint مؤكد لهذه الشاشة.

## S010 — إعادة تعيين كلمة المرور / Reset Password

- **المسار:** `/reset-password` · **المصدر:** `lib/src/features/auth/presentation/screens/reset_password_screen.dart` · **الوحدة:** `auth` · **الحالة الحالية:** `COMPLETE`.
- **الصورة الفعلية:** [`S010_reset_password_fixture_default.png`](screenshots/S010_reset_password_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** إكمال رابط إعادة التعيين الوارد من Firebase. الوصول: من action link بعد S006.
- **تفاعل المستخدم:** إعادة التعيين ← يعالج action code عبر Firebase SDK.
- **مصدر البيانات الفعلي:** Firebase Auth SDK. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `Firebase SDK`؛ حالة العقد Firebase SDK code path.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** لا إعادة بناء للمصادقة؛ فقط تحقق تكاملي/أجهزة عند توفر البيئة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **التكامل:** Firebase Auth SDK داخل التطبيق؛ لا Laravel endpoint مؤكد لهذه الشاشة.

## S011 — إنشاء حساب / Signup

- **المسار:** `/signup` · **المصدر:** `lib/src/features/auth/presentation/screens/signup_screen.dart` · **الوحدة:** `auth` · **الحالة الحالية:** `COMPLETE`.
- **الصورة الفعلية:** [`S011_signup_fixture_default.png`](screenshots/S011_signup_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** إنشاء حساب Firebase مع عرض سياسة الجهاز. الوصول: من S005 أو رابط الإنشاء في S007.
- **تفاعل المستخدم:** إنشاء الحساب ← تحقق حقول وسياسة الجهاز ثم Firebase SDK؛ الدخول ← يفتح شاشة الدخول.
- **مصدر البيانات الفعلي:** Firebase Auth SDK. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `Firebase SDK`؛ حالة العقد Firebase SDK code path.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** لا إعادة بناء للمصادقة؛ فقط تحقق تكاملي/أجهزة عند توفر البيئة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **التكامل:** Firebase Auth SDK داخل التطبيق؛ لا Laravel endpoint مؤكد لهذه الشاشة.

## S012 — شاشة البداية / Splash

- **المسار:** `/splash` · **المصدر:** `lib/src/features/splash/presentation/screens/splash_screen.dart` · **الوحدة:** `splash` · **الحالة الحالية:** `COMPLETE`.
- **الصورة الفعلية:** [`S012_splash_fixture_default.png`](screenshots/S012_splash_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** اختيار شاشة البداية اعتمادًا على أول تشغيل والجلسة. الوصول: من تشغيل التطبيق عبر initialLocation.
- **تفاعل المستخدم:** المتابعة ← يقرر أول تشغيل/جلسة وينقل للتعريف أو الدخول.
- **مصدر البيانات الفعلي:** Local startup resolver + Firebase session. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `Firebase SDK`؛ حالة العقد Firebase SDK code path.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** لا عمل وظيفي مؤكد لهذه الشاشة بذاتها. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **التكامل:** Firebase Auth SDK داخل التطبيق؛ لا Laravel endpoint مؤكد لهذه الشاشة.

## S013 — تأكيد البريد الإلكتروني / Verify Email

- **المسار:** `/verify-email` · **المصدر:** `lib/src/features/auth/presentation/screens/verify_email_screen.dart` · **الوحدة:** `auth` · **الحالة الحالية:** `COMPLETE`.
- **الصورة الفعلية:** [`S013_verify_email_fixture_default.png`](screenshots/S013_verify_email_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** تأكيد عنوان البريد ومتابعة المسار. الوصول: بعد التسجيل S011 أو action link.
- **تفاعل المستخدم:** إرسال/إعادة إرسال التأكيد ← Firebase verification email/action code.
- **مصدر البيانات الفعلي:** Firebase Auth SDK. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `Firebase SDK`؛ حالة العقد Firebase SDK code path.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** لا إعادة بناء للمصادقة؛ فقط تحقق تكاملي/أجهزة عند توفر البيئة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **التكامل:** Firebase Auth SDK داخل التطبيق؛ لا Laravel endpoint مؤكد لهذه الشاشة.

## S014 — الرئيسية السنية / Dental Home

- **المسار:** `/` (tab 1)` · **المصدر:** `lib/src/features/home/presentation/screens/dental_home_tabs.dart` · **الوحدة:** `home` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S014_dental_home_tab_fixture_default.png`](screenshots/S014_dental_home_tab_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** لوحة المرشح: التحقق والمستوى والمتابعة والإعلانات. الوصول: التبويب الأول من HomePage على `/`.
- **تفاعل المستخدم:** متابعة التعلم/المكتبة ← يفتح المحاضرة أو My Level حسب الحالة؛ إعادة المحاولة ← يعيد refreshFromBackend عند خطأ.
- **مصدر البيانات الفعلي:** CandidateCubit + DentalCatalog. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/profile; GET /v1/candidate/verification; GET /v1/candidate/courses; GET /v1/candidate/announcements`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** استبدال ملخص CandidateCubit/DentalCatalog بملخص خادم بعد التحقق. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/profile`` | — | `{id, firebase_uid, name, email, phone?, education?}` | Owner only; bootstrap/current user |
| `PROPOSED_REQUIRED` | `PATCH` | ``/v1/candidate/profile`` | `{name, phone?, education?}` | Updated profile object | Owner; 422 field errors |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/verification`` | — | `{status, assigned_level?, document_name?, rejection_reason?, reviewed_at?}` | Owner; reviewer/admin controls status and level |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/courses`` | `page`, `per_page` | Paginated candidate course summaries | Owner; active/expired/revoked status visible |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/announcements`` | `page` | Paginated cross-course/public announcement feed | Authenticated; filter by candidate course entitlement and public audience |

## S015 — مستواي في التبويبات / Dental Level

- **المسار:** `/` (tab 2)` · **المصدر:** `lib/src/features/home/presentation/screens/dental_home_tabs.dart` · **الوحدة:** `home` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S015_dental_level_tab_fixture_default.png`](screenshots/S015_dental_level_tab_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** عرض مستوى المرشح ومقرراته المرئية دون فتح غير المفعل. الوصول: التبويب الثاني من HomePage على `/`.
- **تفاعل المستخدم:** فتح مقرر ← يعرض مقررات DentalCatalog حسب حالة المرشح والتفعيل المحلي؛ حالة التحقق ← يفتح شاشة الحالة.
- **مصدر البيانات الفعلي:** CandidateCubit + DentalCatalog. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/levels; GET /v1/candidate/courses; GET /v1/candidate/entitlements`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** جلب مقررات المستوى والاستحقاقات المرقمة من الخادم دون فتح باقي المقررات. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/levels`` | `page`, `per_page` | Paginated `{id, name, summary}` | Authenticated classification catalog |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/courses`` | `page`, `per_page` | Paginated candidate course summaries | Owner; active/expired/revoked status visible |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/entitlements`` | `page`, `per_page` | Paginated `{course_id, status, activated_at, expires_at?}` | Owner; admin-managed records |

## S016 — تعلمي في التبويبات / Dental Learning

- **المسار:** `/` (tab 3)` · **المصدر:** `lib/src/features/home/presentation/screens/dental_home_tabs.dart` · **الوحدة:** `home` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S016_dental_learning_tab_fixture_default.png`](screenshots/S016_dental_learning_tab_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** متابعة المحاضرات والتقدم والسجل. الوصول: التبويب الثالث من HomePage على `/`.
- **تفاعل المستخدم:** استئناف محاضرة/سجل التعلم ← ينتقل إلى محاضرة/تاريخ محلي.
- **مصدر البيانات الفعلي:** CandidateCubit local progress. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET /v1/candidate/courses; GET /v1/courses/{course}/progress`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** ربط الاستئناف والتقدم وسجل المحاضرات بحساب المرشح. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/courses`` | `page`, `per_page` | Paginated candidate course summaries | Owner; active/expired/revoked status visible |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/progress`` | Course ID | `{completed_lectures, total_lectures, last_lecture_id?, updated_at}` | Owner + active or historical entitlement per policy |

## S017 — النقاشات في التبويبات / Dental Discussions

- **المسار:** `/` (tab 4)` · **المصدر:** `lib/src/features/home/presentation/screens/dental_home_tabs.dart` · **الوحدة:** `home` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S017_dental_discussions_tab_fixture_default.png`](screenshots/S017_dental_discussions_tab_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** الوصول إلى Ask ومحادثات المقررات كل في نطاقه. الوصول: التبويب الرابع من HomePage على `/`.
- **تفاعل المستخدم:** سؤال محاضرة/محادثة مقرر ← ينتقل للمسار المنفصل المناسب.
- **مصدر البيانات الفعلي:** CandidateCubit local threads. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET /v1/courses/{course}/conversation; GET /v1/courses/{course}/lectures/{lecture}/questions`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** تحميل آخر نشاط Ask والمحادثات وفق المقرر/المحاضرة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/lectures/{lecture}/questions`` | IDs, `page` | Paginated lecture Ask threads/replies | Approved + active course entitlement |
| `PROPOSED_REQUIRED` | `POST` | ``/v1/courses/{course}/lectures/{lecture}/questions`` | `{body, parent_id?}` | `{id, body, parent_id?, moderation_status}` | Approved + active course entitlement; rate-limit/moderate |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/conversation`` | Course ID, `page` | Paginated course-wide posts/replies | Approved + active course entitlement |
| `PROPOSED_REQUIRED` | `POST` | ``/v1/courses/{course}/conversation`` | `{body, parent_id?}` | `{id, body, parent_id?, moderation_status}` | Approved + active course entitlement; rate-limit/moderate |

## S018 — الملف الشخصي في التبويبات / Dental Profile

- **المسار:** `/` (tab 5)` · **المصدر:** `lib/src/features/home/presentation/screens/dental_home_tabs.dart` · **الوحدة:** `home` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S018_dental_profile_tab_fixture_default.png`](screenshots/S018_dental_profile_tab_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** اختصارات الملف والجهاز والإعدادات والدعم. الوصول: التبويب الخامس من HomePage على `/`.
- **تفاعل المستخدم:** الملف/الجهاز/الإعدادات/الدعم ← روابط إلى شاشات الحساب.
- **مصدر البيانات الفعلي:** CandidateCubit local/API snapshot. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/profile; GET /v1/candidate/verification; GET /v1/candidate/device`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** ربط معلومات المرشح والجهاز والوثيقة بخدماتهما. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/profile`` | — | `{id, firebase_uid, name, email, phone?, education?}` | Owner only; bootstrap/current user |
| `PROPOSED_REQUIRED` | `PATCH` | ``/v1/candidate/profile`` | `{name, phone?, education?}` | Updated profile object | Owner; 422 field errors |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/verification`` | — | `{status, assigned_level?, document_name?, rejection_reason?, reviewed_at?}` | Owner; reviewer/admin controls status and level |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/device`` | Device header | `{status, registered_device, bound_at, reset_request?}` | Owner; server-owned binding |

## S019 — لوحة المرشح / Dental Dashboard

- **المسار:** `/dental/dashboard` · **المصدر:** `lib/src/features/dental/presentation/screens/level_screens.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S019_dental_dashboard_fixture_default.png`](screenshots/S019_dental_dashboard_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** لوحة مرشح مستقلة فيها مسارات الحالة والتعلم والإشعارات. الوصول: من مسار `/dental/dashboard` وروابط داخلية؛ تتداخل مع S014.
- **تفاعل المستخدم:** حالة التحقق/مستواي/السجل ← ينتقل للشاشات المسماة؛ إعلانات/إشعارات/جهاز ← ينتقل للشاشات المسماة.
- **مصدر البيانات الفعلي:** CandidateCubit + static DentalCatalog. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/profile; GET /v1/candidate/courses; GET /v1/candidate/announcements`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** إزالة تكرار محتوى اللوحة إن تقرر، وربط بطاقات المقررات. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/profile`` | — | `{id, firebase_uid, name, email, phone?, education?}` | Owner only; bootstrap/current user |
| `PROPOSED_REQUIRED` | `PATCH` | ``/v1/candidate/profile`` | `{name, phone?, education?}` | Updated profile object | Owner; 422 field errors |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/courses`` | `page`, `per_page` | Paginated candidate course summaries | Owner; active/expired/revoked status visible |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/announcements`` | `page` | Paginated cross-course/public announcement feed | Authenticated; filter by candidate course entitlement and public audience |

## S020 — سجل التعلم السني / Dental Learning History

- **المسار:** `/dental/learning-history` · **المصدر:** `lib/src/features/dental/presentation/screens/level_screens.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S020_learning_history_fixture_default.png`](screenshots/S020_learning_history_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** عرض المحاضرات الحديثة والمكتملة ومواضع الاستئناف. الوصول: من S019 أو تبويب التعلم S016.
- **تفاعل المستخدم:** محاضرة حديثة ← يفتح المحاضرة المحفوظة محليًا؛ المكتبة ← يفتح مكتبة المستوى.
- **مصدر البيانات الفعلي:** CandidateCubit in-memory progress. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET /v1/courses/{course}/progress; GET /v1/courses/{course}/lectures/{lecture}/progress`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** مزامنة السجل/الموضع لكل مرشح وتحديثه بعد الدرس. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/progress`` | Course ID | `{completed_lectures, total_lectures, last_lecture_id?, updated_at}` | Owner + active or historical entitlement per policy |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/lectures/{lecture}/progress`` | IDs | `{position_seconds, completed, updated_at}` | Owner + active course entitlement |
| `PROPOSED_REQUIRED` | `PUT` | ``/v1/courses/{course}/lectures/{lecture}/progress`` | `{position_seconds, completed}` | Updated progress | Owner + active course entitlement; validate position bounds |

## S021 — مكتبة المستوى / Level Library

- **المسار:** `/dental/level/:level` · **المصدر:** `lib/src/features/dental/presentation/screens/level_screens.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S021_level_library_fixture_default.png`](screenshots/S021_level_library_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** سرد مقررات مستوى محدد مع حالة فتح كل مقرر. الوصول: من S023 أو S020؛ قيمة `:level` من المسار.
- **تفاعل المستخدم:** بطاقة مقرر ← تفتح DentalModuleScreen.
- **مصدر البيانات الفعلي:** CandidateCubit + static DentalCatalog. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/levels/{level}; GET /v1/courses; GET /v1/candidate/entitlements`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** جلب الصفحة والترقيم وحالة كل مقرر من الخادم. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/levels/{level}`` | `level` | Level summary | Authenticated; level is not an entitlement |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses`` | `level?`, `q?`, `page`, `per_page` | Paginated course summaries with `entitlement_status` | Catalog visibility policy TBD |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/entitlements`` | `page`, `per_page` | Paginated `{course_id, status, activated_at, expires_at?}` | Owner; admin-managed records |

## S022 — تفاصيل المقرر السني / Dental Module

- **المسار:** `/dental/module/:id` · **المصدر:** `lib/src/features/dental/presentation/screens/level_screens.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S022_course_details_fixture_default.png`](screenshots/S022_course_details_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** تفاصيل مقرر سنّي ومنهجه ومحاضراته ونقاشه. الوصول: من بطاقة مقرر في S015/S021 أو رابط مباشر.
- **تفاعل المستخدم:** محاضرة ← تفتح المحاضرة بعد فحص DentalAccessGate؛ محادثة المقرر ← تفتح النقاش العام؛ الإعلانات ← تفتح الإعلانات.
- **مصدر البيانات الفعلي:** CandidateCubit + static DentalCatalog. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET /v1/courses/{course}; GET /v1/courses/{course}/lectures`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** جلب تفاصيل المقرر والمحاضرات وقيود الاستحقاق الفعلية. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}`` | Course ID | `{id, level, title, description, entitlement_status, lectures_count}` | Authenticated; protected fields only with entitlement |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/lectures`` | Course ID, `page`, `per_page` | Paginated lecture summaries | Approved + active course entitlement |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/announcements`` | Course ID, `page` | Paginated `{id, title, body, published_at}` | Define per-course audience and historical access |

## S023 — مستواي / My Level

- **المسار:** `/dental/my-level` · **المصدر:** `lib/src/features/dental/presentation/screens/level_screens.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S023_my_level_fixture_default.png`](screenshots/S023_my_level_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** تعريف المستوى المعين وإرسال المرشح إلى مكتبته. الوصول: من S014 أو S019 أو إشعار التفعيل.
- **تفاعل المستخدم:** فتح المكتبة ← يفتح مستوى المرشح المعين.
- **مصدر البيانات الفعلي:** CandidateCubit + static DentalCatalog. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/verification; GET /v1/candidate/courses`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** عرض المستوى المصادق والمقررات الفردية فقط. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/verification`` | — | `{status, assigned_level?, document_name?, rejection_reason?, reviewed_at?}` | Owner; reviewer/admin controls status and level |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/courses`` | `page`, `per_page` | Paginated candidate course summaries | Owner; active/expired/revoked status visible |

## S024 — إشعار حماية المحتوى / Content Protection

- **المسار:** `/dental/content-protection` · **المصدر:** `lib/src/features/dental/presentation/screens/dental_account_screen.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `UI_ONLY`.
- **الصورة الفعلية:** [`S024_content_protection_fixture_default.png`](screenshots/S024_content_protection_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** شرح حدود حماية المحتوى والجهاز والتسجيل. الوصول: من المشغل S026 أو شاشة الجهاز S040.
- **تفاعل المستخدم:** العودة ← رجوع عادي من شريط الشاشة.
- **مصدر البيانات الفعلي:** Static text. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** اعتماد صياغة الحماية؛ واجهة الإشعار ليست تنفيذ FLAG_SECURE/DRM. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **التكامل:** `NOT_REQUIRED` / محلي أو محتوى ثابت بحسب الشاشة؛ لا تختلق API لهذا العرض.

## S025 — تفاصيل المحاضرة / Dental Lecture

- **المسار:** `/dental/module/:module/lecture/:lecture` · **المصدر:** `lib/src/features/dental/presentation/screens/lecture_screens.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S025_lecture_details_fixture_default.png`](screenshots/S025_lecture_details_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** عرض المحاضرة وفتح مشغلها واختبارها وAsk. الوصول: من قائمة المحاضرات S022 أو الاستئناف S016/S020.
- **تفاعل المستخدم:** فتح المشغل ← ينتقل للمشغل التجريبي؛ الاختبار ← يفتح اختبار المحاضرة؛ أسئلة المحاضرة ← يفتح Ask.
- **مصدر البيانات الفعلي:** CandidateCubit + static DentalCatalog. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET /v1/courses/{course}/lectures/{lecture}`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** جلب محاضرة ومرفقات مصرح بها وحالات unavailable. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/lectures/{lecture}`` | IDs | `{id, course_id, title, duration_seconds, completed, resources[]}` | Approved + active course entitlement |

## S026 — مشغل المحاضرة / Dental Player

- **المسار:** `/dental/module/:module/lecture/:lecture/player, /dental/module/:module/lecture/:lecture/fullscreen` · **المصدر:** `lib/src/features/dental/presentation/screens/lecture_screens.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S026_player_fixture_default.png`](screenshots/S026_player_fixture_default.png), [`S026_player_fullscreen_fixture_default.png`](screenshots/S026_player_fullscreen_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** تشغيل محاكاة محاضرة وحفظ موضعها والتنقل بين المحاضرات. الوصول: من S025؛ fullscreen مسار ثانٍ لنفس widget.
- **تفاعل المستخدم:** تشغيل/إيقاف/بحث/جودة ← محاكاة موضع وتشغيل داخل CandidateCubit؛ ملء الشاشة ← يفتح مسار fullscreen المشترك؛ اكتملت/السابق/التالي ← يحدّث تقدمًا محليًا أو ينتقل لمحاضرة.
- **مصدر البيانات الفعلي:** CandidateCubit + simulated player. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `POST /v1/courses/{course}/lectures/{lecture}/playback-authorizations; GET/PUT /v1/courses/{course}/lectures/{lecture}/progress`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** دمج مشغل HLS بخدمة تفويض/انتهاء/استئناف حقيقية واختبار الجهاز. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `POST` | ``/v1/courses/{course}/lectures/{lecture}/playback-authorizations`` | IDs, verified device/session | `{url, expires_at, resume_seconds, quality_options?}` | Recheck entitlement, approval and device at issue time; short TTL |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/lectures/{lecture}/progress`` | IDs | `{position_seconds, completed, updated_at}` | Owner + active course entitlement |
| `PROPOSED_REQUIRED` | `PUT` | ``/v1/courses/{course}/lectures/{lecture}/progress`` | `{position_seconds, completed}` | Updated progress | Owner + active course entitlement; validate position bounds |

## S027 — اختبار المحاضرة / Dental Quiz

- **المسار:** `/dental/module/:module/lecture/:lecture/quiz` · **المصدر:** `lib/src/features/dental/presentation/screens/dental_quiz_screen.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S027_lecture_quiz_fixture_default.png`](screenshots/S027_lecture_quiz_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** تعليمات وأسئلة واختيار وإرسال اختبار محاضرة. الوصول: من زر الاختبار في S025.
- **تفاعل المستخدم:** بدء/اختيار/تنقل الأسئلة ← أسئلة DentalQuestions وإجابات محلية؛ إرسال ← تحذير الناقص ثم تأكيد وحساب محلي.
- **مصدر البيانات الفعلي:** DentalQuestions + CandidateCubit. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET /v1/courses/{course}/lectures/{lecture}/quiz; POST /v1/courses/{course}/lectures/{lecture}/quiz/attempts`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** استهلاك أسئلة خادم بلا إجابات صحيحة وإرسال attempt غير قابل للتكرار. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/lectures/{lecture}/quiz`` | IDs | Quiz metadata + question IDs/prompts/options; **no correct answers** | Approved + active course entitlement |
| `PROPOSED_REQUIRED` | `POST` | ``/v1/courses/{course}/lectures/{lecture}/quiz/attempts`` | `{answers: {question_id: option_id}}` | `{attempt_id, score, total, passed, submitted_at}` | Server scores, enforces attempt policy and idempotency |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/lectures/{lecture}/quiz/attempts`` | IDs, `page` | Paginated candidate attempts | Owner + course access/history policy |

## S028 — نتيجة اختبار المحاضرة / Dental Quiz Result

- **المسار:** `/dental/module/:module/lecture/:lecture/quiz/result` · **المصدر:** `lib/src/features/dental/presentation/screens/dental_quiz_screen.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S028_quiz_result_fixture_default.png`](screenshots/S028_quiz_result_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** عرض النتيجة والمراجعة وإعادة المحاولة التجريبية. الوصول: بعد إرسال S027 أو مسار النتيجة.
- **تفاعل المستخدم:** مراجعة الإجابات ← يعرض المحلي إن كانت الإجابات صالحة وإلا حالة غير متاح؛ إعادة المحاولة ← يفتح الاختبار من جديد.
- **مصدر البيانات الفعلي:** CandidateCubit local attempts. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET /v1/courses/{course}/lectures/{lecture}/quiz/attempts; GET /v1/courses/{course}/lectures/{lecture}/quiz/attempts/{attempt}`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** عرض نتيجة وخطأ ومراجعة attempt من الخادم حسب السياسة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `POST` | ``/v1/courses/{course}/lectures/{lecture}/quiz/attempts`` | `{answers: {question_id: option_id}}` | `{attempt_id, score, total, passed, submitted_at}` | Server scores, enforces attempt policy and idempotency |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/lectures/{lecture}/quiz/attempts`` | IDs, `page` | Paginated candidate attempts | Owner + course access/history policy |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/lectures/{lecture}/quiz/attempts/{attempt}`` | Attempt ID | Score plus permitted answer review | Owner; release answers only per assessment policy |

## S029 — محادثة المقرر / Dental Conversation

- **المسار:** `/dental/module/:id/conversation` · **المصدر:** `lib/src/features/dental/presentation/screens/dental_community_screen.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S029_course_conversation_fixture_default.png`](screenshots/S029_course_conversation_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** محادثة عامة مرتبطة بمقرر واحد. الوصول: من تفاصيل المقرر S022 أو تبويب النقاشات S017.
- **تفاعل المستخدم:** إرسال رسالة/رد ← يحفظ في CandidateCubit لمقرر واحد؛ تبليغ ← يسجل بلاغًا محليًا.
- **مصدر البيانات الفعلي:** CandidateCubit local thread. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET/POST /v1/courses/{course}/conversation; POST /v1/courses/{course}/conversation/{post}/reports`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** جلب/إرسال/رد/تبليغ مع اعتدال وتحميل صفحات. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/conversation`` | Course ID, `page` | Paginated course-wide posts/replies | Approved + active course entitlement |
| `PROPOSED_REQUIRED` | `POST` | ``/v1/courses/{course}/conversation`` | `{body, parent_id?}` | `{id, body, parent_id?, moderation_status}` | Approved + active course entitlement; rate-limit/moderate |
| `PROPOSED_REQUIRED` | `POST` | ``/v1/courses/{course}/conversation/{post}/reports`` | `{reason}` | `{report_id, status}` | Entitled candidate; post belongs to course |

## S030 — أسئلة المحاضرة / Dental Ask

- **المسار:** `/dental/module/:module/lecture/:lecture/ask` · **المصدر:** `lib/src/features/dental/presentation/screens/dental_community_screen.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S030_lecture_ask_fixture_default.png`](screenshots/S030_lecture_ask_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** عرض أسئلة Ask الخاصة بمحاضرة واحدة. الوصول: من تفاصيل المحاضرة S025 أو S017.
- **تفاعل المستخدم:** اسأل سؤالًا ← يفتح compose للمحاضرة؛ فتح سؤال ← يفتح تفاصيل thread.
- **مصدر البيانات الفعلي:** CandidateCubit local threads. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET/POST /v1/courses/{course}/lectures/{lecture}/questions`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** جلب أسئلة المحاضرة وتحميل صفحات وحالات فراغ وخطأ. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/lectures/{lecture}/questions`` | IDs, `page` | Paginated lecture Ask threads/replies | Approved + active course entitlement |
| `PROPOSED_REQUIRED` | `POST` | ``/v1/courses/{course}/lectures/{lecture}/questions`` | `{body, parent_id?}` | `{id, body, parent_id?, moderation_status}` | Approved + active course entitlement; rate-limit/moderate |

## S031 — تفاصيل سؤال المحاضرة / Dental Ask Detail

- **المسار:** `/dental/module/:module/lecture/:lecture/ask/:post` · **المصدر:** `lib/src/features/dental/presentation/screens/dental_community_screen.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S031_ask_detail_fixture_default.png`](screenshots/S031_ask_detail_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** عرض سؤال Ask وردوده والتبليغ عنه. الوصول: من عنصر السؤال في S030.
- **تفاعل المستخدم:** رد ← يفتح compose مع reply ID؛ تبليغ ← سبب من bottom sheet وحفظ محلي.
- **مصدر البيانات الفعلي:** CandidateCubit local threads. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET/POST /v1/courses/{course}/lectures/{lecture}/questions; POST /v1/courses/{course}/lectures/{lecture}/questions/{post}/reports`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** تفاصيل thread/ردود/تبليغ من API وربط moderation. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/lectures/{lecture}/questions`` | IDs, `page` | Paginated lecture Ask threads/replies | Approved + active course entitlement |
| `PROPOSED_REQUIRED` | `POST` | ``/v1/courses/{course}/lectures/{lecture}/questions`` | `{body, parent_id?}` | `{id, body, parent_id?, moderation_status}` | Approved + active course entitlement; rate-limit/moderate |
| `PROPOSED_REQUIRED` | `POST` | ``/v1/courses/{course}/lectures/{lecture}/questions/{post}/reports`` | `{reason}` | `{report_id, status}` | Entitled candidate; server verifies post belongs to lecture |

## S032 — كتابة سؤال للمحاضرة / Dental Ask Compose

- **المسار:** `/dental/module/:module/lecture/:lecture/ask/compose` · **المصدر:** `lib/src/features/dental/presentation/screens/dental_community_screen.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `MOCK_ONLY`.
- **الصورة الفعلية:** [`S032_ask_compose_fixture_default.png`](screenshots/S032_ask_compose_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** كتابة سؤال أو رد على سؤال محدد. الوصول: من S030 أو زر الرد في S031.
- **تفاعل المستخدم:** حفظ سؤال/رد ← تحقق النص ثم إضافة محلية للنطاق الصحيح.
- **مصدر البيانات الفعلي:** CandidateCubit local threads. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `POST /v1/courses/{course}/lectures/{lecture}/questions`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** إرسال سؤال/رد وإظهار حالة الاعتدال والخطأ. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/lectures/{lecture}/questions`` | IDs, `page` | Paginated lecture Ask threads/replies | Approved + active course entitlement |
| `PROPOSED_REQUIRED` | `POST` | ``/v1/courses/{course}/lectures/{lecture}/questions`` | `{body, parent_id?}` | `{id, body, parent_id?, moderation_status}` | Approved + active course entitlement; rate-limit/moderate |

## S033 — الإعلانات / Dental Announcements

- **المسار:** `/dental/announcements` · **المصدر:** `lib/src/features/dental/presentation/screens/dental_account_screen.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `BACKEND_BLOCKED`.
- **الصورة الفعلية:** [`S033_announcements_fixture_default.png`](screenshots/S033_announcements_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** عرض feed الإعلانات المؤهلة للمرشح. الوصول: من لوحة المرشح S019 أو تفاصيل المقرر S022.
- **تفاعل المستخدم:** فتح إعلان ← debug: إعلان مثال؛ real: حالة غير متاح.
- **مصدر البيانات الفعلي:** في debug بيانات مثال؛ في `ApiRuntimeMode.real` حالة غير متاح صريحة ولا fallback تجريبي.. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/announcements`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** جلب feed الحقيقي والترقيم بعد تثبيت schema. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/announcements`` | Course ID, `page` | Paginated `{id, title, body, published_at}` | Define per-course audience and historical access |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/announcements`` | `page` | Paginated cross-course/public announcement feed | Authenticated; filter by candidate course entitlement and public audience |

## S034 — تفاصيل الإعلان / Dental Announcement Detail

- **المسار:** `/dental/announcements/:id` · **المصدر:** `lib/src/features/dental/presentation/screens/dental_account_screen.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `BACKEND_BLOCKED`.
- **الصورة الفعلية:** [`S034_announcement_detail_fixture_default.png`](screenshots/S034_announcement_detail_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** عرض إعلان محدد. الوصول: من بطاقة الإعلان في S033.
- **تفاعل المستخدم:** عرض تفاصيل إعلان ← debug: محتوى مثال؛ real: غير متاح.
- **مصدر البيانات الفعلي:** في debug بيانات مثال؛ في `ApiRuntimeMode.real` حالة غير متاح صريحة ولا fallback تجريبي.. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/announcements/{id}`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** جلب إعلان ID ومراجعة صلاحية الهدف. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/courses/{course}/announcements/{id}`` | Announcement ID | Announcement detail | Same course audience check |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/announcements/{id}`` | Announcement ID | Announcement detail and target course | Same audience check; no cross-course leak |

## S035 — الإشعارات / Notifications

- **المسار:** `/notifications` · **المصدر:** `lib/src/features/home/presentation/screens/notifications_screen.dart` · **الوحدة:** `home` · **الحالة الحالية:** `BACKEND_BLOCKED`.
- **الصورة الفعلية:** [`S035_notifications_fixture_default.png`](screenshots/S035_notifications_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** عرض إشعارات المرشح وحالة قراءتها. الوصول: من لوحة المرشح S019 أو تبويب الحساب.
- **تفاعل المستخدم:** فتح إشعار ← debug: يعلّم مقروءًا محليًا ويفتح التفاصيل؛ real: غير متاح؛ إعدادات الإشعارات ← يفتح التفضيلات.
- **مصدر البيانات الفعلي:** في debug بيانات مثال؛ في `ApiRuntimeMode.real` حالة غير متاح صريحة ولا fallback تجريبي.. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/notifications; PATCH /v1/candidate/notifications/{id}`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** جلب القائمة وحالة القراءة وربط أهداف آمنة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/notifications`` | `page`, `per_page`, `unread?` | Paginated `{id, title, body, type, read_at?, target?}` | Owner only |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/notifications/{id}`` | Notification ID | Notification detail | Owner only; validate target deep link |
| `PROPOSED_REQUIRED` | `PATCH` | ``/v1/candidate/notifications/{id}`` | `{read: true}` | `{id, read_at}` or `204` | Owner only |

## S036 — تفاصيل الإشعار / Notification Detail

- **المسار:** `/notifications/:id` · **المصدر:** `lib/src/features/home/presentation/screens/notifications_screen.dart` · **الوحدة:** `home` · **الحالة الحالية:** `BACKEND_BLOCKED`.
- **الصورة الفعلية:** [`S036_notification_detail_fixture_default.png`](screenshots/S036_notification_detail_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** تفاصيل إشعار وهدفه المرتبط. الوصول: من عنصر الإشعار في S035.
- **تفاعل المستخدم:** فتح الهدف ← debug: ينقل للتحقق/المقرر؛ real: غير متاح.
- **مصدر البيانات الفعلي:** في debug بيانات مثال؛ في `ApiRuntimeMode.real` حالة غير متاح صريحة ولا fallback تجريبي.. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET/PATCH /v1/candidate/notifications/{id}`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** جلب التفاصيل وPATCH read وعدم فتح هدف محجوب. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/notifications/{id}`` | Notification ID | Notification detail | Owner only; validate target deep link |
| `PROPOSED_REQUIRED` | `PATCH` | ``/v1/candidate/notifications/{id}`` | `{read: true}` | `{id, read_at}` or `204` | Owner only |

## S037 — تفضيلات الإشعارات / Notification Settings

- **المسار:** `/profile/notifications` · **المصدر:** `lib/src/features/profile/presentation/screens/account_extension_screens.dart` · **الوحدة:** `profile` · **الحالة الحالية:** `PARTIAL`.
- **الصورة الفعلية:** [`S037_notification_settings_fixture_default.png`](screenshots/S037_notification_settings_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** إدارة فئات الإشعارات. الوصول: من S035 أو S044.
- **تفاعل المستخدم:** تبديل فئة ← debug: SharedPreferences؛ real: API بعد نجاح GET فقط مع rollback عند الفشل؛ إعادة المحاولة/الإشعارات ← إعادة GET أو فتح القائمة.
- **مصدر البيانات الفعلي:** debug: SharedPreferences؛ real: `NotificationPreferencesCubit` يستدعي API، والتبديل مقفل حتى نجاح GET.. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET/PUT /v1/candidate/notification-preferences; POST /v1/candidate/push-tokens`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** التحقق من schema الإشعارات وتسجيل push token بموافقة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/notification-preferences`` | — | `{email, push, categories...}` | Owner only |
| `PROPOSED_REQUIRED` | `PUT` | ``/v1/candidate/notification-preferences`` | Preference booleans | Saved preferences | Owner; honor consent |
| `PROPOSED_REQUIRED` | `POST` | ``/v1/candidate/push-tokens`` | `{token, platform}` | `204` or registration ID | Owner + current device; rotate/delete on logout |

## S038 — عن الأكاديمية / About Academy

- **المسار:** `/about` · **المصدر:** `lib/src/features/profile/presentation/screens/account_extension_screens.dart` · **الوحدة:** `profile` · **الحالة الحالية:** `UI_ONLY`.
- **الصورة الفعلية:** [`S038_about_academy_fixture_default.png`](screenshots/S038_about_academy_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** عرض اسم الأكاديمية ومعلومات التطبيق وروابط قانونية. الوصول: من إعدادات الحساب S044 أو الدعم S045.
- **تفاعل المستخدم:** الشروط/الخصوصية/الدعم ← روابط محلية.
- **مصدر البيانات الفعلي:** Static AppBrand + literal version. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** قراءة الإصدار من metadata بدل الثوابت واعتماد النص. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **التكامل:** `NOT_REQUIRED` / محلي أو محتوى ثابت بحسب الشاشة؛ لا تختلق API لهذا العرض.

## S039 — طلب تسجيل الدخول / Auth Required

- **المسار:** `/auth-required` · **المصدر:** `lib/src/features/profile/presentation/screens/profile_screens.dart` · **الوحدة:** `profile` · **الحالة الحالية:** `UI_ONLY`.
- **الصورة الفعلية:** [`S039_auth_required_fixture_default.png`](screenshots/S039_auth_required_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** إبلاغ مستخدم غير مسجل بضرورة الدخول. الوصول: مسار `/auth-required` مسجل ولا مدخل نشط مثبت.
- **تفاعل المستخدم:** الدخول/الرجوع ← يفتح login أو يغلق التنبيه.
- **مصدر البيانات الفعلي:** Local route prompt. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** حسم مدخل التنبيه وفصل الرجوع عن دخول الضيف. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **التكامل:** `NOT_REQUIRED` / محلي أو محتوى ثابت بحسب الشاشة؛ لا تختلق API لهذا العرض.

## S040 — الجهاز المسجل / Device Info

- **المسار:** `/dental/device` · **المصدر:** `lib/src/features/dental/presentation/screens/dental_account_screen.dart` · **الوحدة:** `dental` · **الحالة الحالية:** `BACKEND_BLOCKED`.
- **الصورة الفعلية:** [`S040_device_info_fixture_default.png`](screenshots/S040_device_info_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** شرح حالة الجهاز المسجل وطريقة طلب إعادة الضبط. الوصول: من S018 أو S019 أو S044.
- **تفاعل المستخدم:** طلب إعادة ضبط الجهاز ← يفتح ContactSupport بموضوع الجهاز؛ real لا يعرض جهازًا مفترضًا؛ حماية المحتوى ← يفتح الإشعار التوضيحي.
- **مصدر البيانات الفعلي:** في debug بيانات مثال؛ في `ApiRuntimeMode.real` حالة غير متاح صريحة ولا fallback تجريبي.. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/device; POST /v1/candidate/device-reset-requests`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** جلب الجهاز الحقيقي وطلب إعادة ضبط إداري فقط. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/device`` | Device header | `{status, registered_device, bound_at, reset_request?}` | Owner; server-owned binding |
| `PROPOSED_REQUIRED` | `POST` | ``/v1/candidate/device-reset-requests`` | `{reason}` | `{request_id, status: pending}` | Owner; **does not** reset binding locally |

## S041 — المستند القانوني / Legal Document

- **المسار:** `/legal/terms, /legal/privacy` · **المصدر:** `lib/src/features/auth/presentation/screens/legal_document_screen.dart` · **الوحدة:** `auth` · **الحالة الحالية:** `UI_ONLY`.
- **الصورة الفعلية:** [`S041_legal_privacy_fixture_default.png`](screenshots/S041_legal_privacy_fixture_default.png), [`S041_legal_terms_fixture_default.png`](screenshots/S041_legal_terms_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** عرض الشروط أو الخصوصية بنفس widget حسب المسار. الوصول: من S011 أو S038 أو S044.
- **تفاعل المستخدم:** العودة ← يعرض Terms أو Privacy ثابتة حسب route.
- **مصدر البيانات الفعلي:** Static text. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** استبدال النص القانوني المؤقت بنص معتمد/إصدار. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **التكامل:** `NOT_REQUIRED` / محلي أو محتوى ثابت بحسب الشاشة؛ لا تختلق API لهذا العرض.

## S042 — حذف الحساب / Account Deletion

- **المسار:** `/profile/delete-account` · **المصدر:** `lib/src/features/profile/presentation/screens/account_extension_screens.dart` · **الوحدة:** `profile` · **الحالة الحالية:** `PARTIAL`.
- **الصورة الفعلية:** [`S042_account_deletion_fixture_default.png`](screenshots/S042_account_deletion_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** شرح طلب حذف الحساب دون ادعاء حذف فعلي. الوصول: من إعدادات الحساب S044.
- **تفاعل المستخدم:** إقرار/تهيئة طلب ← تأكيد محلي فقط؛ لا يحذف الحساب؛ تواصل مع الدعم ← يفتح نموذج موضوع الحذف.
- **مصدر البيانات الفعلي:** Local request state. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `POST /v1/candidate/support-requests; DELETE /v1/candidate/account`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** تنفيذ سياسة حذف مؤكدة، إعادة تحقق، وحالات طلب/إتمام مع الخادم. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `POST` | ``/v1/candidate/support-requests`` | `{subject, message, category?}` | `{ticket_id, status, created_at}` | Owner; abuse protection |
| `PROPOSED_REQUIRED` | `DELETE` | ``/v1/candidate/account`` | Explicit confirmation + recent-auth proof | `202 {request_id,status}` or `204` | Owner; deletion/retention policy, then revoke sessions |

## S043 — تعديل الملف الشخصي / Edit Profile

- **المسار:** `/profile/edit` · **المصدر:** `lib/src/features/profile/presentation/screens/profile_screens.dart` · **الوحدة:** `profile` · **الحالة الحالية:** `PARTIAL`.
- **الصورة الفعلية:** [`S043_edit_profile_fixture_default.png`](screenshots/S043_edit_profile_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** تعديل اسم الحساب الظاهر والملف. الوصول: من إعدادات الحساب S044؛ route محمي بـ AuthGate.
- **تفاعل المستخدم:** حفظ التغييرات ← تحديث اسم Firebase الظاهر مع حالة تحميل/خطأ.
- **مصدر البيانات الفعلي:** Firebase Auth SDK + ProfileCubit. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `Firebase SDK + GET/PATCH /v1/candidate/profile`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** مزامنة تحديث الاسم/الملف مع مرشح backend. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/profile`` | — | `{id, firebase_uid, name, email, phone?, education?}` | Owner only; bootstrap/current user |
| `PROPOSED_REQUIRED` | `PATCH` | ``/v1/candidate/profile`` | `{name, phone?, education?}` | Updated profile object | Owner; 422 field errors |

## S044 — إعدادات الحساب / Account Settings

- **المسار:** `/profile/settings` · **المصدر:** `lib/src/features/profile/presentation/screens/profile_screens.dart` · **الوحدة:** `profile` · **الحالة الحالية:** `PARTIAL`.
- **الصورة الفعلية:** [`S044_account_settings_fixture_default.png`](screenshots/S044_account_settings_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** تجميع إعدادات الحساب وروابط الدعم وتأكيد الخروج. الوصول: من تبويب الملف S018؛ route محمي بـ AuthGate.
- **تفاعل المستخدم:** الملف/الجهاز/الإشعارات/حول/الحذف/المرور/الدعم ← روابط للشاشات المسماة؛ تسجيل الخروج ← مربع تأكيد ثم SessionBloc/Firebase.
- **مصدر البيانات الفعلي:** SessionBloc + local navigation. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `Firebase SDK + GET/PATCH /v1/candidate/settings; GET /v1/candidate/device`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** ربط الإعدادات المستمرة والجهاز؛ الحفاظ على logout الحالي. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `DELETE` | ``/v1/candidate/sessions/current`` | Current Firebase token + device headers | `204` or `{status}` | Revoke server session/device grant; Firebase sign-out remains client-owned |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/settings`` | — | Account settings object | Owner only |
| `PROPOSED_REQUIRED` | `PATCH` | ``/v1/candidate/settings`` | Allowed settings fields | Updated settings | Owner; 422 validation |
| `PROPOSED_REQUIRED` | `GET` | ``/v1/candidate/device`` | Device header | `{status, registered_device, bound_at, reset_request?}` | Owner; server-owned binding |

## S045 — المساعدة والدعم / Help Support

- **المسار:** `/support` · **المصدر:** `lib/src/features/profile/presentation/screens/profile_screens.dart` · **الوحدة:** `profile` · **الحالة الحالية:** `UI_ONLY`.
- **الصورة الفعلية:** [`S045_help_support_fixture_default.png`](screenshots/S045_help_support_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** دليل روابط FAQ والتواصل وعن التطبيق. الوصول: من S018 أو S038 أو S044.
- **تفاعل المستخدم:** عن الأكاديمية/FAQ/تواصل ← ينتقل لمسارات محلية.
- **مصدر البيانات الفعلي:** Static links. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** اعتماد قنوات الدعم والنص. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **التكامل:** `NOT_REQUIRED` / محلي أو محتوى ثابت بحسب الشاشة؛ لا تختلق API لهذا العرض.

## S046 — التواصل مع الدعم / Contact Support

- **المسار:** `/support/contact` · **المصدر:** `lib/src/features/profile/presentation/screens/profile_screens.dart` · **الوحدة:** `profile` · **الحالة الحالية:** `PARTIAL`.
- **الصورة الفعلية:** [`S046_contact_support_fixture_default.png`](screenshots/S046_contact_support_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** إرسال تذكرة دعم أو طلب إعادة ضبط جهاز أو موضوع حذف. الوصول: من S045 أو S040 أو S042 عبر query `topic`.
- **تفاعل المستخدم:** إرسال طلب ← debug: إقرار محلي؛ real: AccountRequestsCubit→CandidateApiGateway؛ طلب إعادة ضبط الجهاز ← نفس الشاشة بموضوع device-reset ولا تعيد الربط محليًا.
- **مصدر البيانات الفعلي:** في debug `DemoAccountRequestsRepository`؛ في real `ApiAccountRequestsRepository` عبر `CandidateApiGateway`، والـendpoint غير مُتحقَّق.. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `POST /v1/candidate/support-requests; POST /v1/candidate/device-reset-requests`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** مطابقة استجابة تذكرة الدعم/الطلب وإظهار رقمها إن توفر. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `POST` | ``/v1/candidate/device-reset-requests`` | `{reason}` | `{request_id, status: pending}` | Owner; **does not** reset binding locally |
| `PROPOSED_REQUIRED` | `POST` | ``/v1/candidate/support-requests`` | `{subject, message, category?}` | `{ticket_id, status, created_at}` | Owner; abuse protection |

## S047 — الأسئلة الشائعة / Faq

- **المسار:** `/support/faq` · **المصدر:** `lib/src/features/profile/presentation/screens/profile_screens.dart` · **الوحدة:** `profile` · **الحالة الحالية:** `UI_ONLY`.
- **الصورة الفعلية:** [`S047_faq_fixture_default.png`](screenshots/S047_faq_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** أجوبة دعم ثابتة قابلة للتوسيع. الوصول: من S045.
- **تفاعل المستخدم:** فتح سؤال ← ExpansionTile يعرض جوابًا ثابتًا.
- **مصدر البيانات الفعلي:** Static text. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** اعتماد إجابات FAQ قبل الإصدار. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **التكامل:** `NOT_REQUIRED` / محلي أو محتوى ثابت بحسب الشاشة؛ لا تختلق API لهذا العرض.

## S048 — حالة التطبيق / Application Status

- **المسار:** `/status/:issue` · **المصدر:** `lib/src/features/app_status/presentation/screens/app_status_screens.dart` · **الوحدة:** `app_status` · **الحالة الحالية:** `PARTIAL`.
- **الصورة الفعلية:** [`S048_application_status_fixture_default.png`](screenshots/S048_application_status_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** عرض حالة خطأ/صيانة/جلسة مع مسار تعافٍ. الوصول: من `/status/:issue` أو release redirect للـlegacy.
- **تفاعل المستخدم:** إعادة المحاولة/الرجوع ← انتقال إلى الصفحة السابقة أو الرئيسية؛ لا يعيد HTTP request.
- **مصدر البيانات الفعلي:** Local route issue enum. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** ربط زر retry بالعملية الفاشلة إن تقرر؛ الآن تنقل فقط. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **التكامل:** `NOT_REQUIRED` / محلي أو محتوى ثابت بحسب الشاشة؛ لا تختلق API لهذا العرض.

## S049 — تحديث مطلوب / Update Required

- **المسار:** `/update-required` · **المصدر:** `lib/src/features/app_status/presentation/screens/app_status_screens.dart` · **الوحدة:** `app_status` · **الحالة الحالية:** `UI_ONLY`.
- **الصورة الفعلية:** [`S049_update_required_fixture_default.png`](screenshots/S049_update_required_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** إظهار تحديث إجباري أو اختياري حسب query. الوصول: مسار `/update-required` مسجل؛ لا فحص startup موصول.
- **تفاعل المستخدم:** تحديث/عودة ← واجهة محلية من query mandatory؛ لا سياسة startup مثبتة.
- **مصدر البيانات الفعلي:** Local query flag. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/app/version`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** فحص نسخة startup وفتح رابط متجر موثوق بعد عقد الخادم. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.

| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |
|---|---|---|---|---|---|
| `PROPOSED_REQUIRED` | `GET` | ``/v1/app/version`` | `platform`, installed version/build | `{min_version, latest_version, mandatory, store_url}` | Public; signed/controlled policy recommended |

## S050 — صفحة غير معروفة / Unknown Route

- **المسار:** `unmatched URL (errorBuilder)` · **المصدر:** `lib/src/features/app_status/presentation/screens/app_status_screens.dart` · **الوحدة:** `app_status` · **الحالة الحالية:** `COMPLETE`.
- **الصورة الفعلية:** [`S050_unknown_route_fixture_default.png`](screenshots/S050_unknown_route_fixture_default.png). جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.
- **الغرض والدخول:** معالجة أي مسار غير معروف. الوصول: GoRouter `errorBuilder` لأي URL بلا route.
- **تفاعل المستخدم:** العودة للرئيسية ← GoRouter errorBuilder ومسار تعافٍ.
- **مصدر البيانات الفعلي:** Local GoRouter error state. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **المصادقة/الموافقة/استحقاق المقرر:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **حالات التحميل والخطأ والفراغ:** تُعرض حسب الحالة الموجودة في المصدر؛ ما لم يُذكر صراحةً فاختبارها مع Laravel مطلوب. **العائق:** لا عمل وظيفي مؤكد لهذه الشاشة بذاتها. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **التكامل:** `NOT_REQUIRED` / محلي أو محتوى ثابت بحسب الشاشة؛ لا تختلق API لهذا العرض.
