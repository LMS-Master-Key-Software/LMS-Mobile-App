# متطلبات Laravel لتكامل Master Key Academy

**الحالة:** لا يوجد endpoint Laravel حي متحقق منه. جميع الـ45 طريقة/مسار `/v1` في [BACKEND_ENDPOINT_HANDOFF.md](../BACKEND_ENDPOINT_HANDOFF.md) هي `PROPOSED_REQUIRED / BACKEND_BLOCKED` وليست وعدًا بأن الخادم نفّذها. Firebase Auth SDK هو مسار هوية Flutter الحالي؛ صور هذه الحزمة fixture محلية، وليست بيانات إنتاج.

## P0 — الهوية والجلسة

1. تحقق على الخادم من Firebase ID token في كل protected request: signature, issuer, audience, expiry، وإبطال الهوية حسب السياسة. اربط `firebase_uid` بسجل مرشح واحد. لا تثق بهوية أو مستوى أو حالة موافقة مرسلة من Flutter.
2. عرّف عقد الجلسة والجهاز: `X-Device-Id` إشارة فقط، وليست إثباتًا كافيًا. 401 للجلسة المنتهية و403 للجهاز المختلف/المرشح المحظور مع `code` ثابت، وإبطال جلسة الخادم عند الطلب إن تقرر.
3. ثبّت OpenAPI وبيئة staging وبيانات اختبار غير حساسة قبل تحويل Flutter إلى `API_MODE=real`. لا fallback تلقائي إلى fixture في release.

## P1 — المرشح والوثائق والاستحقاق

1. `GET/PATCH /v1/candidate/profile`؛ تحقق حقول 422 وأعد كائن المرشح الحالي. `GET /v1/candidate/verification` يعيد `status`, `assigned_level?`, `document_name?`, `rejection_reason?`, `reviewed_at?`.
2. `POST/PUT /v1/candidate/verification/document` multipart بحقل `document`: اتفقوا على MIME والحجم؛ افحص محتوى الملف لا امتداده فقط؛ تخزين خاص؛ سبب رفض واضح؛ upload success يعني `pending` لا `approved`.
3. الإدارة وحدها تصدر الموافقة/الرفض وتعيين المستوى. **تفعيل كل مقرر لكل مرشح منفصل عن المستوى.** `GET /v1/candidate/entitlements` يحتاج `course_id`, `status`, `activated_at`, `expires_at?` وجميع الصفحات قبل تقرير السماح. `active` فقط، ضمن الوقت المسموح، يفتح protected course. `expired/revoked/suspended` تمنع الوصول فورًا.
4. `GET /v1/levels`, `/v1/levels/{level}`, `/v1/courses`, `/v1/candidate/courses`, `/v1/courses/{course}`: ميز بين catalog المرئي والبيانات المحمية. لا يكشف تغيير URL محاضرات مقرر غير مفعل.

## P2 — المحاضرات والوسائط والتقدم

1. `GET /v1/courses/{course}/lectures`, `/lectures/{lecture}` بعد فحص موافقة المرشح واستحقاق المقرر والجهاز في **كل طلب**.
2. `POST .../playback-authorizations` يعيد signed, short-lived HTTPS URL و`expires_at`, `resume_seconds`, `quality_options?`؛ فحص الصلاحية عند إصدار الرابط وتجديده. التخزين/البث المحمي تحت سيطرة الخادم وأعضاء الفريق المختصين. واجهة Flutter الحالية محاكاة؛ لا تفترض HLS أو DRM أو منع تصوير مفعلًا.
3. `GET/PUT .../progress` يحفظ موضعًا لكل مرشح/محاضرة، مع تحقق bounds/idempotency وUTC timestamps. progress التاريخي لا يمنح حق تشغيل بعد سحب الاستحقاق.

## P3 — الاختبارات والنقاشات والإشعارات

1. `GET .../quiz` يرسل السؤال والخيارات ومعرفاتها **بلا الإجابات الصحيحة**. `POST .../quiz/attempts` يقيّم على الخادم ويحفظ المحاولة ويعيد score/pass. `GET .../attempts` والتفصيل يعيدان ما تسمح به سياسة الإفصاح. حدود المحاولات ودرجة النجاح تُضبط إداريًا، لا من fixture Flutter.
2. Ask للمحاضرة وconversation للمقرر موارد منفصلة؛ validate `course_id/lecture_id/post_id` مع entitlement؛ دعم `parent_id`, moderation, reports, rate limits وpagination ثابتة.
3. Feed الإعلانات مفلتر لجمهور المرشح والمقررات الفعالة. الإشعارات owner-only، read/unread محفوظ، target لا يتجاوز guard. تفضيلات Flutter الحالية تتوقع خمس قيم Boolean: `verification`, `lectures`, `quizzes`, `discussions`, `announcements`. دفع push يحتاج موافقة المستخدم وتدوير token.

## P4 — الحساب والجهاز والدعم والإصدار

1. `GET /v1/candidate/device`, `POST /v1/candidate/device-reset-requests`: الطلب لا يعيد الربط ذاتيًا؛ إدارة المراجعة وحدها تفعل ذلك. عرّف device mismatch, blocked, reset pending/restored error codes.
2. `GET/PATCH /v1/candidate/settings`, `POST /v1/candidate/support-requests`, `DELETE /v1/candidate/account`: تحقّق الهوية وإثبات حديث للحذف، سياسة حفظ/إزالة البيانات، إبطال الوصول، وعدم تسجيل مرفقات حساسة.
3. `GET /v1/app/version` عام بسياسة min/latest/store URL لكل منصة. وثائق Terms/Privacy تحتاج نسخة قانونية معتمدة وتاريخ سريان.

## Wire contract المقترح

```json
{"data":{"id":"course-a","title":"Oral anatomy","level":1,"entitlement_status":"active"}}
```

```json
{"data":[{"course_id":"course-a","status":"active","activated_at":"2026-10-27T10:00:00Z","expires_at":null}],"meta":{"current_page":1,"last_page":1,"per_page":20,"total":1}}
```

```json
{"code":"COURSE_ACCESS_DENIED","message":"Access denied","errors":{},"request_id":"req-123"}
```

التفاصيل لكل method، request/response، والصلاحيات موجودة في [SCREEN_API_MAPPING.md](SCREEN_API_MAPPING.md) و[الجرد الأصلي](../BACKEND_ENDPOINT_HANDOFF.md). هذه الأمثلة **مقترحة**، لا استجابات خادم مؤكدة. IDs نصية، الوقت UTC ISO 8601، `204` بلا body، و`page/per_page` بحدود ثابتة. أخطاء متوقعة: 400/401/403/404/409/413/415/422/429/5xx؛ يُعاد `request_id` لتتبع آمن.

## ما يجب تسليمه إلى فريق Flutter

- OpenAPI مع أمثلة لكل success/error، ونسخة staging، وقاعدة URL، وبيانات اختبار وهمية لمرشح pending/rejected/approved، مقررين activated/expired/revoked، وجهاز مطابق/مختلف.
- Firebase project audience/issuer المعتمدان على الخادم، مفاتيح/اعتمادات عبر قناة أسرار خارج المستودع، وقرارات سياسة document, device, quiz, discussion, retention, media expiry.
- اختبارات عقد متفق عليها للأخطاء، pagination، multipart/cancel، إعادة تشغيل الفيديو، scoring، entitlement على الرابط المباشر، revocation الفوري، واستعادة الجلسة. الصور لا تثبت هذه السلوكيات.
