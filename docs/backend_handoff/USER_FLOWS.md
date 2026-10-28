# رحلة المرشح — Master Key Academy

هذه خريطة **للشاشات الحالية والعقود المقترحة**. صور المعرض مأخوذة من Flutter على المحاكي بهوية وبيانات fixture محلية؛ لا تثبت وجود Laravel API حي. المصادقة الحالية Firebase Auth، ولا يجوز استبدالها ضمن تكامل الخادم.

## 1. التسجيل والتحقق

`S012 Splash → S008 Onboarding → S005 Candidate Welcome → S011 Signup أو S007 Login → S013 Verify Email → S002 Candidate Profile → S003 Profile Review → S001 Document Verification → S004 Verification Status`.

- Flutter: شاشات الدخول عبر Firebase؛ الحقول ومراجعة الملف والاختيار/الرفع التجريبي للمستند موجودة. رابط الاستعادة S006/S010 وتغيير المرور S009 من Firebase.
- Backend: `GET/PATCH /v1/candidate/profile` و`GET /v1/candidate/verification` و`POST/PUT /v1/candidate/verification/document`. يتحقق من Firebase ID token ويربط `uid` بمرشح واحد. يتحقق من نوع/حجم ومحتوى الملف ويخزنه خاصًا.
- النجاح: رد `pending` بعد الرفع، **وليس** `approved`. الفشل: 401 جلسة، 413 حجم، 415 نوع، 422 حقول، 5xx/اتصال؛ يظل الملف محليًا أو يُعاد طلب الحالة. لا يُستنتج نجاح الخادم من تقدم الرفع فقط.

## 2. موافقة الإدارة وتعيين المستوى

`S004 Verification Status → S014 Dashboard / S023 My Level` بعد قرار إداري خارجي. عند الرفض تعود S004 إلى S001 لإعادة تقديم الوثيقة؛ الحظر يظهر S048 أو حالة الوصول داخل شاشة Dental.

- **نقطة تسليم إدارية خارج Flutter:** المراجع يوافق/يرفض ويوضح السبب ويعين Level 1 أو 2. لا زر مرشح يوافق نفسه.
- Backend: يعيد `status`, `assigned_level`, `rejection_reason`, `reviewed_at` في `GET /v1/candidate/verification`. يفصل الهوية عن الموافقة؛ لا منح مقرر لمجرد تعيين مستوى.
- الفشل/الانتظار: pending أو rejected أو unassigned تمنع المحتوى المحمي، مع إرشاد للمرشح. لا تختبر fixture approved سياسة الإدارة الحقيقية.

## 3. التفعيل الفردي للمقررات والتصفح

`S014/S015/S023 → S021 Level Library → S022 Course Details → S025 Lecture Details`.

- المسؤول يفعّل **مقررًا محددًا لكل مرشح**؛ يمكن أن يكون للمرشح عدة مقررات نشطة في مستوى واحد. المستوى تصنيف، **ليس** entitlement. حالات الاستحقاق `active`, `expired`, `revoked`, `suspended` لا تتحول محليًا إلى صلاحية.
- Backend: `GET /v1/candidate/entitlements`, `/v1/candidate/courses`, `/v1/courses`, `/v1/courses/{course}`, `/v1/courses/{course}/lectures`. يُعاد `course_id`, `status`, `activated_at`, `expires_at?` مع pagination؛ يفحص كل protected request على الخادم.
- النجاح: مقرر نشط يفتح تفاصيل ومحاضراته. عدم الاشتراك/انتهاء/سحب: بطاقة مقفلة و403 مباشر لأي URL/ID محاضرة أو اختبار أو نقاش. صفحات استحقاق ناقصة أو خطأ الشبكة: فشل مغلق، بلا fallback إلى catalog fixture في real.

## 4. مشاهدة المحاضرة والتقدم

`S022 → S025 → S026 Player/Fullscreen → S020 Learning History أو S016 My Learning`.

- Flutter الحالي: UI مشغل ومؤقت/موضع تجريبي؛ صورة الفيديو لا تعني بث HLS. استئناف/جودة/ملء شاشة وحالات عدم الإتاحة واجهات مرئية.
- Backend: `POST /v1/courses/{course}/lectures/{lecture}/playback-authorizations` يرد `url`, `expires_at`, `resume_seconds`, `quality_options?` بعد إعادة فحص المرشح/الاستحقاق/الجهاز. `GET/PUT .../progress` تحفظ موضعًا بحدود المدة ووقت UTC.
- النجاح: رابط قصير الأجل للمحاضرة المصرح بها، حفظ الموضع ثم استئناف نفس المرشح. الفشل: 401/403/410 أو انقطاع الاتصال/انتهاء الرابط؛ لا يُعاد استخدام URL منتهي. حماية المحتوى الكاملة وAWS HLS/DRM غير متحققين في التطبيق الحالي.

## 5. اختبار المحاضرة والنتائج

`S025 → S027 Quiz → S028 Result → S016/S020 Progress`.

- Flutter: أسئلة ودرجات ومحاولات fixture محلية لتجربة الواجهة، وليست تقييمًا رسميًا.
- Backend: `GET .../quiz` دون الإجابات الصحيحة؛ `POST .../quiz/attempts` بخرائط `question_id → option_id`، وتقييم وحفظ النتيجة على الخادم؛ `GET .../quiz/attempts` والتفصيل للمراجعة وفق سياسة نشر الإجابات.
- النجاح: `attempt_id`, `score`, `total`, `passed`, `submitted_at` من الخادم. الفشل: 403 استحقاق، 409/422 محاولة غير صالحة، 429 حد المحاولات، 5xx؛ لا تُعرض نتيجة محلية في real. درجة النجاح وحد المحاولات قرار منتج/Backend.

## 6. أسئلة المحاضرة والمحادثة العامة

`S025 → S030 Ask → S031 Detail → S032 Compose` للمحاضرة؛ `S022 → S029 Course Conversation` للمقرر. تبويب S017 يلخصهما دون دمجهما.

- Flutter: إضافة/رد/بلاغ محلي fixture، نطاق المحاضرة منفصل عن المقرر. لا إرسال حقيقي.
- Backend: `GET/POST .../lectures/{lecture}/questions`, `POST .../questions/{post}/reports`; `GET/POST .../conversation`, `POST .../conversation/{post}/reports`. يدعم `parent_id?`, `moderation_status`, pagination.
- النجاح: رد محفوظ بمعرّف وحالة اعتدال، يظهر في النطاق الصحيح فقط. الفشل: 403 مقرر أو محاضرة، 404 منشور خارج النطاق، 422 نص، 429 إساءة استخدام؛ لا يدعي Flutter التسليم عند فشل الشبكة.

## 7. الإعلانات والإشعارات

`S014/S019 → S033 Announcements → S034 Detail`؛ `S014/S018 → S035 Notifications → S036 Detail`؛ `S035 → S037 Preferences`.

- Flutter: demo feed في debug؛ real يعرض unavailable إلى أن يتصل الخادم. تفضيلات الإشعارات لها API adapter مع rollback عند الفشل.
- Backend: feed مرشح مصفى بحقوق المقرر، تفاصيل الإعلان، قائمة/تفاصيل/تعليم مقروء للإشعارات، GET/PUT تفضيلات بخمس قيم Boolean المتوقعة، تسجيل push token بموافقة المستخدم.
- النجاح: القراءة/عدم القراءة موحّدان عبر الأجهزة؛ فتح target يعيد فحص الصلاحية. الفشل: 403/404 لمحتوى خارج جمهور المرشح، 401 جلسة، empty feed صريح؛ لا تستخدم deep link للإفلات من entitlement.

## 8. الجهاز والحساب والدعم

`S018 Profile → S044 Settings → S040 Device / S043 Edit Profile / S042 Delete Account / S045 Help → S046 Contact / S047 FAQ / S038 About / S041 Legal`.

- Flutter: معلومات جهاز/طلبات دعم تجريبية حيث لا API؛ لا إعادة ضبط الجهاز ذاتيًا. حذف الحساب S042 يؤكد النية فقط؛ لا يحذف فعليًا. تسجيل الخروج Firebase قائم.
- Backend: `GET /v1/candidate/device`, `POST /v1/candidate/device-reset-requests`, `GET/PATCH /v1/candidate/settings`, `POST /v1/candidate/support-requests`, `DELETE /v1/candidate/account` بعد إثبات حديث وسياسة احتفاظ. جلسة/جهاز المرشح تُفحص في كل protected call.
- النجاح: طلب إعادة ضبط `pending` لحين إجراء إداري؛ تذكرة دعم بمعرّف؛ حذف مؤكد يوقف الوصول ويلغي الجلسات. الفشل: device mismatch/blocked يظهر شاشة تفسيرية ودعم، مع 403 لا تفويض؛ لا تسجّل بيانات خاصة في log.

## 9. إصدار التطبيق والأخطاء

`S048 Application Status`, `S049 Update Required`, `S050 Unknown Route`.

- `GET /v1/app/version` **مقترح** لتحديد حد الإصدار و`store_url`؛ S049 واجهة، وسياسة release/staging غير مثبتة. S048 وS050 عروض محلية للأخطاء والتنقل؛ يجب ألا تسرّب تفاصيل خادم حساسة.
- فشل API: استجابة خطأ موحدة بـ`code`, `message`, `errors`, `request_id`; 401 ينهي صلاحية طلب محمي بأمان، 403 يوضح القيود، timeout/offline يسمح إعادة المحاولة دون توليد بيانات وهمية.
