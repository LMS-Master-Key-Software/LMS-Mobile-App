# الدليل الكامل لشاشات Master Key Academy

المصدر الأساسي: `app_router.dart` وملفات الشاشات و`ApiContract` وطبقة الحالة. هذه مراجعة وثائقية ثابتة؛ لا تعني اختبار نقر أو API حي. تاريخ المراجعة 2026-10-27.

## طريقة العد والحالة

- 97 تعريف `GoRoute`؛ تعد الشاشات المشتركة مرة واحدة، وتُفصل تبويبات Home الخمسة وLegacy الخمسة؛ وتضاف واجهة 404 عبر `errorBuilder` = **103 واجهات**.
- **50** شاشة ضمن مسارات الإنتاج، **45** legacy لا تدخل رحلة المرشح، **8** debug فقط. شاشة إطلاق النظام native خارج عد Dart.
- الحالة التنفيذية واحدة لكل شاشة. `BACKEND_BLOCKED` يعني أن واجهة real تحجب البيانات بوضوح؛ `MOCK_ONLY` يعني تفاعلًا محليًا في debug. قد تكون الشاشة `PARTIAL` وواجهتها الخلفية محجوبة في الوقت نفسه، لذلك حالة الخادم موثقة مستقلة.
- «يمكن الوصول في release» لا تساوي «جاهزة للإنتاج». فحص الصلاحيات المحلي إرشادي؛ الخادم هو السلطة.

تعني علامة «تسجيل دخول/موافقة/استحقاق» سياسة البيانات المحمية المطلوبة من الخادم؛ لا تعني وجود `AuthGate` على كل route. بعض مسارات Dental مسجلة مباشرة وتعتمد على `DentalAccessGate` أو حالة داخل الشاشة، فلا تعد حماية خادم.

## الملخص

| النطاق | العدد |
|---|---:|
|إنتاج|50|
|قديم Legacy|45|
|Debug|8|
|**الإجمالي**|**103**|

| الحالة التنفيذية | العدد |
|---|---:|
| `COMPLETE` | 9 |
| `PARTIAL` | 8 |
| `MOCK_ONLY` | 21 |
| `UI_ONLY` | 7 |
| `BACKEND_BLOCKED` | 5 |
| `BROKEN` | 0 |
| `LEGACY` | 45 |
| `DEBUG_ONLY` | 8 |

## جدول جميع الشاشات

| ID | الاسم العربي / English | Route | الملف | الوحدة | الحالة | النطاق |
|---|---|---|---|---|---|---|
| [S001](#s001) | التحقق من المستند / Document Verification | `/dental/document` | `lib/src/features/dental/presentation/screens/candidate_screens.dart` | dental | `PARTIAL` | production |
| [S002](#s002) | الملف الشخصي للمرشح / Candidate Profile | `/dental/profile` | `lib/src/features/dental/presentation/screens/candidate_screens.dart` | dental | `PARTIAL` | production |
| [S003](#s003) | مراجعة الملف الشخصي / Candidate Profile Review | `/dental/profile/review` | `lib/src/features/dental/presentation/screens/candidate_screens.dart` | dental | `MOCK_ONLY` | production |
| [S004](#s004) | حالة التحقق / Verification Status | `/dental/verification` | `lib/src/features/dental/presentation/screens/candidate_screens.dart` | dental | `MOCK_ONLY` | production |
| [S005](#s005) | ترحيب المرشح / Candidate Welcome | `/dental/welcome` | `lib/src/features/dental/presentation/screens/candidate_screens.dart` | dental | `MOCK_ONLY` | production |
| [S006](#s006) | نسيت كلمة المرور / Forgot Password | `/forgot-password` | `lib/src/features/auth/presentation/screens/forgot_password_screen.dart` | auth | `COMPLETE` | production |
| [S007](#s007) | تسجيل الدخول / Login | `/login` | `lib/src/features/auth/presentation/screens/login_screen.dart` | auth | `COMPLETE` | production |
| [S008](#s008) | التعريف الأولي / Onboarding | `/onboarding` | `lib/src/features/onboarding/presentation/screens/onboarding_page.dart` | onboarding | `COMPLETE` | production |
| [S009](#s009) | تغيير كلمة المرور / Change Password | `/profile/change-password` | `lib/src/features/auth/presentation/screens/change_password_screen.dart` | auth | `COMPLETE` | production |
| [S010](#s010) | إعادة تعيين كلمة المرور / Reset Password | `/reset-password` | `lib/src/features/auth/presentation/screens/reset_password_screen.dart` | auth | `COMPLETE` | production |
| [S011](#s011) | إنشاء حساب / Signup | `/signup` | `lib/src/features/auth/presentation/screens/signup_screen.dart` | auth | `COMPLETE` | production |
| [S012](#s012) | شاشة البداية / Splash | `/splash` | `lib/src/features/splash/presentation/screens/splash_screen.dart` | splash | `COMPLETE` | production |
| [S013](#s013) | تأكيد البريد الإلكتروني / Verify Email | `/verify-email` | `lib/src/features/auth/presentation/screens/verify_email_screen.dart` | auth | `COMPLETE` | production |
| [S014](#s014) | الرئيسية السنية / Dental Home | `/` (tab 1) | `lib/src/features/home/presentation/screens/dental_home_tabs.dart` | home | `MOCK_ONLY` | production |
| [S015](#s015) | مستواي في التبويبات / Dental Level | `/` (tab 2) | `lib/src/features/home/presentation/screens/dental_home_tabs.dart` | home | `MOCK_ONLY` | production |
| [S016](#s016) | تعلمي في التبويبات / Dental Learning | `/` (tab 3) | `lib/src/features/home/presentation/screens/dental_home_tabs.dart` | home | `MOCK_ONLY` | production |
| [S017](#s017) | النقاشات في التبويبات / Dental Discussions | `/` (tab 4) | `lib/src/features/home/presentation/screens/dental_home_tabs.dart` | home | `MOCK_ONLY` | production |
| [S018](#s018) | الملف الشخصي في التبويبات / Dental Profile | `/` (tab 5) | `lib/src/features/home/presentation/screens/dental_home_tabs.dart` | home | `MOCK_ONLY` | production |
| [S019](#s019) | لوحة المرشح / Dental Dashboard | `/dental/dashboard` | `lib/src/features/dental/presentation/screens/level_screens.dart` | dental | `MOCK_ONLY` | production |
| [S020](#s020) | سجل التعلم السني / Dental Learning History | `/dental/learning-history` | `lib/src/features/dental/presentation/screens/level_screens.dart` | dental | `MOCK_ONLY` | production |
| [S021](#s021) | مكتبة المستوى / Level Library | `/dental/level/:level` | `lib/src/features/dental/presentation/screens/level_screens.dart` | dental | `MOCK_ONLY` | production |
| [S022](#s022) | تفاصيل المقرر السني / Dental Module | `/dental/module/:id` | `lib/src/features/dental/presentation/screens/level_screens.dart` | dental | `MOCK_ONLY` | production |
| [S023](#s023) | مستواي / My Level | `/dental/my-level` | `lib/src/features/dental/presentation/screens/level_screens.dart` | dental | `MOCK_ONLY` | production |
| [S024](#s024) | إشعار حماية المحتوى / Content Protection | `/dental/content-protection` | `lib/src/features/dental/presentation/screens/dental_account_screen.dart` | dental | `UI_ONLY` | production |
| [S025](#s025) | تفاصيل المحاضرة / Dental Lecture | `/dental/module/:module/lecture/:lecture` | `lib/src/features/dental/presentation/screens/lecture_screens.dart` | dental | `MOCK_ONLY` | production |
| [S026](#s026) | مشغل المحاضرة / Dental Player | `/dental/module/:module/lecture/:lecture/player, /dental/module/:module/lecture/:lecture/fullscreen` | `lib/src/features/dental/presentation/screens/lecture_screens.dart` | dental | `MOCK_ONLY` | production |
| [S027](#s027) | اختبار المحاضرة / Dental Quiz | `/dental/module/:module/lecture/:lecture/quiz` | `lib/src/features/dental/presentation/screens/dental_quiz_screen.dart` | dental | `MOCK_ONLY` | production |
| [S028](#s028) | نتيجة اختبار المحاضرة / Dental Quiz Result | `/dental/module/:module/lecture/:lecture/quiz/result` | `lib/src/features/dental/presentation/screens/dental_quiz_screen.dart` | dental | `MOCK_ONLY` | production |
| [S029](#s029) | محادثة المقرر / Dental Conversation | `/dental/module/:id/conversation` | `lib/src/features/dental/presentation/screens/dental_community_screen.dart` | dental | `MOCK_ONLY` | production |
| [S030](#s030) | أسئلة المحاضرة / Dental Ask | `/dental/module/:module/lecture/:lecture/ask` | `lib/src/features/dental/presentation/screens/dental_community_screen.dart` | dental | `MOCK_ONLY` | production |
| [S031](#s031) | تفاصيل سؤال المحاضرة / Dental Ask Detail | `/dental/module/:module/lecture/:lecture/ask/:post` | `lib/src/features/dental/presentation/screens/dental_community_screen.dart` | dental | `MOCK_ONLY` | production |
| [S032](#s032) | كتابة سؤال للمحاضرة / Dental Ask Compose | `/dental/module/:module/lecture/:lecture/ask/compose` | `lib/src/features/dental/presentation/screens/dental_community_screen.dart` | dental | `MOCK_ONLY` | production |
| [S033](#s033) | الإعلانات / Dental Announcements | `/dental/announcements` | `lib/src/features/dental/presentation/screens/dental_account_screen.dart` | dental | `BACKEND_BLOCKED` | production |
| [S034](#s034) | تفاصيل الإعلان / Dental Announcement Detail | `/dental/announcements/:id` | `lib/src/features/dental/presentation/screens/dental_account_screen.dart` | dental | `BACKEND_BLOCKED` | production |
| [S035](#s035) | الإشعارات / Notifications | `/notifications` | `lib/src/features/home/presentation/screens/notifications_screen.dart` | home | `BACKEND_BLOCKED` | production |
| [S036](#s036) | تفاصيل الإشعار / Notification Detail | `/notifications/:id` | `lib/src/features/home/presentation/screens/notifications_screen.dart` | home | `BACKEND_BLOCKED` | production |
| [S037](#s037) | تفضيلات الإشعارات / Notification Settings | `/profile/notifications` | `lib/src/features/profile/presentation/screens/account_extension_screens.dart` | profile | `PARTIAL` | production |
| [S038](#s038) | عن الأكاديمية / About Academy | `/about` | `lib/src/features/profile/presentation/screens/account_extension_screens.dart` | profile | `UI_ONLY` | production |
| [S039](#s039) | طلب تسجيل الدخول / Auth Required | `/auth-required` | `lib/src/features/profile/presentation/screens/profile_screens.dart` | profile | `UI_ONLY` | production |
| [S040](#s040) | الجهاز المسجل / Device Info | `/dental/device` | `lib/src/features/dental/presentation/screens/dental_account_screen.dart` | dental | `BACKEND_BLOCKED` | production |
| [S041](#s041) | المستند القانوني / Legal Document | `/legal/terms, /legal/privacy` | `lib/src/features/auth/presentation/screens/legal_document_screen.dart` | auth | `UI_ONLY` | production |
| [S042](#s042) | حذف الحساب / Account Deletion | `/profile/delete-account` | `lib/src/features/profile/presentation/screens/account_extension_screens.dart` | profile | `PARTIAL` | production |
| [S043](#s043) | تعديل الملف الشخصي / Edit Profile | `/profile/edit` | `lib/src/features/profile/presentation/screens/profile_screens.dart` | profile | `PARTIAL` | production |
| [S044](#s044) | إعدادات الحساب / Account Settings | `/profile/settings` | `lib/src/features/profile/presentation/screens/profile_screens.dart` | profile | `PARTIAL` | production |
| [S045](#s045) | المساعدة والدعم / Help Support | `/support` | `lib/src/features/profile/presentation/screens/profile_screens.dart` | profile | `UI_ONLY` | production |
| [S046](#s046) | التواصل مع الدعم / Contact Support | `/support/contact` | `lib/src/features/profile/presentation/screens/profile_screens.dart` | profile | `PARTIAL` | production |
| [S047](#s047) | الأسئلة الشائعة / Faq | `/support/faq` | `lib/src/features/profile/presentation/screens/profile_screens.dart` | profile | `UI_ONLY` | production |
| [S048](#s048) | حالة التطبيق / Application Status | `/status/:issue` | `lib/src/features/app_status/presentation/screens/app_status_screens.dart` | app_status | `PARTIAL` | production |
| [S049](#s049) | تحديث مطلوب / Update Required | `/update-required` | `lib/src/features/app_status/presentation/screens/app_status_screens.dart` | app_status | `UI_ONLY` | production |
| [S050](#s050) | صفحة غير معروفة / Unknown Route | `unmatched URL (errorBuilder)` | `lib/src/features/app_status/presentation/screens/app_status_screens.dart` | app_status | `COMPLETE` | production |
| [S051](#s051) | شهاداتي القديمة / My Certificates | `/certificates` | `lib/src/features/learning/presentation/screens/certificate_screens.dart` | learning | `LEGACY` | legacy |
| [S052](#s052) | تفاصيل مقرر قديم / Course Detail | `/course/:id` | `lib/src/features/courses/presentation/screens/course_detail_screen.dart` | courses | `LEGACY` | legacy |
| [S053](#s053) | إعلانات مقرر قديم / Course Announcements | `/course/:id/announcements` | `lib/src/features/study/presentation/screens/community_screen.dart` | study | `LEGACY` | legacy |
| [S054](#s054) | اسأل المدرب القديم / Ask Instructor | `/course/:id/ask` | `lib/src/features/study/presentation/screens/community_screen.dart` | study | `LEGACY` | legacy |
| [S055](#s055) | شهادة تجريبية / Certificate | `/course/:id/certificate` | `lib/src/features/learning/presentation/screens/certificate_screens.dart` | learning | `LEGACY` | legacy |
| [S056](#s056) | الدفع التجريبي / Checkout | `/course/:id/checkout` | `lib/src/features/learning/presentation/screens/checkout_screens.dart` | learning | `LEGACY` | legacy |
| [S057](#s057) | منهج مقرر قديم / Curriculum | `/course/:id/curriculum` | `lib/src/features/learning/presentation/screens/learning_screens.dart` | learning | `LEGACY` | legacy |
| [S058](#s058) | نقاش مقرر قديم / Course Discussion | `/course/:id/discussion` | `lib/src/features/study/presentation/screens/community_screen.dart` | study | `LEGACY` | legacy |
| [S059](#s059) | ملف المدرب القديم / Instructor Profile | `/course/:id/instructor` | `lib/src/features/study/presentation/screens/course_extensions_screen.dart` | study | `LEGACY` | legacy |
| [S060](#s060) | درس قديم / Learning Lesson | `/course/:id/lesson/:lesson` | `lib/src/features/learning/presentation/screens/learning_screens.dart` | learning | `LEGACY` | legacy |
| [S061](#s061) | ملاحظات درس قديم / Lesson Notes | `/course/:id/lesson/:lesson/notes` | `lib/src/features/study/presentation/screens/course_extensions_screen.dart` | study | `LEGACY` | legacy |
| [S062](#s062) | طريقة دفع تجريبية / Payment Method | `/course/:id/payment/method` | `lib/src/features/learning/presentation/screens/checkout_screens.dart` | learning | `LEGACY` | legacy |
| [S063](#s063) | معالجة دفع تجريبية / Payment Processing | `/course/:id/payment/processing/:outcome` | `lib/src/features/learning/presentation/screens/checkout_screens.dart` | learning | `LEGACY` | legacy |
| [S064](#s064) | نتيجة دفع تجريبية / Payment Result | `/course/:id/payment/result` | `lib/src/features/learning/presentation/screens/checkout_screens.dart` | learning | `LEGACY` | legacy |
| [S065](#s065) | تعليمات اختبار قديم / Quiz Instructions | `/course/:id/quiz/instructions` | `lib/src/features/learning/presentation/screens/quiz_screens.dart` | learning | `LEGACY` | legacy |
| [S066](#s066) | اختبار قديم / Quiz | `/course/:id/quiz/questions` | `lib/src/features/learning/presentation/screens/quiz_screens.dart` | learning | `LEGACY` | legacy |
| [S067](#s067) | نتيجة اختبار قديم / Quiz Result | `/course/:id/quiz/result` | `lib/src/features/learning/presentation/screens/quiz_screens.dart` | learning | `LEGACY` | legacy |
| [S068](#s068) | مراجعة اختبار قديم / Quiz Review | `/course/:id/quiz/review` | `lib/src/features/learning/presentation/screens/quiz_screens.dart` | learning | `LEGACY` | legacy |
| [S069](#s069) | موارد مقرر قديم / Course Resources | `/course/:id/resources` | `lib/src/features/study/presentation/screens/course_extensions_screen.dart` | study | `LEGACY` | legacy |
| [S070](#s070) | المنهج التفصيلي القديم / Detailed Syllabus | `/course/:id/syllabus` | `lib/src/features/study/presentation/screens/course_extensions_screen.dart` | study | `LEGACY` | legacy |
| [S071](#s071) | مرشحات متقدمة قديمة / Advanced Filters | `/courses/filters` | `lib/src/features/courses/presentation/screens/advanced_filters_screen.dart` | courses | `LEGACY` | legacy |
| [S072](#s072) | تعلمي القديم / My Learning | `/my-learning` | `lib/src/features/learning/presentation/screens/learning_screens.dart` | learning | `LEGACY` | legacy |
| [S073](#s073) | سجل مشتريات تجريبي / Purchase History | `/profile/purchases` | `lib/src/features/profile/presentation/screens/profile_screens.dart` | profile | `LEGACY` | legacy |
| [S074](#s074) | إحصاءات تعلم قديمة / Learning Stats | `/profile/statistics` | `lib/src/features/profile/presentation/screens/profile_screens.dart` | profile | `LEGACY` | legacy |
| [S075](#s075) | استكشاف تخصصات قديم / Specialty Explore | `/specialties` | `lib/src/features/study/presentation/screens/course_extensions_screen.dart` | study | `LEGACY` | legacy |
| [S076](#s076) | ملخص تخصص قديم / Specialty Overview | `/specialties/:category` | `lib/src/features/study/presentation/screens/course_extensions_screen.dart` | study | `LEGACY` | legacy |
| [S077](#s077) | إنجازات قديمة / Achievements | `/student/achievements` | `lib/src/features/study/presentation/screens/student_hub_screen.dart` | study | `LEGACY` | legacy |
| [S078](#s078) | لوحة طالب قديمة / Student Dashboard | `/student/dashboard` | `lib/src/features/study/presentation/screens/student_hub_screen.dart` | study | `LEGACY` | legacy |
| [S079](#s079) | مركز اختبارات قديم / Exam Center | `/student/exams` | `lib/src/features/study/presentation/screens/student_hub_screen.dart` | study | `LEGACY` | legacy |
| [S080](#s080) | أداء اختبار قديم / Exam Performance | `/student/exams/:id/performance` | `lib/src/features/study/presentation/screens/student_hub_screen.dart` | study | `LEGACY` | legacy |
| [S081](#s081) | أهداف تعلم قديمة / Learning Goals | `/student/goals` | `lib/src/features/study/presentation/screens/student_hub_screen.dart` | study | `LEGACY` | legacy |
| [S082](#s082) | الأداء العام القديم / Overall Performance | `/student/performance` | `lib/src/features/study/presentation/screens/student_hub_screen.dart` | study | `LEGACY` | legacy |
| [S083](#s083) | مقررات حديثة قديمة / Recent Courses | `/student/recent` | `lib/src/features/study/presentation/screens/student_hub_screen.dart` | study | `LEGACY` | legacy |
| [S084](#s084) | تفضيلات التذكير القديمة / Reminder Preferences | `/student/reminders` | `lib/src/features/study/presentation/screens/community_screen.dart` | study | `LEGACY` | legacy |
| [S085](#s085) | جدول الدراسة القديم / Study Schedule | `/student/schedule` | `lib/src/features/study/presentation/screens/student_hub_screen.dart` | study | `LEGACY` | legacy |
| [S086](#s086) | دروس محفوظة قديمة / Bookmarked Lessons | `/study/bookmarked-lessons` | `lib/src/features/study/presentation/screens/course_extensions_screen.dart` | study | `LEGACY` | legacy |
| [S087](#s087) | بطاقات مراجعة قديمة / Flashcard Decks | `/study/flashcards` | `lib/src/features/study/presentation/screens/study_tools_screen.dart` | study | `LEGACY` | legacy |
| [S088](#s088) | دراسة البطاقات القديمة / Flashcard Study | `/study/flashcards/:id` | `lib/src/features/study/presentation/screens/study_tools_screen.dart` | study | `LEGACY` | legacy |
| [S089](#s089) | نتيجة البطاقات القديمة / Flashcard Result | `/study/flashcards/:id/result` | `lib/src/features/study/presentation/screens/study_tools_screen.dart` | study | `LEGACY` | legacy |
| [S090](#s090) | تدريب أسئلة قديم / Practice | `/study/practice/:id` | `lib/src/features/study/presentation/screens/study_tools_screen.dart` | study | `LEGACY` | legacy |
| [S091](#s091) | نتيجة تدريب قديم / Practice Result | `/study/practice/:id/result` | `lib/src/features/study/presentation/screens/study_tools_screen.dart` | study | `LEGACY` | legacy |
| [S092](#s092) | بنك أسئلة قديم / Question Bank | `/study/questions` | `lib/src/features/study/presentation/screens/study_tools_screen.dart` | study | `LEGACY` | legacy |
| [S093](#s093) | أسئلة محفوظة أو خاطئة قديمة / Question List | `/study/saved-questions, /study/wrong-answers` | `lib/src/features/study/presentation/screens/study_tools_screen.dart` | study | `LEGACY` | legacy |
| [S094](#s094) | أدوات دراسة قديمة / Study Tools | `/study/tools` | `lib/src/features/study/presentation/screens/study_tools_screen.dart` | study | `LEGACY` | legacy |
| [S095](#s095) | ملاحظات دعم قديمة / Feedback | `/support/feedback` | `lib/src/features/study/presentation/screens/community_screen.dart` | study | `LEGACY` | legacy |
| [S096](#s096) | سيناريوهات المرشح للتطوير / Dental Scenario | `/debug/dental-scenarios` | `lib/src/features/dental/presentation/screens/candidate_screens.dart` | dental | `DEBUG_ONLY` | debug |
| [S097](#s097) | رئيسية الفهرس القديم للتطوير / Legacy Home | `/debug/legacy-catalog` (tab 1) | `lib/src/features/home/presentation/screens/home_page.dart` | home | `DEBUG_ONLY` | debug |
| [S098](#s098) | مقررات الفهرس القديم للتطوير / Legacy Courses | `/debug/legacy-catalog` (tab 2) | `lib/src/features/home/presentation/screens/home_page.dart` | home | `DEBUG_ONLY` | debug |
| [S099](#s099) | بحث الفهرس القديم للتطوير / Legacy Search | `/debug/legacy-catalog` (tab 3) | `lib/src/features/home/presentation/screens/home_page.dart` | home | `DEBUG_ONLY` | debug |
| [S100](#s100) | المحفوظات القديمة للتطوير / Legacy Saved | `/debug/legacy-catalog` (tab 4) | `lib/src/features/home/presentation/screens/home_page.dart` | home | `DEBUG_ONLY` | debug |
| [S101](#s101) | حساب الفهرس القديم للتطوير / Legacy Account | `/debug/legacy-catalog` (tab 5) | `lib/src/features/home/presentation/screens/home_page.dart` | home | `DEBUG_ONLY` | debug |
| [S102](#s102) | معرض الواجهات للتطوير / Ui Showcase | `/debug/ui-showcase` | `lib/src/shared/widgets/ui/ui_showcase_screen.dart` | shared | `DEBUG_ONLY` | debug |
| [S103](#s103) | رمز تحقق تجريبي للتطوير / Candidate Code | `/dental/code-demo` | `lib/src/features/dental/presentation/screens/candidate_screens.dart` | dental | `DEBUG_ONLY` | debug |

## التفاصيل حسب رحلة المستخدم

## Entry, identity and verification

<a id="s001"></a>

### S001 · التحقق من المستند / Document Verification

- **الوحدة/المسار/الملف:** `dental` · `/dental/document` · `lib/src/features/dental/presentation/screens/candidate_screens.dart`. الحالة `PARTIAL`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** جمع دليل الهوية أو الدراسة قبل قرار المراجع. الوصول: من مراجعة الملف S003 أو حالة الرفض S004.
- **الأفعال المهمة:** اختيار ملف PDF/صورة ← يفتح منتقي الملفات ويحفظ الاسم/البايتات محليًا؛ رفع/استبدال ← محاكاة في debug أو multipart عبر CandidateApiGateway في real ثم تحديث الحالة؛ إلغاء/إعادة المحاولة ← يلغي CancelToken أو يعيد قراءة حالة التحقق.
- **المكتمل والبيانات الفعلية:** File picker + CandidateApiGateway / local simulation. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** مطابقة مخطط الرفع/الإلغاء/التحديث ورسائل 422 و413 و415 مع API الحقيقي. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `POST/PUT /v1/candidate/verification/document; GET /v1/candidate/verification`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S003، S004. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** مطابقة مخطط الرفع/الإلغاء/التحديث ورسائل 422 و413 و415 مع API الحقيقي. **على Backend:** تنفيذ واعتماد POST/PUT /v1/candidate/verification/document; GET /v1/candidate/verification؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DocumentVerificationScreen` في `lib/src/features/dental/presentation/screens/candidate_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s002"></a>

### S002 · الملف الشخصي للمرشح / Candidate Profile

- **الوحدة/المسار/الملف:** `dental` · `/dental/profile` · `lib/src/features/dental/presentation/screens/candidate_screens.dart`. الحالة `PARTIAL`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** استكمال بيانات المرشح الأساسية والاختيارية مع التحقق. الوصول: من ترحيب المرشح S005 أو إعدادات الحساب S044.
- **الأفعال المهمة:** مراجعة الملف ← يتحقق من الاسم والبريد ثم يحفظ محليًا أو عبر CandidateBackendRepository.
- **المكتمل والبيانات الفعلية:** CandidateCubit + unverified candidate API adapter. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** مطابقة حقول التحقق وعرض أخطاء 422 وحالة حفظ الملف. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET/PATCH /v1/candidate/profile`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S003، S001، S044. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** مطابقة حقول التحقق وعرض أخطاء 422 وحالة حفظ الملف. **على Backend:** تنفيذ واعتماد GET/PATCH /v1/candidate/profile؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `CandidateProfileScreen` في `lib/src/features/dental/presentation/screens/candidate_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s003"></a>

### S003 · مراجعة الملف الشخصي / Candidate Profile Review

- **الوحدة/المسار/الملف:** `dental` · `/dental/profile/review` · `lib/src/features/dental/presentation/screens/candidate_screens.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** التأكد من بيانات الملف قبل تقديم الوثيقة. الوصول: بعد حفظ نموذج S002.
- **الأفعال المهمة:** تعديل ← يعود إلى نموذج الملف؛ الاستمرار ← ينتقل إلى المستند.
- **المكتمل والبيانات الفعلية:** CandidateCubit. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** جلب المسودة من الخادم بعد إعادة التشغيل قبل عرض المراجعة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/profile`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S002، S001. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** جلب المسودة من الخادم بعد إعادة التشغيل قبل عرض المراجعة. **على Backend:** تنفيذ واعتماد GET /v1/candidate/profile؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `CandidateProfileReviewScreen` في `lib/src/features/dental/presentation/screens/candidate_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s004"></a>

### S004 · حالة التحقق / Verification Status

- **الوحدة/المسار/الملف:** `dental` · `/dental/verification` · `lib/src/features/dental/presentation/screens/candidate_screens.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** إظهار not submitted/pending/approved/rejected والسبب المتاح. الوصول: بعد رفع S001 ومن لوحة المرشح S014 أو صفحة المستوى S023.
- **الأفعال المهمة:** إعادة الإرسال ← يفتح شاشة المستند عند الرفض؛ فتح المستوى ← ينتقل لمسار المستوى حسب حالة CandidateCubit.
- **المكتمل والبيانات الفعلية:** CandidateCubit + unverified candidate snapshot. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** ربط قرار المراجع والسبب والمستوى من GET؛ منع أي قرار ذاتي. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/verification`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S001، S023، S014. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** ربط قرار المراجع والسبب والمستوى من GET؛ منع أي قرار ذاتي. **على Backend:** تنفيذ واعتماد GET /v1/candidate/verification؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `VerificationStatusScreen` في `lib/src/features/dental/presentation/screens/candidate_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s005"></a>

### S005 · ترحيب المرشح / Candidate Welcome

- **الوحدة/المسار/الملف:** `dental` · `/dental/welcome` · `lib/src/features/dental/presentation/screens/candidate_screens.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** شرح الجهاز الواحد والانتقال إلى حساب المرشح. الوصول: من مسار الترحيب `/dental/welcome`؛ رابط المصدر داخل onboarding يحتاج تحقق.
- **الأفعال المهمة:** إقرار الجهاز الواحد ← يغيّر مربع اختيار محليًا؛ إنشاء حساب/دخول ← ينتقل لمسار Firebase؛ بدء العرض ← سيناريو محلي في debug فقط.
- **المكتمل والبيانات الفعلية:** Local CandidateCubit. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** Demo entry can begin local candidate flow; production onboarding linkage needs validation. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة/التنقل:** S011، S007، S002. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** Demo entry can begin local candidate flow; production onboarding linkage needs validation. **على Backend:** إن طُلب حفظ موافقة سياسة الجهاز، عرّف نسخة الموافقة وتاريخها؛ لا API معتمد حاليًا. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `CandidateWelcomeScreen` في `lib/src/features/dental/presentation/screens/candidate_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s006"></a>

### S006 · نسيت كلمة المرور / Forgot Password

- **الوحدة/المسار/الملف:** `auth` · `/forgot-password` · `lib/src/features/auth/presentation/screens/forgot_password_screen.dart`. الحالة `COMPLETE`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** طلب رابط استعادة كلمة المرور. الوصول: من رابط نسيت كلمة المرور في S007.
- **الأفعال المهمة:** إرسال رابط الاستعادة ← يستخدم Firebase Auth SDK.
- **المكتمل والبيانات الفعلية:** Firebase Auth SDK. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** لا إعادة بناء للمصادقة؛ فقط تحقق تكاملي/أجهزة عند توفر البيئة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `Firebase SDK`؛ حالة العقد Firebase SDK code path.
- **الشاشات المرتبطة/التنقل:** S007، S010. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** لا إعادة بناء للمصادقة؛ فقط تحقق تكاملي/أجهزة عند توفر البيئة. **على Backend:** Firebase قائم كمسار عميل؛ يحتاج تحقق تشغيلي، وليس بديل Laravel لتسجيل الدخول. **الجاهزية:** مسار Flutter مكتمل حسب المصدر؛ التشغيل الحي يحتاج تحقق Firebase والبيئة.
- **الدليل:** `ForgotPasswordScreen` في `lib/src/features/auth/presentation/screens/forgot_password_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s007"></a>

### S007 · تسجيل الدخول / Login

- **الوحدة/المسار/الملف:** `auth` · `/login` · `lib/src/features/auth/presentation/screens/login_screen.dart`. الحالة `COMPLETE`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** تسجيل دخول المرشح عبر Firebase. الوصول: من onboarding S008 أو S011 أو طلب المصادقة S039.
- **الأفعال المهمة:** دخول ← يستخدم AuthBloc/Firebase؛ نسيت كلمة المرور/إنشاء حساب ← انتقال لمسارات المصادقة.
- **المكتمل والبيانات الفعلية:** Firebase Auth SDK. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** لا إعادة بناء للمصادقة؛ فقط تحقق تكاملي/أجهزة عند توفر البيئة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `Firebase SDK`؛ حالة العقد Firebase SDK code path.
- **الشاشات المرتبطة/التنقل:** S006، S011، S014. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** لا إعادة بناء للمصادقة؛ فقط تحقق تكاملي/أجهزة عند توفر البيئة. **على Backend:** Firebase قائم كمسار عميل؛ يحتاج تحقق تشغيلي، وليس بديل Laravel لتسجيل الدخول. **الجاهزية:** مسار Flutter مكتمل حسب المصدر؛ التشغيل الحي يحتاج تحقق Firebase والبيئة.
- **الدليل:** `LoginScreen` في `lib/src/features/auth/presentation/screens/login_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s008"></a>

### S008 · التعريف الأولي / Onboarding

- **الوحدة/المسار/الملف:** `onboarding` · `/onboarding` · `lib/src/features/onboarding/presentation/screens/onboarding_page.dart`. الحالة `COMPLETE`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** تعريف المستخدم بواجهة التطبيق وتوجيهه للحساب. الوصول: بعد Splash S012 عند أول تشغيل.
- **الأفعال المهمة:** التالي/تخطي ← يحفظ حالة التعريف ويتابع لمسار الدخول.
- **المكتمل والبيانات الفعلية:** SharedPreferences. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** لا عمل وظيفي مؤكد لهذه الشاشة بذاتها. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة/التنقل:** S012، S007، S011. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** لا عمل وظيفي مؤكد لهذه الشاشة بذاتها. **على Backend:** لا endpoint مطلوب لهذه الواجهة؛ ما يلزم هو قرار منتج/نص/سياسة عند ذكره. **الجاهزية:** جاهزة وظيفيًا في نطاقها المحلي؛ لا تعني جاهزية رحلة المنتج.
- **الدليل:** `OnboardingPage` في `lib/src/features/onboarding/presentation/screens/onboarding_page.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s009"></a>

### S009 · تغيير كلمة المرور / Change Password

- **الوحدة/المسار/الملف:** `auth` · `/profile/change-password` · `lib/src/features/auth/presentation/screens/change_password_screen.dart`. الحالة `COMPLETE`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** تغيير كلمة مرور الحساب الحالي. الوصول: من إعدادات الحساب S044.
- **الأفعال المهمة:** حفظ كلمة المرور الجديدة ← إعادة تحقق ثم تحديث عبر Firebase SDK.
- **المكتمل والبيانات الفعلية:** Firebase Auth SDK. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** لا إعادة بناء للمصادقة؛ فقط تحقق تكاملي/أجهزة عند توفر البيئة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `Firebase SDK`؛ حالة العقد Firebase SDK code path.
- **الشاشات المرتبطة/التنقل:** S044. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** لا إعادة بناء للمصادقة؛ فقط تحقق تكاملي/أجهزة عند توفر البيئة. **على Backend:** Firebase قائم كمسار عميل؛ يحتاج تحقق تشغيلي، وليس بديل Laravel لتسجيل الدخول. **الجاهزية:** مسار Flutter مكتمل حسب المصدر؛ التشغيل الحي يحتاج تحقق Firebase والبيئة.
- **الدليل:** `ChangePasswordScreen` في `lib/src/features/auth/presentation/screens/change_password_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s010"></a>

### S010 · إعادة تعيين كلمة المرور / Reset Password

- **الوحدة/المسار/الملف:** `auth` · `/reset-password` · `lib/src/features/auth/presentation/screens/reset_password_screen.dart`. الحالة `COMPLETE`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** إكمال رابط إعادة التعيين الوارد من Firebase. الوصول: من action link بعد S006.
- **الأفعال المهمة:** إعادة التعيين ← يعالج action code عبر Firebase SDK.
- **المكتمل والبيانات الفعلية:** Firebase Auth SDK. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** لا إعادة بناء للمصادقة؛ فقط تحقق تكاملي/أجهزة عند توفر البيئة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `Firebase SDK`؛ حالة العقد Firebase SDK code path.
- **الشاشات المرتبطة/التنقل:** S006، S007. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** لا إعادة بناء للمصادقة؛ فقط تحقق تكاملي/أجهزة عند توفر البيئة. **على Backend:** Firebase قائم كمسار عميل؛ يحتاج تحقق تشغيلي، وليس بديل Laravel لتسجيل الدخول. **الجاهزية:** مسار Flutter مكتمل حسب المصدر؛ التشغيل الحي يحتاج تحقق Firebase والبيئة.
- **الدليل:** `ResetPasswordScreen` في `lib/src/features/auth/presentation/screens/reset_password_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s011"></a>

### S011 · إنشاء حساب / Signup

- **الوحدة/المسار/الملف:** `auth` · `/signup` · `lib/src/features/auth/presentation/screens/signup_screen.dart`. الحالة `COMPLETE`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** إنشاء حساب Firebase مع عرض سياسة الجهاز. الوصول: من S005 أو رابط الإنشاء في S007.
- **الأفعال المهمة:** إنشاء الحساب ← تحقق حقول وسياسة الجهاز ثم Firebase SDK؛ الدخول ← يفتح شاشة الدخول.
- **المكتمل والبيانات الفعلية:** Firebase Auth SDK. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** لا إعادة بناء للمصادقة؛ فقط تحقق تكاملي/أجهزة عند توفر البيئة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `Firebase SDK`؛ حالة العقد Firebase SDK code path.
- **الشاشات المرتبطة/التنقل:** S005، S007، S013. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** لا إعادة بناء للمصادقة؛ فقط تحقق تكاملي/أجهزة عند توفر البيئة. **على Backend:** Firebase قائم كمسار عميل؛ يحتاج تحقق تشغيلي، وليس بديل Laravel لتسجيل الدخول. **الجاهزية:** مسار Flutter مكتمل حسب المصدر؛ التشغيل الحي يحتاج تحقق Firebase والبيئة.
- **الدليل:** `SignupScreen` في `lib/src/features/auth/presentation/screens/signup_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s012"></a>

### S012 · شاشة البداية / Splash

- **الوحدة/المسار/الملف:** `splash` · `/splash` · `lib/src/features/splash/presentation/screens/splash_screen.dart`. الحالة `COMPLETE`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** اختيار شاشة البداية اعتمادًا على أول تشغيل والجلسة. الوصول: من تشغيل التطبيق عبر initialLocation.
- **الأفعال المهمة:** المتابعة ← يقرر أول تشغيل/جلسة وينقل للتعريف أو الدخول.
- **المكتمل والبيانات الفعلية:** Local startup resolver + Firebase session. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** لا عمل وظيفي مؤكد لهذه الشاشة بذاتها. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `Firebase SDK`؛ حالة العقد Firebase SDK code path.
- **الشاشات المرتبطة/التنقل:** S008، S007، S014. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** لا عمل وظيفي مؤكد لهذه الشاشة بذاتها. **على Backend:** لا endpoint مطلوب لهذه الواجهة؛ ما يلزم هو قرار منتج/نص/سياسة عند ذكره. **الجاهزية:** جاهزة وظيفيًا في نطاقها المحلي؛ لا تعني جاهزية رحلة المنتج.
- **الدليل:** `SplashScreen` في `lib/src/features/splash/presentation/screens/splash_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s013"></a>

### S013 · تأكيد البريد الإلكتروني / Verify Email

- **الوحدة/المسار/الملف:** `auth` · `/verify-email` · `lib/src/features/auth/presentation/screens/verify_email_screen.dart`. الحالة `COMPLETE`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** تأكيد عنوان البريد ومتابعة المسار. الوصول: بعد التسجيل S011 أو action link.
- **الأفعال المهمة:** إرسال/إعادة إرسال التأكيد ← Firebase verification email/action code.
- **المكتمل والبيانات الفعلية:** Firebase Auth SDK. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** لا إعادة بناء للمصادقة؛ فقط تحقق تكاملي/أجهزة عند توفر البيئة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `Firebase SDK`؛ حالة العقد Firebase SDK code path.
- **الشاشات المرتبطة/التنقل:** S011، S007. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** لا إعادة بناء للمصادقة؛ فقط تحقق تكاملي/أجهزة عند توفر البيئة. **على Backend:** Firebase قائم كمسار عميل؛ يحتاج تحقق تشغيلي، وليس بديل Laravel لتسجيل الدخول. **الجاهزية:** مسار Flutter مكتمل حسب المصدر؛ التشغيل الحي يحتاج تحقق Firebase والبيئة.
- **الدليل:** `VerifyEmailScreen` في `lib/src/features/auth/presentation/screens/verify_email_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

## Candidate dashboard, courses and progress

<a id="s014"></a>

### S014 · الرئيسية السنية / Dental Home

- **الوحدة/المسار/الملف:** `home` · `/` (tab 1) · `lib/src/features/home/presentation/screens/dental_home_tabs.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** لوحة المرشح: التحقق والمستوى والمتابعة والإعلانات. الوصول: التبويب الأول من HomePage على `/`.
- **الأفعال المهمة:** متابعة التعلم/المكتبة ← يفتح المحاضرة أو My Level حسب الحالة؛ إعادة المحاولة ← يعيد refreshFromBackend عند خطأ.
- **المكتمل والبيانات الفعلية:** CandidateCubit + DentalCatalog. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** استبدال ملخص CandidateCubit/DentalCatalog بملخص خادم بعد التحقق. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/profile; GET /v1/candidate/verification; GET /v1/candidate/courses; GET /v1/candidate/announcements`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S004، S023، S025، S033، S035. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** استبدال ملخص CandidateCubit/DentalCatalog بملخص خادم بعد التحقق. **على Backend:** تنفيذ واعتماد GET /v1/candidate/profile; GET /v1/candidate/verification; GET /v1/candidate/courses; GET /v1/candidate/announcements؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DentalHomeTab` في `lib/src/features/home/presentation/screens/dental_home_tabs.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s015"></a>

### S015 · مستواي في التبويبات / Dental Level

- **الوحدة/المسار/الملف:** `home` · `/` (tab 2) · `lib/src/features/home/presentation/screens/dental_home_tabs.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** عرض مستوى المرشح ومقرراته المرئية دون فتح غير المفعل. الوصول: التبويب الثاني من HomePage على `/`.
- **الأفعال المهمة:** فتح مقرر ← يعرض مقررات DentalCatalog حسب حالة المرشح والتفعيل المحلي؛ حالة التحقق ← يفتح شاشة الحالة.
- **المكتمل والبيانات الفعلية:** CandidateCubit + DentalCatalog. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** جلب مقررات المستوى والاستحقاقات المرقمة من الخادم دون فتح باقي المقررات. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/levels; GET /v1/candidate/courses; GET /v1/candidate/entitlements`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S021، S022، S004. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** جلب مقررات المستوى والاستحقاقات المرقمة من الخادم دون فتح باقي المقررات. **على Backend:** تنفيذ واعتماد GET /v1/levels; GET /v1/candidate/courses; GET /v1/candidate/entitlements؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DentalLevelTab` في `lib/src/features/home/presentation/screens/dental_home_tabs.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s016"></a>

### S016 · تعلمي في التبويبات / Dental Learning

- **الوحدة/المسار/الملف:** `home` · `/` (tab 3) · `lib/src/features/home/presentation/screens/dental_home_tabs.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** متابعة المحاضرات والتقدم والسجل. الوصول: التبويب الثالث من HomePage على `/`.
- **الأفعال المهمة:** استئناف محاضرة/سجل التعلم ← ينتقل إلى محاضرة/تاريخ محلي.
- **المكتمل والبيانات الفعلية:** CandidateCubit local progress. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** ربط الاستئناف والتقدم وسجل المحاضرات بحساب المرشح. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET /v1/candidate/courses; GET /v1/courses/{course}/progress`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S020، S025، S027. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** ربط الاستئناف والتقدم وسجل المحاضرات بحساب المرشح. **على Backend:** تنفيذ واعتماد GET /v1/candidate/courses; GET /v1/courses/{course}/progress؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DentalLearningTab` في `lib/src/features/home/presentation/screens/dental_home_tabs.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s017"></a>

### S017 · النقاشات في التبويبات / Dental Discussions

- **الوحدة/المسار/الملف:** `home` · `/` (tab 4) · `lib/src/features/home/presentation/screens/dental_home_tabs.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** الوصول إلى Ask ومحادثات المقررات كل في نطاقه. الوصول: التبويب الرابع من HomePage على `/`.
- **الأفعال المهمة:** سؤال محاضرة/محادثة مقرر ← ينتقل للمسار المنفصل المناسب.
- **المكتمل والبيانات الفعلية:** CandidateCubit local threads. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** تحميل آخر نشاط Ask والمحادثات وفق المقرر/المحاضرة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET /v1/courses/{course}/conversation; GET /v1/courses/{course}/lectures/{lecture}/questions`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S029، S030، S031. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** تحميل آخر نشاط Ask والمحادثات وفق المقرر/المحاضرة. **على Backend:** تنفيذ واعتماد GET /v1/courses/{course}/conversation; GET /v1/courses/{course}/lectures/{lecture}/questions؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DentalDiscussionsTab` في `lib/src/features/home/presentation/screens/dental_home_tabs.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s018"></a>

### S018 · الملف الشخصي في التبويبات / Dental Profile

- **الوحدة/المسار/الملف:** `home` · `/` (tab 5) · `lib/src/features/home/presentation/screens/dental_home_tabs.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** اختصارات الملف والجهاز والإعدادات والدعم. الوصول: التبويب الخامس من HomePage على `/`.
- **الأفعال المهمة:** الملف/الجهاز/الإعدادات/الدعم ← روابط إلى شاشات الحساب.
- **المكتمل والبيانات الفعلية:** CandidateCubit local/API snapshot. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** ربط معلومات المرشح والجهاز والوثيقة بخدماتهما. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/profile; GET /v1/candidate/verification; GET /v1/candidate/device`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S002، S040، S044، S045. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** ربط معلومات المرشح والجهاز والوثيقة بخدماتهما. **على Backend:** تنفيذ واعتماد GET /v1/candidate/profile; GET /v1/candidate/verification; GET /v1/candidate/device؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DentalProfileTab` في `lib/src/features/home/presentation/screens/dental_home_tabs.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s019"></a>

### S019 · لوحة المرشح / Dental Dashboard

- **الوحدة/المسار/الملف:** `dental` · `/dental/dashboard` · `lib/src/features/dental/presentation/screens/level_screens.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** لوحة مرشح مستقلة فيها مسارات الحالة والتعلم والإشعارات. الوصول: من مسار `/dental/dashboard` وروابط داخلية؛ تتداخل مع S014.
- **الأفعال المهمة:** حالة التحقق/مستواي/السجل ← ينتقل للشاشات المسماة؛ إعلانات/إشعارات/جهاز ← ينتقل للشاشات المسماة.
- **المكتمل والبيانات الفعلية:** CandidateCubit + static DentalCatalog. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** إزالة تكرار محتوى اللوحة إن تقرر، وربط بطاقات المقررات. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/profile; GET /v1/candidate/courses; GET /v1/candidate/announcements`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S004، S023، S020، S033، S035، S040. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** إزالة تكرار محتوى اللوحة إن تقرر، وربط بطاقات المقررات. **على Backend:** تنفيذ واعتماد GET /v1/candidate/profile; GET /v1/candidate/courses; GET /v1/candidate/announcements؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DentalDashboardScreen` في `lib/src/features/dental/presentation/screens/level_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s020"></a>

### S020 · سجل التعلم السني / Dental Learning History

- **الوحدة/المسار/الملف:** `dental` · `/dental/learning-history` · `lib/src/features/dental/presentation/screens/level_screens.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** عرض المحاضرات الحديثة والمكتملة ومواضع الاستئناف. الوصول: من S019 أو تبويب التعلم S016.
- **الأفعال المهمة:** محاضرة حديثة ← يفتح المحاضرة المحفوظة محليًا؛ المكتبة ← يفتح مكتبة المستوى.
- **المكتمل والبيانات الفعلية:** CandidateCubit in-memory progress. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** مزامنة السجل/الموضع لكل مرشح وتحديثه بعد الدرس. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET /v1/courses/{course}/progress; GET /v1/courses/{course}/lectures/{lecture}/progress`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S021، S025. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** مزامنة السجل/الموضع لكل مرشح وتحديثه بعد الدرس. **على Backend:** تنفيذ واعتماد GET /v1/courses/{course}/progress; GET /v1/courses/{course}/lectures/{lecture}/progress؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DentalLearningHistoryScreen` في `lib/src/features/dental/presentation/screens/level_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s021"></a>

### S021 · مكتبة المستوى / Level Library

- **الوحدة/المسار/الملف:** `dental` · `/dental/level/:level` · `lib/src/features/dental/presentation/screens/level_screens.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** سرد مقررات مستوى محدد مع حالة فتح كل مقرر. الوصول: من S023 أو S020؛ قيمة `:level` من المسار.
- **الأفعال المهمة:** بطاقة مقرر ← تفتح DentalModuleScreen.
- **المكتمل والبيانات الفعلية:** CandidateCubit + static DentalCatalog. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** جلب الصفحة والترقيم وحالة كل مقرر من الخادم. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/levels/{level}; GET /v1/courses; GET /v1/candidate/entitlements`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S023، S022. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** جلب الصفحة والترقيم وحالة كل مقرر من الخادم. **على Backend:** تنفيذ واعتماد GET /v1/levels/{level}; GET /v1/courses; GET /v1/candidate/entitlements؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `LevelLibraryScreen` في `lib/src/features/dental/presentation/screens/level_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s022"></a>

### S022 · تفاصيل المقرر السني / Dental Module

- **الوحدة/المسار/الملف:** `dental` · `/dental/module/:id` · `lib/src/features/dental/presentation/screens/level_screens.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** تفاصيل مقرر سنّي ومنهجه ومحاضراته ونقاشه. الوصول: من بطاقة مقرر في S015/S021 أو رابط مباشر.
- **الأفعال المهمة:** محاضرة ← تفتح المحاضرة بعد فحص DentalAccessGate؛ محادثة المقرر ← تفتح النقاش العام؛ الإعلانات ← تفتح الإعلانات.
- **المكتمل والبيانات الفعلية:** CandidateCubit + static DentalCatalog. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** جلب تفاصيل المقرر والمحاضرات وقيود الاستحقاق الفعلية. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET /v1/courses/{course}; GET /v1/courses/{course}/lectures`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S021، S025، S029، S033. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** جلب تفاصيل المقرر والمحاضرات وقيود الاستحقاق الفعلية. **على Backend:** تنفيذ واعتماد GET /v1/courses/{course}; GET /v1/courses/{course}/lectures؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DentalModuleScreen` في `lib/src/features/dental/presentation/screens/level_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s023"></a>

### S023 · مستواي / My Level

- **الوحدة/المسار/الملف:** `dental` · `/dental/my-level` · `lib/src/features/dental/presentation/screens/level_screens.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** تعريف المستوى المعين وإرسال المرشح إلى مكتبته. الوصول: من S014 أو S019 أو إشعار التفعيل.
- **الأفعال المهمة:** فتح المكتبة ← يفتح مستوى المرشح المعين.
- **المكتمل والبيانات الفعلية:** CandidateCubit + static DentalCatalog. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** عرض المستوى المصادق والمقررات الفردية فقط. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/verification; GET /v1/candidate/courses`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S004، S021. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** عرض المستوى المصادق والمقررات الفردية فقط. **على Backend:** تنفيذ واعتماد GET /v1/candidate/verification; GET /v1/candidate/courses؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `MyLevelScreen` في `lib/src/features/dental/presentation/screens/level_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

## Lecture and playback

<a id="s024"></a>

### S024 · إشعار حماية المحتوى / Content Protection

- **الوحدة/المسار/الملف:** `dental` · `/dental/content-protection` · `lib/src/features/dental/presentation/screens/dental_account_screen.dart`. الحالة `UI_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** شرح حدود حماية المحتوى والجهاز والتسجيل. الوصول: من المشغل S026 أو شاشة الجهاز S040.
- **الأفعال المهمة:** العودة ← رجوع عادي من شريط الشاشة.
- **المكتمل والبيانات الفعلية:** Static text. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** اعتماد صياغة الحماية؛ واجهة الإشعار ليست تنفيذ FLAG_SECURE/DRM. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة/التنقل:** S026، S040. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** اعتماد صياغة الحماية؛ واجهة الإشعار ليست تنفيذ FLAG_SECURE/DRM. **على Backend:** لا endpoint مطلوب لهذه الواجهة؛ ما يلزم هو قرار منتج/نص/سياسة عند ذكره. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `ContentProtectionScreen` في `lib/src/features/dental/presentation/screens/dental_account_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s025"></a>

### S025 · تفاصيل المحاضرة / Dental Lecture

- **الوحدة/المسار/الملف:** `dental` · `/dental/module/:module/lecture/:lecture` · `lib/src/features/dental/presentation/screens/lecture_screens.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** عرض المحاضرة وفتح مشغلها واختبارها وAsk. الوصول: من قائمة المحاضرات S022 أو الاستئناف S016/S020.
- **الأفعال المهمة:** فتح المشغل ← ينتقل للمشغل التجريبي؛ الاختبار ← يفتح اختبار المحاضرة؛ أسئلة المحاضرة ← يفتح Ask.
- **المكتمل والبيانات الفعلية:** CandidateCubit + static DentalCatalog. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** جلب محاضرة ومرفقات مصرح بها وحالات unavailable. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET /v1/courses/{course}/lectures/{lecture}`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S022، S026، S027، S030. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** جلب محاضرة ومرفقات مصرح بها وحالات unavailable. **على Backend:** تنفيذ واعتماد GET /v1/courses/{course}/lectures/{lecture}؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DentalLectureScreen` في `lib/src/features/dental/presentation/screens/lecture_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s026"></a>

### S026 · مشغل المحاضرة / Dental Player

- **الوحدة/المسار/الملف:** `dental` · `/dental/module/:module/lecture/:lecture/player, /dental/module/:module/lecture/:lecture/fullscreen` · `lib/src/features/dental/presentation/screens/lecture_screens.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** تشغيل محاكاة محاضرة وحفظ موضعها والتنقل بين المحاضرات. الوصول: من S025؛ fullscreen مسار ثانٍ لنفس widget.
- **الأفعال المهمة:** تشغيل/إيقاف/بحث/جودة ← محاكاة موضع وتشغيل داخل CandidateCubit؛ ملء الشاشة ← يفتح مسار fullscreen المشترك؛ اكتملت/السابق/التالي ← يحدّث تقدمًا محليًا أو ينتقل لمحاضرة.
- **المكتمل والبيانات الفعلية:** CandidateCubit + simulated player. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** دمج مشغل HLS بخدمة تفويض/انتهاء/استئناف حقيقية واختبار الجهاز. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `POST /v1/courses/{course}/lectures/{lecture}/playback-authorizations; GET/PUT /v1/courses/{course}/lectures/{lecture}/progress`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S025، S024، S027، S022. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** دمج مشغل HLS بخدمة تفويض/انتهاء/استئناف حقيقية واختبار الجهاز. **على Backend:** تنفيذ واعتماد POST /v1/courses/{course}/lectures/{lecture}/playback-authorizations; GET/PUT /v1/courses/{course}/lectures/{lecture}/progress؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DentalPlayerScreen` في `lib/src/features/dental/presentation/screens/lecture_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

## Lecture quiz

<a id="s027"></a>

### S027 · اختبار المحاضرة / Dental Quiz

- **الوحدة/المسار/الملف:** `dental` · `/dental/module/:module/lecture/:lecture/quiz` · `lib/src/features/dental/presentation/screens/dental_quiz_screen.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** تعليمات وأسئلة واختيار وإرسال اختبار محاضرة. الوصول: من زر الاختبار في S025.
- **الأفعال المهمة:** بدء/اختيار/تنقل الأسئلة ← أسئلة DentalQuestions وإجابات محلية؛ إرسال ← تحذير الناقص ثم تأكيد وحساب محلي.
- **المكتمل والبيانات الفعلية:** DentalQuestions + CandidateCubit. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** استهلاك أسئلة خادم بلا إجابات صحيحة وإرسال attempt غير قابل للتكرار. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET /v1/courses/{course}/lectures/{lecture}/quiz; POST /v1/courses/{course}/lectures/{lecture}/quiz/attempts`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S025، S028. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** استهلاك أسئلة خادم بلا إجابات صحيحة وإرسال attempt غير قابل للتكرار. **على Backend:** تنفيذ واعتماد GET /v1/courses/{course}/lectures/{lecture}/quiz; POST /v1/courses/{course}/lectures/{lecture}/quiz/attempts؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DentalQuizScreen` في `lib/src/features/dental/presentation/screens/dental_quiz_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s028"></a>

### S028 · نتيجة اختبار المحاضرة / Dental Quiz Result

- **الوحدة/المسار/الملف:** `dental` · `/dental/module/:module/lecture/:lecture/quiz/result` · `lib/src/features/dental/presentation/screens/dental_quiz_screen.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** عرض النتيجة والمراجعة وإعادة المحاولة التجريبية. الوصول: بعد إرسال S027 أو مسار النتيجة.
- **الأفعال المهمة:** مراجعة الإجابات ← يعرض المحلي إن كانت الإجابات صالحة وإلا حالة غير متاح؛ إعادة المحاولة ← يفتح الاختبار من جديد.
- **المكتمل والبيانات الفعلية:** CandidateCubit local attempts. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** عرض نتيجة وخطأ ومراجعة attempt من الخادم حسب السياسة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET /v1/courses/{course}/lectures/{lecture}/quiz/attempts; GET /v1/courses/{course}/lectures/{lecture}/quiz/attempts/{attempt}`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S027، S025. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** عرض نتيجة وخطأ ومراجعة attempt من الخادم حسب السياسة. **على Backend:** تنفيذ واعتماد GET /v1/courses/{course}/lectures/{lecture}/quiz/attempts; GET /v1/courses/{course}/lectures/{lecture}/quiz/attempts/{attempt}؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DentalQuizResultScreen` في `lib/src/features/dental/presentation/screens/dental_quiz_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

## Lecture Ask and course conversation

<a id="s029"></a>

### S029 · محادثة المقرر / Dental Conversation

- **الوحدة/المسار/الملف:** `dental` · `/dental/module/:id/conversation` · `lib/src/features/dental/presentation/screens/dental_community_screen.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** محادثة عامة مرتبطة بمقرر واحد. الوصول: من تفاصيل المقرر S022 أو تبويب النقاشات S017.
- **الأفعال المهمة:** إرسال رسالة/رد ← يحفظ في CandidateCubit لمقرر واحد؛ تبليغ ← يسجل بلاغًا محليًا.
- **المكتمل والبيانات الفعلية:** CandidateCubit local thread. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** جلب/إرسال/رد/تبليغ مع اعتدال وتحميل صفحات. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET/POST /v1/courses/{course}/conversation; POST /v1/courses/{course}/conversation/{post}/reports`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S022، S017. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** جلب/إرسال/رد/تبليغ مع اعتدال وتحميل صفحات. **على Backend:** تنفيذ واعتماد GET/POST /v1/courses/{course}/conversation; POST /v1/courses/{course}/conversation/{post}/reports؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DentalConversationScreen` في `lib/src/features/dental/presentation/screens/dental_community_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s030"></a>

### S030 · أسئلة المحاضرة / Dental Ask

- **الوحدة/المسار/الملف:** `dental` · `/dental/module/:module/lecture/:lecture/ask` · `lib/src/features/dental/presentation/screens/dental_community_screen.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** عرض أسئلة Ask الخاصة بمحاضرة واحدة. الوصول: من تفاصيل المحاضرة S025 أو S017.
- **الأفعال المهمة:** اسأل سؤالًا ← يفتح compose للمحاضرة؛ فتح سؤال ← يفتح تفاصيل thread.
- **المكتمل والبيانات الفعلية:** CandidateCubit local threads. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** جلب أسئلة المحاضرة وتحميل صفحات وحالات فراغ وخطأ. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET/POST /v1/courses/{course}/lectures/{lecture}/questions`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S025، S031، S032. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** جلب أسئلة المحاضرة وتحميل صفحات وحالات فراغ وخطأ. **على Backend:** تنفيذ واعتماد GET/POST /v1/courses/{course}/lectures/{lecture}/questions؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DentalAskScreen` في `lib/src/features/dental/presentation/screens/dental_community_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s031"></a>

### S031 · تفاصيل سؤال المحاضرة / Dental Ask Detail

- **الوحدة/المسار/الملف:** `dental` · `/dental/module/:module/lecture/:lecture/ask/:post` · `lib/src/features/dental/presentation/screens/dental_community_screen.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** عرض سؤال Ask وردوده والتبليغ عنه. الوصول: من عنصر السؤال في S030.
- **الأفعال المهمة:** رد ← يفتح compose مع reply ID؛ تبليغ ← سبب من bottom sheet وحفظ محلي.
- **المكتمل والبيانات الفعلية:** CandidateCubit local threads. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** تفاصيل thread/ردود/تبليغ من API وربط moderation. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `GET/POST /v1/courses/{course}/lectures/{lecture}/questions; POST /v1/courses/{course}/lectures/{lecture}/questions/{post}/reports`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S030، S032. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** تفاصيل thread/ردود/تبليغ من API وربط moderation. **على Backend:** تنفيذ واعتماد GET/POST /v1/courses/{course}/lectures/{lecture}/questions; POST /v1/courses/{course}/lectures/{lecture}/questions/{post}/reports؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DentalAskDetailScreen` في `lib/src/features/dental/presentation/screens/dental_community_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s032"></a>

### S032 · كتابة سؤال للمحاضرة / Dental Ask Compose

- **الوحدة/المسار/الملف:** `dental` · `/dental/module/:module/lecture/:lecture/ask/compose` · `lib/src/features/dental/presentation/screens/dental_community_screen.dart`. الحالة `MOCK_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** كتابة سؤال أو رد على سؤال محدد. الوصول: من S030 أو زر الرد في S031.
- **الأفعال المهمة:** حفظ سؤال/رد ← تحقق النص ثم إضافة محلية للنطاق الصحيح.
- **المكتمل والبيانات الفعلية:** CandidateCubit local threads. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** إرسال سؤال/رد وإظهار حالة الاعتدال والخطأ. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح نعم؛ استحقاق مقرر فردي نعم. المصدر الخارجي/العقد: `POST /v1/courses/{course}/lectures/{lecture}/questions`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S030، S031. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** إرسال سؤال/رد وإظهار حالة الاعتدال والخطأ. **على Backend:** تنفيذ واعتماد POST /v1/courses/{course}/lectures/{lecture}/questions؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DentalAskComposeScreen` في `lib/src/features/dental/presentation/screens/dental_community_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

## Notifications and announcements

<a id="s033"></a>

### S033 · الإعلانات / Dental Announcements

- **الوحدة/المسار/الملف:** `dental` · `/dental/announcements` · `lib/src/features/dental/presentation/screens/dental_account_screen.dart`. الحالة `BACKEND_BLOCKED`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** عرض feed الإعلانات المؤهلة للمرشح. الوصول: من لوحة المرشح S019 أو تفاصيل المقرر S022.
- **الأفعال المهمة:** فتح إعلان ← debug: إعلان مثال؛ real: حالة غير متاح.
- **المكتمل والبيانات الفعلية:** في debug بيانات مثال؛ في `ApiRuntimeMode.real` حالة غير متاح صريحة ولا fallback تجريبي.. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** جلب feed الحقيقي والترقيم بعد تثبيت schema. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/announcements`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S019، S022، S034. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** جلب feed الحقيقي والترقيم بعد تثبيت schema. **على Backend:** تنفيذ واعتماد GET /v1/candidate/announcements؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DentalAnnouncementsScreen` في `lib/src/features/dental/presentation/screens/dental_account_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s034"></a>

### S034 · تفاصيل الإعلان / Dental Announcement Detail

- **الوحدة/المسار/الملف:** `dental` · `/dental/announcements/:id` · `lib/src/features/dental/presentation/screens/dental_account_screen.dart`. الحالة `BACKEND_BLOCKED`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** عرض إعلان محدد. الوصول: من بطاقة الإعلان في S033.
- **الأفعال المهمة:** عرض تفاصيل إعلان ← debug: محتوى مثال؛ real: غير متاح.
- **المكتمل والبيانات الفعلية:** في debug بيانات مثال؛ في `ApiRuntimeMode.real` حالة غير متاح صريحة ولا fallback تجريبي.. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** جلب إعلان ID ومراجعة صلاحية الهدف. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/announcements/{id}`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S033. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** جلب إعلان ID ومراجعة صلاحية الهدف. **على Backend:** تنفيذ واعتماد GET /v1/candidate/announcements/{id}؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DentalAnnouncementDetailScreen` في `lib/src/features/dental/presentation/screens/dental_account_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s035"></a>

### S035 · الإشعارات / Notifications

- **الوحدة/المسار/الملف:** `home` · `/notifications` · `lib/src/features/home/presentation/screens/notifications_screen.dart`. الحالة `BACKEND_BLOCKED`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** عرض إشعارات المرشح وحالة قراءتها. الوصول: من لوحة المرشح S019 أو تبويب الحساب.
- **الأفعال المهمة:** فتح إشعار ← debug: يعلّم مقروءًا محليًا ويفتح التفاصيل؛ real: غير متاح؛ إعدادات الإشعارات ← يفتح التفضيلات.
- **المكتمل والبيانات الفعلية:** في debug بيانات مثال؛ في `ApiRuntimeMode.real` حالة غير متاح صريحة ولا fallback تجريبي.. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** جلب القائمة وحالة القراءة وربط أهداف آمنة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/notifications; PATCH /v1/candidate/notifications/{id}`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S019، S036، S037. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** جلب القائمة وحالة القراءة وربط أهداف آمنة. **على Backend:** تنفيذ واعتماد GET /v1/candidate/notifications; PATCH /v1/candidate/notifications/{id}؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `NotificationsScreen` في `lib/src/features/home/presentation/screens/notifications_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s036"></a>

### S036 · تفاصيل الإشعار / Notification Detail

- **الوحدة/المسار/الملف:** `home` · `/notifications/:id` · `lib/src/features/home/presentation/screens/notifications_screen.dart`. الحالة `BACKEND_BLOCKED`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** تفاصيل إشعار وهدفه المرتبط. الوصول: من عنصر الإشعار في S035.
- **الأفعال المهمة:** فتح الهدف ← debug: ينقل للتحقق/المقرر؛ real: غير متاح.
- **المكتمل والبيانات الفعلية:** في debug بيانات مثال؛ في `ApiRuntimeMode.real` حالة غير متاح صريحة ولا fallback تجريبي.. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** جلب التفاصيل وPATCH read وعدم فتح هدف محجوب. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET/PATCH /v1/candidate/notifications/{id}`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S035، S004، S022. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** جلب التفاصيل وPATCH read وعدم فتح هدف محجوب. **على Backend:** تنفيذ واعتماد GET/PATCH /v1/candidate/notifications/{id}؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `NotificationDetailScreen` في `lib/src/features/home/presentation/screens/notifications_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s037"></a>

### S037 · تفضيلات الإشعارات / Notification Settings

- **الوحدة/المسار/الملف:** `profile` · `/profile/notifications` · `lib/src/features/profile/presentation/screens/account_extension_screens.dart`. الحالة `PARTIAL`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** إدارة فئات الإشعارات. الوصول: من S035 أو S044.
- **الأفعال المهمة:** تبديل فئة ← debug: SharedPreferences؛ real: API بعد نجاح GET فقط مع rollback عند الفشل؛ إعادة المحاولة/الإشعارات ← إعادة GET أو فتح القائمة.
- **المكتمل والبيانات الفعلية:** debug: SharedPreferences؛ real: `NotificationPreferencesCubit` يستدعي API، والتبديل مقفل حتى نجاح GET.. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** التحقق من schema الإشعارات وتسجيل push token بموافقة. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET/PUT /v1/candidate/notification-preferences; POST /v1/candidate/push-tokens`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S035، S044. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** التحقق من schema الإشعارات وتسجيل push token بموافقة. **على Backend:** تنفيذ واعتماد GET/PUT /v1/candidate/notification-preferences; POST /v1/candidate/push-tokens؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `NotificationSettingsScreen` في `lib/src/features/profile/presentation/screens/account_extension_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

## Profile, device, support and legal

<a id="s038"></a>

### S038 · عن الأكاديمية / About Academy

- **الوحدة/المسار/الملف:** `profile` · `/about` · `lib/src/features/profile/presentation/screens/account_extension_screens.dart`. الحالة `UI_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** عرض اسم الأكاديمية ومعلومات التطبيق وروابط قانونية. الوصول: من إعدادات الحساب S044 أو الدعم S045.
- **الأفعال المهمة:** الشروط/الخصوصية/الدعم ← روابط محلية.
- **المكتمل والبيانات الفعلية:** Static AppBrand + literal version. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** قراءة الإصدار من metadata بدل الثوابت واعتماد النص. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة/التنقل:** S041، S045، S044. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** قراءة الإصدار من metadata بدل الثوابت واعتماد النص. **على Backend:** لا endpoint مطلوب لهذه الواجهة؛ ما يلزم هو قرار منتج/نص/سياسة عند ذكره. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `AboutAcademyScreen` في `lib/src/features/profile/presentation/screens/account_extension_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s039"></a>

### S039 · طلب تسجيل الدخول / Auth Required

- **الوحدة/المسار/الملف:** `profile` · `/auth-required` · `lib/src/features/profile/presentation/screens/profile_screens.dart`. الحالة `UI_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** إبلاغ مستخدم غير مسجل بضرورة الدخول. الوصول: مسار `/auth-required` مسجل ولا مدخل نشط مثبت.
- **الأفعال المهمة:** الدخول/الرجوع ← يفتح login أو يغلق التنبيه.
- **المكتمل والبيانات الفعلية:** Local route prompt. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** حسم مدخل التنبيه وفصل الرجوع عن دخول الضيف. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة/التنقل:** S007. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** حسم مدخل التنبيه وفصل الرجوع عن دخول الضيف. **على Backend:** لا endpoint مطلوب لهذه الواجهة؛ ما يلزم هو قرار منتج/نص/سياسة عند ذكره. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `AuthRequiredScreen` في `lib/src/features/profile/presentation/screens/profile_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s040"></a>

### S040 · الجهاز المسجل / Device Info

- **الوحدة/المسار/الملف:** `dental` · `/dental/device` · `lib/src/features/dental/presentation/screens/dental_account_screen.dart`. الحالة `BACKEND_BLOCKED`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** شرح حالة الجهاز المسجل وطريقة طلب إعادة الضبط. الوصول: من S018 أو S019 أو S044.
- **الأفعال المهمة:** طلب إعادة ضبط الجهاز ← يفتح ContactSupport بموضوع الجهاز؛ real لا يعرض جهازًا مفترضًا؛ حماية المحتوى ← يفتح الإشعار التوضيحي.
- **المكتمل والبيانات الفعلية:** في debug بيانات مثال؛ في `ApiRuntimeMode.real` حالة غير متاح صريحة ولا fallback تجريبي.. عرض محلي/محاكاة فقط في وضع التطوير؛ لا نجاح خادم مُثبت.
- **الناقص/العائق:** جلب الجهاز الحقيقي وطلب إعادة ضبط إداري فقط. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/candidate/device; POST /v1/candidate/device-reset-requests`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S018، S044، S046، S024. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** جلب الجهاز الحقيقي وطلب إعادة ضبط إداري فقط. **على Backend:** تنفيذ واعتماد GET /v1/candidate/device; POST /v1/candidate/device-reset-requests؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `DeviceInfoScreen` في `lib/src/features/dental/presentation/screens/dental_account_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s041"></a>

### S041 · المستند القانوني / Legal Document

- **الوحدة/المسار/الملف:** `auth` · `/legal/terms, /legal/privacy` · `lib/src/features/auth/presentation/screens/legal_document_screen.dart`. الحالة `UI_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** عرض الشروط أو الخصوصية بنفس widget حسب المسار. الوصول: من S011 أو S038 أو S044.
- **الأفعال المهمة:** العودة ← يعرض Terms أو Privacy ثابتة حسب route.
- **المكتمل والبيانات الفعلية:** Static text. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** استبدال النص القانوني المؤقت بنص معتمد/إصدار. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة/التنقل:** S011، S038، S044. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** استبدال النص القانوني المؤقت بنص معتمد/إصدار. **على Backend:** لا endpoint مطلوب لهذه الواجهة؛ ما يلزم هو قرار منتج/نص/سياسة عند ذكره. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `LegalDocumentScreen` في `lib/src/features/auth/presentation/screens/legal_document_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s042"></a>

### S042 · حذف الحساب / Account Deletion

- **الوحدة/المسار/الملف:** `profile` · `/profile/delete-account` · `lib/src/features/profile/presentation/screens/account_extension_screens.dart`. الحالة `PARTIAL`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** شرح طلب حذف الحساب دون ادعاء حذف فعلي. الوصول: من إعدادات الحساب S044.
- **الأفعال المهمة:** إقرار/تهيئة طلب ← تأكيد محلي فقط؛ لا يحذف الحساب؛ تواصل مع الدعم ← يفتح نموذج موضوع الحذف.
- **المكتمل والبيانات الفعلية:** Local request state. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** تنفيذ سياسة حذف مؤكدة، إعادة تحقق، وحالات طلب/إتمام مع الخادم. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `POST /v1/candidate/support-requests; DELETE /v1/candidate/account`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S044، S046. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** تنفيذ سياسة حذف مؤكدة، إعادة تحقق، وحالات طلب/إتمام مع الخادم. **على Backend:** تنفيذ واعتماد POST /v1/candidate/support-requests; DELETE /v1/candidate/account؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `AccountDeletionScreen` في `lib/src/features/profile/presentation/screens/account_extension_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s043"></a>

### S043 · تعديل الملف الشخصي / Edit Profile

- **الوحدة/المسار/الملف:** `profile` · `/profile/edit` · `lib/src/features/profile/presentation/screens/profile_screens.dart`. الحالة `PARTIAL`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** تعديل اسم الحساب الظاهر والملف. الوصول: من إعدادات الحساب S044؛ route محمي بـ AuthGate.
- **الأفعال المهمة:** حفظ التغييرات ← تحديث اسم Firebase الظاهر مع حالة تحميل/خطأ.
- **المكتمل والبيانات الفعلية:** Firebase Auth SDK + ProfileCubit. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** مزامنة تحديث الاسم/الملف مع مرشح backend. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `Firebase SDK + GET/PATCH /v1/candidate/profile`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S044، S002. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** مزامنة تحديث الاسم/الملف مع مرشح backend. **على Backend:** تنفيذ واعتماد Firebase SDK + GET/PATCH /v1/candidate/profile؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `EditProfileScreen` في `lib/src/features/profile/presentation/screens/profile_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s044"></a>

### S044 · إعدادات الحساب / Account Settings

- **الوحدة/المسار/الملف:** `profile` · `/profile/settings` · `lib/src/features/profile/presentation/screens/profile_screens.dart`. الحالة `PARTIAL`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** تجميع إعدادات الحساب وروابط الدعم وتأكيد الخروج. الوصول: من تبويب الملف S018؛ route محمي بـ AuthGate.
- **الأفعال المهمة:** الملف/الجهاز/الإشعارات/حول/الحذف/المرور/الدعم ← روابط للشاشات المسماة؛ تسجيل الخروج ← مربع تأكيد ثم SessionBloc/Firebase.
- **المكتمل والبيانات الفعلية:** SessionBloc + local navigation. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** ربط الإعدادات المستمرة والجهاز؛ الحفاظ على logout الحالي. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `Firebase SDK + GET/PATCH /v1/candidate/settings; GET /v1/candidate/device`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S018، S002، S037، S040، S042، S045. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** ربط الإعدادات المستمرة والجهاز؛ الحفاظ على logout الحالي. **على Backend:** تنفيذ واعتماد Firebase SDK + GET/PATCH /v1/candidate/settings; GET /v1/candidate/device؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `AccountSettingsScreen` في `lib/src/features/profile/presentation/screens/profile_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s045"></a>

### S045 · المساعدة والدعم / Help Support

- **الوحدة/المسار/الملف:** `profile` · `/support` · `lib/src/features/profile/presentation/screens/profile_screens.dart`. الحالة `UI_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** دليل روابط FAQ والتواصل وعن التطبيق. الوصول: من S018 أو S038 أو S044.
- **الأفعال المهمة:** عن الأكاديمية/FAQ/تواصل ← ينتقل لمسارات محلية.
- **المكتمل والبيانات الفعلية:** Static links. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** اعتماد قنوات الدعم والنص. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة/التنقل:** S038، S047، S046. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** اعتماد قنوات الدعم والنص. **على Backend:** لا endpoint مطلوب لهذه الواجهة؛ ما يلزم هو قرار منتج/نص/سياسة عند ذكره. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `HelpSupportScreen` في `lib/src/features/profile/presentation/screens/profile_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s046"></a>

### S046 · التواصل مع الدعم / Contact Support

- **الوحدة/المسار/الملف:** `profile` · `/support/contact` · `lib/src/features/profile/presentation/screens/profile_screens.dart`. الحالة `PARTIAL`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** إرسال تذكرة دعم أو طلب إعادة ضبط جهاز أو موضوع حذف. الوصول: من S045 أو S040 أو S042 عبر query `topic`.
- **الأفعال المهمة:** إرسال طلب ← debug: إقرار محلي؛ real: AccountRequestsCubit→CandidateApiGateway؛ طلب إعادة ضبط الجهاز ← نفس الشاشة بموضوع device-reset ولا تعيد الربط محليًا.
- **المكتمل والبيانات الفعلية:** في debug `DemoAccountRequestsRepository`؛ في real `ApiAccountRequestsRepository` عبر `CandidateApiGateway`، والـendpoint غير مُتحقَّق.. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** مطابقة استجابة تذكرة الدعم/الطلب وإظهار رقمها إن توفر. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول نعم؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `POST /v1/candidate/support-requests; POST /v1/candidate/device-reset-requests`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S045، S040، S042. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** مطابقة استجابة تذكرة الدعم/الطلب وإظهار رقمها إن توفر. **على Backend:** تنفيذ واعتماد POST /v1/candidate/support-requests; POST /v1/candidate/device-reset-requests؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `ContactSupportScreen` في `lib/src/features/profile/presentation/screens/profile_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s047"></a>

### S047 · الأسئلة الشائعة / Faq

- **الوحدة/المسار/الملف:** `profile` · `/support/faq` · `lib/src/features/profile/presentation/screens/profile_screens.dart`. الحالة `UI_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** أجوبة دعم ثابتة قابلة للتوسيع. الوصول: من S045.
- **الأفعال المهمة:** فتح سؤال ← ExpansionTile يعرض جوابًا ثابتًا.
- **المكتمل والبيانات الفعلية:** Static text. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** اعتماد إجابات FAQ قبل الإصدار. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة/التنقل:** S045. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** اعتماد إجابات FAQ قبل الإصدار. **على Backend:** لا endpoint مطلوب لهذه الواجهة؛ ما يلزم هو قرار منتج/نص/سياسة عند ذكره. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `FaqScreen` في `lib/src/features/profile/presentation/screens/profile_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

## App status and recovery

<a id="s048"></a>

### S048 · حالة التطبيق / Application Status

- **الوحدة/المسار/الملف:** `app_status` · `/status/:issue` · `lib/src/features/app_status/presentation/screens/app_status_screens.dart`. الحالة `PARTIAL`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** عرض حالة خطأ/صيانة/جلسة مع مسار تعافٍ. الوصول: من `/status/:issue` أو release redirect للـlegacy.
- **الأفعال المهمة:** إعادة المحاولة/الرجوع ← انتقال إلى الصفحة السابقة أو الرئيسية؛ لا يعيد HTTP request.
- **المكتمل والبيانات الفعلية:** Local route issue enum. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** ربط زر retry بالعملية الفاشلة إن تقرر؛ الآن تنقل فقط. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة/التنقل:** مسار الخطأ الأصلي؛ S014 عند العودة. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** ربط زر retry بالعملية الفاشلة إن تقرر؛ الآن تنقل فقط. **على Backend:** لا endpoint مطلوب لهذه الواجهة؛ ما يلزم هو قرار منتج/نص/سياسة عند ذكره. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `ApplicationStatusScreen` في `lib/src/features/app_status/presentation/screens/app_status_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s049"></a>

### S049 · تحديث مطلوب / Update Required

- **الوحدة/المسار/الملف:** `app_status` · `/update-required` · `lib/src/features/app_status/presentation/screens/app_status_screens.dart`. الحالة `UI_ONLY`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** إظهار تحديث إجباري أو اختياري حسب query. الوصول: مسار `/update-required` مسجل؛ لا فحص startup موصول.
- **الأفعال المهمة:** تحديث/عودة ← واجهة محلية من query mandatory؛ لا سياسة startup مثبتة.
- **المكتمل والبيانات الفعلية:** Local query flag. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** فحص نسخة startup وفتح رابط متجر موثوق بعد عقد الخادم. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `GET /v1/app/version`؛ حالة العقد PROPOSED_REQUIRED / BACKEND_BLOCKED.
- **الشاشات المرتبطة/التنقل:** S012؛ رابط المتجر بعد اعتماد السياسة. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** فحص نسخة startup وفتح رابط متجر موثوق بعد عقد الخادم. **على Backend:** تنفيذ واعتماد GET /v1/app/version؛ تحقق Firebase ID token، سياسة الصلاحية، أخطاء موحدة واختبارات عقد. **الجاهزية:** ليست جاهزة كميزة إنتاج كاملة؛ API/سياسة أو محتوى معتمد مفقود.
- **الدليل:** `UpdateRequiredScreen` في `lib/src/features/app_status/presentation/screens/app_status_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/services/api/candidate_api_gateway.dart` و`lib/src/services/api/api_contract.dart`.

<a id="s050"></a>

### S050 · صفحة غير معروفة / Unknown Route

- **الوحدة/المسار/الملف:** `app_status` · `unmatched URL (errorBuilder)` · `lib/src/features/app_status/presentation/screens/app_status_screens.dart`. الحالة `COMPLETE`؛ الوصول للإنتاج: نعم، مع بوابات/حالات.
- **الغرض والدخول:** معالجة أي مسار غير معروف. الوصول: GoRouter `errorBuilder` لأي URL بلا route.
- **الأفعال المهمة:** العودة للرئيسية ← GoRouter errorBuilder ومسار تعافٍ.
- **المكتمل والبيانات الفعلية:** Local GoRouter error state. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** لا عمل وظيفي مؤكد لهذه الشاشة بذاتها. العقد أو سياسة الخادم غير مُتحقَّقين حيث تنطبق.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول لا؛ موافقة مرشح لا؛ استحقاق مقرر فردي لا. المصدر الخارجي/العقد: `NOT_REQUIRED`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة/التنقل:** S014. [تفصيل الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** لا عمل وظيفي مؤكد لهذه الشاشة بذاتها. **على Backend:** لا endpoint مطلوب لهذه الواجهة؛ ما يلزم هو قرار منتج/نص/سياسة عند ذكره. **الجاهزية:** جاهزة وظيفيًا في نطاقها المحلي؛ لا تعني جاهزية رحلة المنتج.
- **الدليل:** `UnknownRouteScreen` في `lib/src/features/app_status/presentation/screens/app_status_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

## Legacy marketplace and optional study

<a id="s051"></a>

### S051 · شهاداتي القديمة / My Certificates

- **الوحدة/المسار/الملف:** `learning` · `/certificates` · `lib/src/features/learning/presentation/screens/certificate_screens.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** شهاداتي القديمة ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** فتح شهادة تجريبية من قائمة الشهادات؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockLearningRepository + LearningBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة شهاداتي القديمة محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `MyCertificatesScreen` في `lib/src/features/learning/presentation/screens/certificate_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s052"></a>

### S052 · تفاصيل مقرر قديم / Course Detail

- **الوحدة/المسار/الملف:** `courses` · `/course/:id` · `lib/src/features/courses/presentation/screens/course_detail_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** تفاصيل مقرر قديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** فتح منهج أو تسجيل تجريبي لمقرر قديم؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockCourseRepository + CourseBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة تفاصيل مقرر قديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار/عرض. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `CourseDetailScreen` في `lib/src/features/courses/presentation/screens/course_detail_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s053"></a>

### S053 · إعلانات مقرر قديم / Course Announcements

- **الوحدة/المسار/الملف:** `study` · `/course/:id/announcements` · `lib/src/features/study/presentation/screens/community_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** إعلانات مقرر قديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** قراءة إعلان المقرر القديم؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockCourseRepository + CourseBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة إعلانات مقرر قديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار/عرض. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `CourseAnnouncementsScreen` في `lib/src/features/study/presentation/screens/community_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s054"></a>

### S054 · اسأل المدرب القديم / Ask Instructor

- **الوحدة/المسار/الملف:** `study` · `/course/:id/ask` · `lib/src/features/study/presentation/screens/community_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** اسأل المدرب القديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** كتابة سؤال تجريبي للمدرب؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit + static mock data. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة اسأل المدرب القديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `AskInstructorScreen` في `lib/src/features/study/presentation/screens/community_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s055"></a>

### S055 · شهادة تجريبية / Certificate

- **الوحدة/المسار/الملف:** `learning` · `/course/:id/certificate` · `lib/src/features/learning/presentation/screens/certificate_screens.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** شهادة تجريبية ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** عرض شهادة DEMO وواجهات المشاركة؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockLearningRepository + LearningBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة شهادة تجريبية محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `CertificateScreen` في `lib/src/features/learning/presentation/screens/certificate_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s056"></a>

### S056 · الدفع التجريبي / Checkout

- **الوحدة/المسار/الملف:** `learning` · `/course/:id/checkout` · `lib/src/features/learning/presentation/screens/checkout_screens.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** الدفع التجريبي ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** مراجعة ملخص طلب تجريبي؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockLearningRepository + LearningBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة الدفع التجريبي محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `CheckoutScreen` في `lib/src/features/learning/presentation/screens/checkout_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s057"></a>

### S057 · منهج مقرر قديم / Curriculum

- **الوحدة/المسار/الملف:** `learning` · `/course/:id/curriculum` · `lib/src/features/learning/presentation/screens/learning_screens.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** منهج مقرر قديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** فتح درس من المنهج القديم؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockLearningRepository + LearningBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة منهج مقرر قديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `CurriculumScreen` في `lib/src/features/learning/presentation/screens/learning_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s058"></a>

### S058 · نقاش مقرر قديم / Course Discussion

- **الوحدة/المسار/الملف:** `study` · `/course/:id/discussion` · `lib/src/features/study/presentation/screens/community_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** نقاش مقرر قديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** قراءة أو كتابة مشاركة نقاش قديم؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit + static mock data. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة نقاش مقرر قديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار/عرض. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `CourseDiscussionScreen` في `lib/src/features/study/presentation/screens/community_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s059"></a>

### S059 · ملف المدرب القديم / Instructor Profile

- **الوحدة/المسار/الملف:** `study` · `/course/:id/instructor` · `lib/src/features/study/presentation/screens/course_extensions_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** ملف المدرب القديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** عرض بيانات المدرب ومقرراته القديمة؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockCourseRepository + CourseBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة ملف المدرب القديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `InstructorProfileScreen` في `lib/src/features/study/presentation/screens/course_extensions_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s060"></a>

### S060 · درس قديم / Learning Lesson

- **الوحدة/المسار/الملف:** `learning` · `/course/:id/lesson/:lesson` · `lib/src/features/learning/presentation/screens/learning_screens.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** درس قديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** التنقل بين محتوى الدرس القديم؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockLearningRepository + LearningBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة درس قديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار/عرض. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `LearningLessonScreen` في `lib/src/features/learning/presentation/screens/learning_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s061"></a>

### S061 · ملاحظات درس قديم / Lesson Notes

- **الوحدة/المسار/الملف:** `study` · `/course/:id/lesson/:lesson/notes` · `lib/src/features/study/presentation/screens/course_extensions_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** ملاحظات درس قديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** حفظ ملاحظة درس محلية؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit local state. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة ملاحظات درس قديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار/عرض. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `LessonNotesScreen` في `lib/src/features/study/presentation/screens/course_extensions_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s062"></a>

### S062 · طريقة دفع تجريبية / Payment Method

- **الوحدة/المسار/الملف:** `learning` · `/course/:id/payment/method` · `lib/src/features/learning/presentation/screens/checkout_screens.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** طريقة دفع تجريبية ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** اختيار طريقة دفع محاكية؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockLearningRepository + LearningBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة طريقة دفع تجريبية محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `PaymentMethodScreen` في `lib/src/features/learning/presentation/screens/checkout_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s063"></a>

### S063 · معالجة دفع تجريبية / Payment Processing

- **الوحدة/المسار/الملف:** `learning` · `/course/:id/payment/processing/:outcome` · `lib/src/features/learning/presentation/screens/checkout_screens.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** معالجة دفع تجريبية ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** عرض تقدم معالجة دفع محاكى؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockLearningRepository + LearningBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة معالجة دفع تجريبية محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `PaymentProcessingScreen` في `lib/src/features/learning/presentation/screens/checkout_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s064"></a>

### S064 · نتيجة دفع تجريبية / Payment Result

- **الوحدة/المسار/الملف:** `learning` · `/course/:id/payment/result` · `lib/src/features/learning/presentation/screens/checkout_screens.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** نتيجة دفع تجريبية ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** إعادة محاولة أو العودة بعد نتيجة دفع محاكاة؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockLearningRepository + LearningBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة نتيجة دفع تجريبية محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `PaymentResultScreen` في `lib/src/features/learning/presentation/screens/checkout_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s065"></a>

### S065 · تعليمات اختبار قديم / Quiz Instructions

- **الوحدة/المسار/الملف:** `learning` · `/course/:id/quiz/instructions` · `lib/src/features/learning/presentation/screens/quiz_screens.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** تعليمات اختبار قديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** بدء اختبار مقرر قديم؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockLearningRepository + LearningBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة تعليمات اختبار قديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار/عرض. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `QuizInstructionsScreen` في `lib/src/features/learning/presentation/screens/quiz_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s066"></a>

### S066 · اختبار قديم / Quiz

- **الوحدة/المسار/الملف:** `learning` · `/course/:id/quiz/questions` · `lib/src/features/learning/presentation/screens/quiz_screens.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** اختبار قديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** اختيار إجابة والتنقل بين الأسئلة القديمة؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockLearningRepository + LearningBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة اختبار قديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار/عرض. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `QuizScreen` في `lib/src/features/learning/presentation/screens/quiz_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s067"></a>

### S067 · نتيجة اختبار قديم / Quiz Result

- **الوحدة/المسار/الملف:** `learning` · `/course/:id/quiz/result` · `lib/src/features/learning/presentation/screens/quiz_screens.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** نتيجة اختبار قديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** عرض درجة اختبار تجريبي؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockLearningRepository + LearningBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة نتيجة اختبار قديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار/عرض. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `QuizResultScreen` في `lib/src/features/learning/presentation/screens/quiz_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s068"></a>

### S068 · مراجعة اختبار قديم / Quiz Review

- **الوحدة/المسار/الملف:** `learning` · `/course/:id/quiz/review` · `lib/src/features/learning/presentation/screens/quiz_screens.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** مراجعة اختبار قديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** مراجعة إجابات اختبار قديم؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockLearningRepository + LearningBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة مراجعة اختبار قديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار/عرض. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `QuizReviewScreen` في `lib/src/features/learning/presentation/screens/quiz_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s069"></a>

### S069 · موارد مقرر قديم / Course Resources

- **الوحدة/المسار/الملف:** `study` · `/course/:id/resources` · `lib/src/features/study/presentation/screens/course_extensions_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** موارد مقرر قديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** فتح موارد مقرر قديم؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockCourseRepository + CourseBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة موارد مقرر قديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار/عرض. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `CourseResourcesScreen` في `lib/src/features/study/presentation/screens/course_extensions_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s070"></a>

### S070 · المنهج التفصيلي القديم / Detailed Syllabus

- **الوحدة/المسار/الملف:** `study` · `/course/:id/syllabus` · `lib/src/features/study/presentation/screens/course_extensions_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** المنهج التفصيلي القديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** عرض وحدات منهج قديم؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockCourseRepository + CourseBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة المنهج التفصيلي القديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `DetailedSyllabusScreen` في `lib/src/features/study/presentation/screens/course_extensions_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s071"></a>

### S071 · مرشحات متقدمة قديمة / Advanced Filters

- **الوحدة/المسار/الملف:** `courses` · `/courses/filters` · `lib/src/features/courses/presentation/screens/advanced_filters_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** مرشحات متقدمة قديمة ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** تغيير مرشحات بحث قديمة؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockCourseRepository + CourseBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة مرشحات متقدمة قديمة محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** فتح/تصفية. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `AdvancedFiltersScreen` في `lib/src/features/courses/presentation/screens/advanced_filters_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s072"></a>

### S072 · تعلمي القديم / My Learning

- **الوحدة/المسار/الملف:** `learning` · `/my-learning` · `lib/src/features/learning/presentation/screens/learning_screens.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** تعلمي القديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** فتح مقرر تعلّم قديم؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockLearningRepository + LearningBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة تعلمي القديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `MyLearningScreen` في `lib/src/features/learning/presentation/screens/learning_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s073"></a>

### S073 · سجل مشتريات تجريبي / Purchase History

- **الوحدة/المسار/الملف:** `profile` · `/profile/purchases` · `lib/src/features/profile/presentation/screens/profile_screens.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** سجل مشتريات تجريبي ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** عرض سجل شراء محاكى؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockLearningRepository + LearningBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة سجل مشتريات تجريبي محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `PurchaseHistoryScreen` في `lib/src/features/profile/presentation/screens/profile_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s074"></a>

### S074 · إحصاءات تعلم قديمة / Learning Stats

- **الوحدة/المسار/الملف:** `profile` · `/profile/statistics` · `lib/src/features/profile/presentation/screens/profile_screens.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** إحصاءات تعلم قديمة ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** عرض إحصاءات تعلم محلية قديمة؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockLearningRepository + LearningBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة إحصاءات تعلم قديمة محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `LearningStatsScreen` في `lib/src/features/profile/presentation/screens/profile_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s075"></a>

### S075 · استكشاف تخصصات قديم / Specialty Explore

- **الوحدة/المسار/الملف:** `study` · `/specialties` · `lib/src/features/study/presentation/screens/course_extensions_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** استكشاف تخصصات قديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** اختيار تخصص قديم؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockCourseRepository + CourseBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة استكشاف تخصصات قديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** فتح/تصفية. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `SpecialtyExploreScreen` في `lib/src/features/study/presentation/screens/course_extensions_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s076"></a>

### S076 · ملخص تخصص قديم / Specialty Overview

- **الوحدة/المسار/الملف:** `study` · `/specialties/:category` · `lib/src/features/study/presentation/screens/course_extensions_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** ملخص تخصص قديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** فتح مقررات تخصص قديم؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** MockCourseRepository + CourseBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة ملخص تخصص قديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `SpecialtyOverviewScreen` في `lib/src/features/study/presentation/screens/course_extensions_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s077"></a>

### S077 · إنجازات قديمة / Achievements

- **الوحدة/المسار/الملف:** `study` · `/student/achievements` · `lib/src/features/study/presentation/screens/student_hub_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** إنجازات قديمة ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** استعراض إنجازات قديمة؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit + static mock data. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة إنجازات قديمة محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `AchievementsScreen` في `lib/src/features/study/presentation/screens/student_hub_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s078"></a>

### S078 · لوحة طالب قديمة / Student Dashboard

- **الوحدة/المسار/الملف:** `study` · `/student/dashboard` · `lib/src/features/study/presentation/screens/student_hub_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** لوحة طالب قديمة ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** فتح أدوات ولوحة طالب قديمة؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit + static mock data. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة لوحة طالب قديمة محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `StudentDashboardScreen` في `lib/src/features/study/presentation/screens/student_hub_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s079"></a>

### S079 · مركز اختبارات قديم / Exam Center

- **الوحدة/المسار/الملف:** `study` · `/student/exams` · `lib/src/features/study/presentation/screens/student_hub_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** مركز اختبارات قديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** اختيار اختبار من مركز قديم؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit + static mock data. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة مركز اختبارات قديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار/عرض. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `ExamCenterScreen` في `lib/src/features/study/presentation/screens/student_hub_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s080"></a>

### S080 · أداء اختبار قديم / Exam Performance

- **الوحدة/المسار/الملف:** `study` · `/student/exams/:id/performance` · `lib/src/features/study/presentation/screens/student_hub_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** أداء اختبار قديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** استعراض أداء اختبار قديم؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit + static mock data. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة أداء اختبار قديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار/عرض. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `ExamPerformanceScreen` في `lib/src/features/study/presentation/screens/student_hub_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s081"></a>

### S081 · أهداف تعلم قديمة / Learning Goals

- **الوحدة/المسار/الملف:** `study` · `/student/goals` · `lib/src/features/study/presentation/screens/student_hub_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** أهداف تعلم قديمة ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** تحديد هدف تعلم محلي؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit local state. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة أهداف تعلم قديمة محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `LearningGoalsScreen` في `lib/src/features/study/presentation/screens/student_hub_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s082"></a>

### S082 · الأداء العام القديم / Overall Performance

- **الوحدة/المسار/الملف:** `study` · `/student/performance` · `lib/src/features/study/presentation/screens/student_hub_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** الأداء العام القديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** عرض نقاط القوة/الضعف القديمة؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit + static mock data. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة الأداء العام القديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `OverallPerformanceScreen` في `lib/src/features/study/presentation/screens/student_hub_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s083"></a>

### S083 · مقررات حديثة قديمة / Recent Courses

- **الوحدة/المسار/الملف:** `study` · `/student/recent` · `lib/src/features/study/presentation/screens/student_hub_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** مقررات حديثة قديمة ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** فتح مقرر شوهد حديثًا في demo؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit + static mock data. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة مقررات حديثة قديمة محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار/عرض. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `RecentCoursesScreen` في `lib/src/features/study/presentation/screens/student_hub_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s084"></a>

### S084 · تفضيلات التذكير القديمة / Reminder Preferences

- **الوحدة/المسار/الملف:** `study` · `/student/reminders` · `lib/src/features/study/presentation/screens/community_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** تفضيلات التذكير القديمة ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** تغيير تذكيرات محلية قديمة؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit local state. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة تفضيلات التذكير القديمة محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `ReminderPreferencesScreen` في `lib/src/features/study/presentation/screens/community_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s085"></a>

### S085 · جدول الدراسة القديم / Study Schedule

- **الوحدة/المسار/الملف:** `study` · `/student/schedule` · `lib/src/features/study/presentation/screens/student_hub_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** جدول الدراسة القديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** تصفح جدول دراسة محلي؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit local state. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة جدول الدراسة القديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `StudyScheduleScreen` في `lib/src/features/study/presentation/screens/student_hub_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s086"></a>

### S086 · دروس محفوظة قديمة / Bookmarked Lessons

- **الوحدة/المسار/الملف:** `study` · `/study/bookmarked-lessons` · `lib/src/features/study/presentation/screens/course_extensions_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** دروس محفوظة قديمة ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** فتح درس محفوظ قديم؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit local state. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة دروس محفوظة قديمة محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار/عرض. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `BookmarkedLessonsScreen` في `lib/src/features/study/presentation/screens/course_extensions_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s087"></a>

### S087 · بطاقات مراجعة قديمة / Flashcard Decks

- **الوحدة/المسار/الملف:** `study` · `/study/flashcards` · `lib/src/features/study/presentation/screens/study_tools_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** بطاقات مراجعة قديمة ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** اختيار مجموعة بطاقات قديمة؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit + static mock data. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة بطاقات مراجعة قديمة محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار/عرض. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `FlashcardDecksScreen` في `lib/src/features/study/presentation/screens/study_tools_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s088"></a>

### S088 · دراسة البطاقات القديمة / Flashcard Study

- **الوحدة/المسار/الملف:** `study` · `/study/flashcards/:id` · `lib/src/features/study/presentation/screens/study_tools_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** دراسة البطاقات القديمة ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** قلب بطاقة ومتابعة دراسة تجريبية؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit + static mock data. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة دراسة البطاقات القديمة محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار/عرض. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `FlashcardStudyScreen` في `lib/src/features/study/presentation/screens/study_tools_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s089"></a>

### S089 · نتيجة البطاقات القديمة / Flashcard Result

- **الوحدة/المسار/الملف:** `study` · `/study/flashcards/:id/result` · `lib/src/features/study/presentation/screens/study_tools_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** نتيجة البطاقات القديمة ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** عرض نتيجة مراجعة بطاقات؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit + static mock data. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة نتيجة البطاقات القديمة محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار/عرض. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `FlashcardResultScreen` في `lib/src/features/study/presentation/screens/study_tools_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s090"></a>

### S090 · تدريب أسئلة قديم / Practice

- **الوحدة/المسار/الملف:** `study` · `/study/practice/:id` · `lib/src/features/study/presentation/screens/study_tools_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** تدريب أسئلة قديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** الإجابة على سؤال تدريب قديم؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit + static mock data. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة تدريب أسئلة قديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `PracticeScreen` في `lib/src/features/study/presentation/screens/study_tools_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s091"></a>

### S091 · نتيجة تدريب قديم / Practice Result

- **الوحدة/المسار/الملف:** `study` · `/study/practice/:id/result` · `lib/src/features/study/presentation/screens/study_tools_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** نتيجة تدريب قديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** عرض نتيجة تدريب قديم؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit + static mock data. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة نتيجة تدريب قديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `PracticeResultScreen` في `lib/src/features/study/presentation/screens/study_tools_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s092"></a>

### S092 · بنك أسئلة قديم / Question Bank

- **الوحدة/المسار/الملف:** `study` · `/study/questions` · `lib/src/features/study/presentation/screens/study_tools_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** بنك أسئلة قديم ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** تصفية بنك أسئلة قديم؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit + static mock data. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة بنك أسئلة قديم محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** فتح/تصفية. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `QuestionBankScreen` في `lib/src/features/study/presentation/screens/study_tools_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s093"></a>

### S093 · أسئلة محفوظة أو خاطئة قديمة / Question List

- **الوحدة/المسار/الملف:** `study` · `/study/saved-questions, /study/wrong-answers` · `lib/src/features/study/presentation/screens/study_tools_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** أسئلة محفوظة أو خاطئة قديمة ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** عرض الأسئلة المحفوظة أو الخاطئة؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit + static mock data. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة أسئلة محفوظة أو خاطئة قديمة محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `QuestionListScreen` في `lib/src/features/study/presentation/screens/study_tools_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s094"></a>

### S094 · أدوات دراسة قديمة / Study Tools

- **الوحدة/المسار/الملف:** `study` · `/study/tools` · `lib/src/features/study/presentation/screens/study_tools_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** أدوات دراسة قديمة ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** فتح أداة دراسة قديمة؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit + static mock data. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة أدوات دراسة قديمة محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `StudyToolsScreen` في `lib/src/features/study/presentation/screens/study_tools_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s095"></a>

### S095 · ملاحظات دعم قديمة / Feedback

- **الوحدة/المسار/الملف:** `study` · `/support/feedback` · `lib/src/features/study/presentation/screens/community_screen.dart`. الحالة `LEGACY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** ملاحظات دعم قديمة ضمن تجربة marketplace/study القديمة. المسار ما زال معرّفًا، لكن release يوجهه إلى maintenance وفق `releaseLegacyRouteRedirect` حيث ينطبق؛ لا مدخل Dental رئيسي.
- **الأفعال المهمة:** إرسال ملاحظات محلية تجريبية؛ السلوك داخل النسخة القديمة فقط.
- **المكتمل والبيانات الفعلية:** StudyCubit + static mock data. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** بيانات وتجربة ملاحظات دعم قديمة محلية أو تجريبية ولا توجد متطلبات Dental أو API معتمد لها؛ لا تُعامل كميزة إنتاج.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** تنقل/تفاعل. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** خارج نطاق رحلة المرشح المعتمدة؛ لا توسعة قبل قرار منتج. **على Backend:** لا API معتمد لهذا المسار؛ لا تنفذه دون قرار منتج. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `FeedbackScreen` في `lib/src/features/study/presentation/screens/community_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

## Debug

<a id="s096"></a>

### S096 · سيناريوهات المرشح للتطوير / Dental Scenario

- **الوحدة/المسار/الملف:** `dental` · `/debug/dental-scenarios` · `lib/src/features/dental/presentation/screens/candidate_screens.dart`. الحالة `DEBUG_ONLY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** تبديل حالات المرشح/الوثيقة/الاستحقاق يدويًا لاختبار التطوير. الدخول عبر مسار debug فقط، ولا يظهر في release.
- **الأفعال المهمة:** تبديل حالات المرشح/الوثيقة/الاستحقاق يدويًا لاختبار التطوير؛ نتيجة محلية غير إنتاجية.
- **المكتمل والبيانات الفعلية:** CandidateCubit debug setters. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** لا عمل إنتاجي؛ الشاشة مخصصة للتطوير فقط.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار سيناريو/تبويب أو عرض مكونات. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** لا عمل إنتاجي؛ إبقاؤها debug فقط. **على Backend:** لا API مطلوب. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `DentalScenarioScreen` في `lib/src/features/dental/presentation/screens/candidate_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s097"></a>

### S097 · رئيسية الفهرس القديم للتطوير / Legacy Home

- **الوحدة/المسار/الملف:** `home` · `/debug/legacy-catalog` (tab 1) · `lib/src/features/home/presentation/screens/home_page.dart`. الحالة `DEBUG_ONLY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** عرض الرئيسية العامة القديمة. الدخول عبر مسار debug فقط، ولا يظهر في release.
- **الأفعال المهمة:** عرض الرئيسية العامة القديمة؛ نتيجة محلية غير إنتاجية.
- **المكتمل والبيانات الفعلية:** MockCourseRepository + CourseBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** لا عمل إنتاجي؛ الشاشة مخصصة للتطوير فقط.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار سيناريو/تبويب أو عرض مكونات. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** لا عمل إنتاجي؛ إبقاؤها debug فقط. **على Backend:** لا API مطلوب. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `LegacyHomeTab` في `lib/src/features/home/presentation/screens/home_page.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s098"></a>

### S098 · مقررات الفهرس القديم للتطوير / Legacy Courses

- **الوحدة/المسار/الملف:** `home` · `/debug/legacy-catalog` (tab 2) · `lib/src/features/home/presentation/screens/home_page.dart`. الحالة `DEBUG_ONLY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** عرض قائمة المقررات القديمة. الدخول عبر مسار debug فقط، ولا يظهر في release.
- **الأفعال المهمة:** عرض قائمة المقررات القديمة؛ نتيجة محلية غير إنتاجية.
- **المكتمل والبيانات الفعلية:** MockCourseRepository + CourseBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** لا عمل إنتاجي؛ الشاشة مخصصة للتطوير فقط.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار سيناريو/تبويب أو عرض مكونات. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** لا عمل إنتاجي؛ إبقاؤها debug فقط. **على Backend:** لا API مطلوب. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `LegacyCoursesTab` في `lib/src/features/home/presentation/screens/home_page.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s099"></a>

### S099 · بحث الفهرس القديم للتطوير / Legacy Search

- **الوحدة/المسار/الملف:** `home` · `/debug/legacy-catalog` (tab 3) · `lib/src/features/home/presentation/screens/home_page.dart`. الحالة `DEBUG_ONLY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** تجربة بحث المقررات القديمة. الدخول عبر مسار debug فقط، ولا يظهر في release.
- **الأفعال المهمة:** تجربة بحث المقررات القديمة؛ نتيجة محلية غير إنتاجية.
- **المكتمل والبيانات الفعلية:** MockCourseRepository + CourseBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** لا عمل إنتاجي؛ الشاشة مخصصة للتطوير فقط.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار سيناريو/تبويب أو عرض مكونات. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** لا عمل إنتاجي؛ إبقاؤها debug فقط. **على Backend:** لا API مطلوب. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `LegacySearchTab` في `lib/src/features/home/presentation/screens/home_page.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s100"></a>

### S100 · المحفوظات القديمة للتطوير / Legacy Saved

- **الوحدة/المسار/الملف:** `home` · `/debug/legacy-catalog` (tab 4) · `lib/src/features/home/presentation/screens/home_page.dart`. الحالة `DEBUG_ONLY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** عرض المحفوظات القديمة. الدخول عبر مسار debug فقط، ولا يظهر في release.
- **الأفعال المهمة:** عرض المحفوظات القديمة؛ نتيجة محلية غير إنتاجية.
- **المكتمل والبيانات الفعلية:** MockCourseRepository + CourseBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** لا عمل إنتاجي؛ الشاشة مخصصة للتطوير فقط.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار سيناريو/تبويب أو عرض مكونات. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** لا عمل إنتاجي؛ إبقاؤها debug فقط. **على Backend:** لا API مطلوب. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `LegacySavedTab` في `lib/src/features/home/presentation/screens/home_page.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s101"></a>

### S101 · حساب الفهرس القديم للتطوير / Legacy Account

- **الوحدة/المسار/الملف:** `home` · `/debug/legacy-catalog` (tab 5) · `lib/src/features/home/presentation/screens/home_page.dart`. الحالة `DEBUG_ONLY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** عرض حساب marketplace القديم. الدخول عبر مسار debug فقط، ولا يظهر في release.
- **الأفعال المهمة:** عرض حساب marketplace القديم؛ نتيجة محلية غير إنتاجية.
- **المكتمل والبيانات الفعلية:** MockCourseRepository + CourseBloc. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** لا عمل إنتاجي؛ الشاشة مخصصة للتطوير فقط.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار سيناريو/تبويب أو عرض مكونات. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** لا عمل إنتاجي؛ إبقاؤها debug فقط. **على Backend:** لا API مطلوب. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `LegacyAccountTab` في `lib/src/features/home/presentation/screens/home_page.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s102"></a>

### S102 · معرض الواجهات للتطوير / Ui Showcase

- **الوحدة/المسار/الملف:** `shared` · `/debug/ui-showcase` · `lib/src/shared/widgets/ui/ui_showcase_screen.dart`. الحالة `DEBUG_ONLY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** فحص عناصر UI المشتركة. الدخول عبر مسار debug فقط، ولا يظهر في release.
- **الأفعال المهمة:** فحص عناصر UI المشتركة؛ نتيجة محلية غير إنتاجية.
- **المكتمل والبيانات الفعلية:** Static widget gallery. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** لا عمل إنتاجي؛ الشاشة مخصصة للتطوير فقط.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار سيناريو/تبويب أو عرض مكونات. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** لا عمل إنتاجي؛ إبقاؤها debug فقط. **على Backend:** لا API مطلوب. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `UiShowcaseScreen` في `lib/src/shared/widgets/ui/ui_showcase_screen.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

<a id="s103"></a>

### S103 · رمز تحقق تجريبي للتطوير / Candidate Code

- **الوحدة/المسار/الملف:** `dental` · `/dental/code-demo` · `lib/src/features/dental/presentation/screens/candidate_screens.dart`. الحالة `DEBUG_ONLY`؛ الوصول للإنتاج: لا.
- **الغرض والدخول:** إدخال رمز OTP ثابت محليًا لأغراض العرض. الدخول عبر مسار debug فقط، ولا يظهر في release.
- **الأفعال المهمة:** إدخال رمز OTP ثابت محليًا لأغراض العرض؛ نتيجة محلية غير إنتاجية.
- **المكتمل والبيانات الفعلية:** Local hardcoded OTP. التنقل/المنطق المذكور موجود في المصدر؛ نجاح البيئة الحية غير مُثبت.
- **الناقص/العائق:** لا عمل إنتاجي؛ الشاشة مخصصة للتطوير فقط.
- **الاعتماد المطلوب للبيانات:** تسجيل دخول حسب تجربة debug القديمة؛ لا اعتماد إنتاجي؛ موافقة مرشح لا يوجد تفويض Dental معتمد؛ استحقاق مقرر فردي لا يوجد استحقاق Dental معتمد. المصدر الخارجي/العقد: `NO_APPROVED_API`؛ حالة العقد NOT_REQUIRED.
- **الشاشات المرتبطة:** اختيار سيناريو/تبويب أو عرض مكونات. تفاصيل الانتقال في [جرد الأفعال](SCREEN_ACTIONS_AND_GAPS.md).
- **المتبقي على Flutter:** لا عمل إنتاجي؛ إبقاؤها debug فقط. **على Backend:** لا API مطلوب. **الجاهزية:** غير متاحة في إنتاج المرشح؛ legacy redirect أو debug فقط.
- **الدليل:** `CandidateCodeScreen` في `lib/src/features/dental/presentation/screens/candidate_screens.dart`؛ `lib/src/routing/app_router.dart`؛ `lib/src/shared/wrappers/state_wrapper.dart` أو المصدر المحلي عند الحاجة.

