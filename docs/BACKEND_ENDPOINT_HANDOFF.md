# تسليم عقود Backend لتطبيق Master Key Academy

كل مسار `/v1/...` أدناه **PROPOSED_REQUIRED / BACKEND_BLOCKED**: وجوده في `ApiContract` و`CandidateApiGateway` دليل على عقد Flutter المقترح، وليس دليلًا على خادم عامل. عدد العقود **45 طريقة/مسار**؛ endpoint حقيقي تم التحقق منه: **0**. عمليات الدخول نفسها `VERIFIED_EXISTING` كمسار SDK داخل Flutter، لا كاختبار Firebase إنتاجي.

## قواعد إلزامية

1. Firebase Auth هو مزوّد الدخول الحالي. تحقق Laravel من Firebase ID token في كل طلب محمي: issuer/audience/signature/expiry/revocation ثم اربط `uid` بمرشح واحد. لا تُنشئ تسجيل دخول Laravel موازيًا دون قرار منفصل.
2. الدخول ≠ موافقة المرشح. رفع المستند لا يوافق تلقائيًا. قرار المراجع وتعيين المستوى إداريان.
3. المسؤول يفعّل **كل مقرر منفردًا** للمرشح. المستوى تصنيف فقط ولا يفتح جميع مقرراته. افحص `candidate → active entitlement → course → lecture` في الخادم لكل طلب، بما فيه الروابط المباشرة.
4. افحص ربط الجهاز/الجلسة على الخادم. `X-Device-Id` معرّف تثبيت غير موثوق وحده؛ طلب إعادة ضبط الجهاز طلب إداري، وليس إعادة ربط ذاتية.
5. تفويض الفيديو قصير الأجل وتقييم الاختبار وحدود المحاولات في الخادم. بيانات debug ليست بيانات إنتاج. لا تَعِد بمنع تصوير مطلق أو DRM لم ينفذ.

## البنية الحالية على Flutter

- `lib/src/config/app_config.dart`: Dio مشترك وبيئة `API_BASE_URL`. `ApiRuntimeMode.real` في release؛ غياب URL صالح يُنتج فشلًا ولا يحول إلى mock.
- `lib/src/services/api/backend_api_client.dart`: parsing/timeout/401/403/network/multipart؛ `auth_token_provider.dart`/interceptor يضيف Firebase ID token وبيانات الجهاز.
- `lib/src/services/api/api_contract.dart` و`candidate_api_gateway.dart` و`api_dto.dart`: المسارات، الطرق، DTO والترقيم المقترح.
- `lib/src/features/dental/data/repositories/api_candidate_backend_repository.dart`: snapshot المرشح والتحقق والاستحقاقات؛ في real تُعطّل محاضرات `DentalCatalog` المحلية حتى توصيل محتوى الخادم.
- `lib/src/features/profile/data/repositories/api_account_requests_repository.dart`: الدعم وإعادة ضبط الجهاز؛ `NotificationPreferencesCubit` يقرأ/يحفظ تفضيلات API. باقي القوائم لا تزال تحتاج توصيلًا.

## جرد الـ45 عقدًا

| الحالة | Method | Path | الشاشات | Request | Response المتوقعة | التفويض |
|---|---|---|---|---|---|---|
| PROPOSED_REQUIRED | DELETE | `/v1/candidate/sessions/current` | S044 (جلسة الخادم المقترحة؛ لا تغيّر Firebase logout الحالي) | Current Firebase token + device headers | `204` or `{status}` | Revoke server session/device grant; Firebase sign-out remains client-owned |
| PROPOSED_REQUIRED | GET | `/v1/candidate/profile` | S002, S003, S014, S018, S019, S043 | — | `{id, firebase_uid, name, email, phone?, education?}` | Owner only; bootstrap/current user |
| PROPOSED_REQUIRED | PATCH | `/v1/candidate/profile` | S002, S003, S014, S018, S019, S043 | `{name, phone?, education?}` | Updated profile object | Owner; 422 field errors |
| PROPOSED_REQUIRED | GET | `/v1/candidate/verification` | S001, S004, S014, S018, S023 | — | `{status, assigned_level?, document_name?, rejection_reason?, reviewed_at?}` | Owner; reviewer/admin controls status and level |
| PROPOSED_REQUIRED | POST | `/v1/candidate/verification/document` | S001 | Multipart `document` | Verification object, normally `pending` | Owner; type/size validation; never approve on upload |
| PROPOSED_REQUIRED | PUT | `/v1/candidate/verification/document` | S001 | Multipart `document` | Verification object, normally `pending` | Owner; replacement/resubmission policy |
| PROPOSED_REQUIRED | GET | `/v1/levels` | S015 | `page`, `per_page` | Paginated `{id, name, summary}` | Authenticated classification catalog |
| PROPOSED_REQUIRED | GET | `/v1/levels/{level}` | S021 | `level` | Level summary | Authenticated; level is not an entitlement |
| PROPOSED_REQUIRED | GET | `/v1/courses` | S021 | `level?`, `q?`, `page`, `per_page` | Paginated course summaries with `entitlement_status` | Catalog visibility policy TBD |
| PROPOSED_REQUIRED | GET | `/v1/candidate/courses` | S014, S015, S016, S019, S023 | `page`, `per_page` | Paginated candidate course summaries | Owner; active/expired/revoked status visible |
| PROPOSED_REQUIRED | GET | `/v1/candidate/entitlements` | S015, S021 | `page`, `per_page` | Paginated `{course_id, status, activated_at, expires_at?}` | Owner; admin-managed records |
| PROPOSED_REQUIRED | GET | `/v1/courses/{course}` | S022 | Course ID | `{id, level, title, description, entitlement_status, lectures_count}` | Authenticated; protected fields only with entitlement |
| PROPOSED_REQUIRED | GET | `/v1/courses/{course}/progress` | S016, S020 | Course ID | `{completed_lectures, total_lectures, last_lecture_id?, updated_at}` | Owner + active or historical entitlement per policy |
| PROPOSED_REQUIRED | GET | `/v1/courses/{course}/lectures` | S022 | Course ID, `page`, `per_page` | Paginated lecture summaries | Approved + active course entitlement |
| PROPOSED_REQUIRED | GET | `/v1/courses/{course}/lectures/{lecture}` | S025 | IDs | `{id, course_id, title, duration_seconds, completed, resources[]}` | Approved + active course entitlement |
| PROPOSED_REQUIRED | POST | `/v1/courses/{course}/lectures/{lecture}/playback-authorizations` | S026 | IDs, verified device/session | `{url, expires_at, resume_seconds, quality_options?}` | Recheck entitlement, approval and device at issue time; short TTL |
| PROPOSED_REQUIRED | GET | `/v1/courses/{course}/lectures/{lecture}/progress` | S020, S026 | IDs | `{position_seconds, completed, updated_at}` | Owner + active course entitlement |
| PROPOSED_REQUIRED | PUT | `/v1/courses/{course}/lectures/{lecture}/progress` | S020, S026 | `{position_seconds, completed}` | Updated progress | Owner + active course entitlement; validate position bounds |
| PROPOSED_REQUIRED | GET | `/v1/courses/{course}/lectures/{lecture}/quiz` | S027 | IDs | Quiz metadata + question IDs/prompts/options; **no correct answers** | Approved + active course entitlement |
| PROPOSED_REQUIRED | POST | `/v1/courses/{course}/lectures/{lecture}/quiz/attempts` | S027, S028 | `{answers: {question_id: option_id}}` | `{attempt_id, score, total, passed, submitted_at}` | Server scores, enforces attempt policy and idempotency |
| PROPOSED_REQUIRED | GET | `/v1/courses/{course}/lectures/{lecture}/quiz/attempts` | S027, S028 | IDs, `page` | Paginated candidate attempts | Owner + course access/history policy |
| PROPOSED_REQUIRED | GET | `/v1/courses/{course}/lectures/{lecture}/quiz/attempts/{attempt}` | S028 | Attempt ID | Score plus permitted answer review | Owner; release answers only per assessment policy |
| PROPOSED_REQUIRED | GET | `/v1/courses/{course}/lectures/{lecture}/questions` | S017, S030, S031, S032 | IDs, `page` | Paginated lecture Ask threads/replies | Approved + active course entitlement |
| PROPOSED_REQUIRED | POST | `/v1/courses/{course}/lectures/{lecture}/questions` | S017, S030, S031, S032 | `{body, parent_id?}` | `{id, body, parent_id?, moderation_status}` | Approved + active course entitlement; rate-limit/moderate |
| PROPOSED_REQUIRED | POST | `/v1/courses/{course}/lectures/{lecture}/questions/{post}/reports` | S031 | `{reason}` | `{report_id, status}` | Entitled candidate; server verifies post belongs to lecture |
| PROPOSED_REQUIRED | GET | `/v1/courses/{course}/conversation` | S017, S029 | Course ID, `page` | Paginated course-wide posts/replies | Approved + active course entitlement |
| PROPOSED_REQUIRED | POST | `/v1/courses/{course}/conversation` | S017, S029 | `{body, parent_id?}` | `{id, body, parent_id?, moderation_status}` | Approved + active course entitlement; rate-limit/moderate |
| PROPOSED_REQUIRED | POST | `/v1/courses/{course}/conversation/{post}/reports` | S029 | `{reason}` | `{report_id, status}` | Entitled candidate; post belongs to course |
| PROPOSED_REQUIRED | GET | `/v1/courses/{course}/announcements` | S022/S033 (عقد موجود، الشاشة الحالية لا تستدعيه) | Course ID, `page` | Paginated `{id, title, body, published_at}` | Define per-course audience and historical access |
| PROPOSED_REQUIRED | GET | `/v1/courses/{course}/announcements/{id}` | S034 (عقد موجود، الشاشة الحالية لا تستدعيه) | Announcement ID | Announcement detail | Same course audience check |
| PROPOSED_REQUIRED | GET | `/v1/candidate/announcements` | S014, S019, S033 | `page` | Paginated cross-course/public announcement feed | Authenticated; filter by candidate course entitlement and public audience |
| PROPOSED_REQUIRED | GET | `/v1/candidate/announcements/{id}` | S034 | Announcement ID | Announcement detail and target course | Same audience check; no cross-course leak |
| PROPOSED_REQUIRED | GET | `/v1/candidate/notifications` | S035 | `page`, `per_page`, `unread?` | Paginated `{id, title, body, type, read_at?, target?}` | Owner only |
| PROPOSED_REQUIRED | GET | `/v1/candidate/notifications/{id}` | S035, S036 | Notification ID | Notification detail | Owner only; validate target deep link |
| PROPOSED_REQUIRED | PATCH | `/v1/candidate/notifications/{id}` | S035, S036 | `{read: true}` | `{id, read_at}` or `204` | Owner only |
| PROPOSED_REQUIRED | GET | `/v1/candidate/notification-preferences` | S037 | — | `{email, push, categories...}` | Owner only |
| PROPOSED_REQUIRED | PUT | `/v1/candidate/notification-preferences` | S037 | Preference booleans | Saved preferences | Owner; honor consent |
| PROPOSED_REQUIRED | POST | `/v1/candidate/push-tokens` | S037 | `{token, platform}` | `204` or registration ID | Owner + current device; rotate/delete on logout |
| PROPOSED_REQUIRED | GET | `/v1/candidate/settings` | S044 | — | Account settings object | Owner only |
| PROPOSED_REQUIRED | PATCH | `/v1/candidate/settings` | S044 | Allowed settings fields | Updated settings | Owner; 422 validation |
| PROPOSED_REQUIRED | GET | `/v1/candidate/device` | S018, S040, S044 | Device header | `{status, registered_device, bound_at, reset_request?}` | Owner; server-owned binding |
| PROPOSED_REQUIRED | POST | `/v1/candidate/device-reset-requests` | S040, S046 | `{reason}` | `{request_id, status: pending}` | Owner; **does not** reset binding locally |
| PROPOSED_REQUIRED | POST | `/v1/candidate/support-requests` | S042, S046 | `{subject, message, category?}` | `{ticket_id, status, created_at}` | Owner; abuse protection |
| PROPOSED_REQUIRED | DELETE | `/v1/candidate/account` | S042 | Explicit confirmation + recent-auth proof | `202 {request_id,status}` or `204` | Owner; deletion/retention policy, then revoke sessions |
| PROPOSED_REQUIRED | GET | `/v1/app/version` | S049 | `platform`, installed version/build | `{min_version, latest_version, mandatory, store_url}` | Public; signed/controlled policy recommended |

## أمثلة JSON مقترحة، وليست استجابات مؤكدة

### مرشح/مراجعة/استحقاق

```json
{"data":{"status":"approved","assigned_level":1,"document_name":"proof.pdf","rejection_reason":null}}
```

```json
{"data":[{"course_id":"course-a","status":"active","activated_at":"2026-10-27T10:00:00Z","expires_at":null},{"course_id":"course-b","status":"revoked","activated_at":"2026-10-01T10:00:00Z","expires_at":null}],"meta":{"current_page":1,"last_page":1,"per_page":20,"total":2}}
```

### محاضرة/تشغيل/تقدم

```json
{"data":{"id":"lecture-a","course_id":"course-a","title":"Oral anatomy","duration_seconds":1200,"completed":false,"resources":[]}}
```

```json
{"data":{"url":"https://media.example.invalid/short-lived-manifest.m3u8","expires_at":"2026-10-27T10:05:00Z","resume_seconds":240,"quality_options":["auto"]}}
```

### اختبار/نقاش/إشعار

```json
{"data":{"attempt_id":"attempt-a","score":2,"total":3,"passed":false,"submitted_at":"2026-10-27T10:00:00Z"}}
```

```json
{"data":{"id":"post-a","body":"Question about a clinical landmark","parent_id":null,"moderation_status":"pending"}}
```

```json
{"data":{"id":"notification-a","title":"Course activated","body":"Course A is available","type":"course","read_at":null,"target":{"course_id":"course-a"}}}
```

### خطأ موحد

```json
{"code":"COURSE_ACCESS_DENIED","message":"Access denied","errors":{},"request_id":"req-123"}
```

## قواعد الـwire والتعامل مع الحالات

- Resource: `{"data":{...}}`؛ قائمة: `{"data":[...],"meta":{"current_page":1,"last_page":1,"per_page":20,"total":0}}`. IDs نصية، الوقت UTC ISO 8601، و`204` دون body.
- حقول DTO الإلزامية مذكورة في `api_dto.dart`: الاستحقاق يحتاج `course_id/status/activated_at` وتاريخ انتهاء صالح؛ التحقق يحتاج `status`؛ course/lecture/quiz/notification DTO تتطلب حقولها حسب `fromJson`. الحقول الاختيارية معلّمة `?` في الجدول أعلاه. يجب تثبيت OpenAPI قبل الدمج.
- **مطابقة Flutter الحالية بدقة:** `ApiCourseDto` يتطلب `id` و`title` و`level` (عدد صحيح) و`entitlement_status`؛ `ApiLectureDto` يتطلب `id/title/duration_seconds` ويقرأ `completed` إن وُجد؛ `ApiPlaybackDto` يتطلب رابط HTTPS و`expires_at` و`resume_seconds` غير سالب؛ `ApiQuizQuestionDto` يتطلب `id/prompt/options[]`؛ `ApiQuizResultDto` يتطلب `attempt_id/score/total/passed`؛ `ApiDiscussionPostDto` يتطلب `id/body/moderation_status`؛ `ApiNotificationDto` يتطلب `id/title/body` ويعتبر `read_at != null` مقروءًا. الاستجابة المخالفة تفشل parsing ولا تعرض بيانات تخمينية.
- `NotificationPreferencesCubit` يتوقع في `data` خمس قيم Boolean مسطحة بأسماء `verification`, `lectures`, `quizzes`, `discussions`, `announcements`. وصف `email/push/categories` في الجدول فكرة منتج أوسع **غير متوافقة مع المستهلك الحالي** حتى يُتفق على تحويل DTO؛ لا ترسلها وحدها على أنها العقد النهائي.
- `page` موجب و`per_page` محدود، مع ترتيب ثابت. اجلب **كل صفحات الاستحقاقات** قبل منح الوصول؛ نقص صفحة يفشل مغلقًا. فلاتر catalog المقترحة `level?` و`q?`، وقائمة الإشعارات `unread?`.
- ملف multipart بحقل `document`، PDF/JPEG/PNG مبدئيًا، مع اسم، حجم/MIME معتمدين بعد اتفاق المنتج، فحص محتوى فعلي وتخزين خاص. تقدم/إلغاء على العميل؛ الإلغاء لا يثبت حذف ملف وصل للخادم.
- أخطاء HTTP المطلوبة: `400` صيغة، `401` هوية/جلسة، `403` موافقة/مقرر/جهاز، `404` مجهول أو مخفي، `409` تضارب، `413` حجم، `415` نوع، `422` تحقق حقول، `429` معدل، `5xx` خدمة. ترجع شاشة Flutter loading/empty/error/retry؛ لا fallback إلى demo في real.
- لا تُرسل الإجابات الصحيحة مع `GET quiz`. الخادم يحدد pass mark والقيود ويعيد نتيجة محاولة محفوظة. الردود وبلاغات النقاش تتحقق من انتماء المنشور للمحاضرة/المقرر وتُراجع.
- قراءة الإشعار وهدف الانتقال ملك للمرشح، وتتحقق الصلاحية عند فتح الهدف حتى لو كان الإشعار قديمًا. سجّل push token بعد موافقة المستخدم والجهاز الصحيح.
- حذف الحساب يحتاج سياسة احتفاظ، إثبات دخول حديثًا، التنسيق مع Firebase وإبطال الجلسات. إعداد النسخة الإلزامية يحتاج `store_url` معتمدًا لكل منصة.

## العمل غير المتحقق

- **VERIFIED_EXISTING:** مسار Flutter إلى Firebase Auth SDK وDio/DTO/بوابة العقود فقط. لم يثبت نجاح Laravel API حي.
- **PROPOSED_REQUIRED:** جميع العقود الـ45 في الجدول.
- **BACKEND_BLOCKED:** تنفيذ الخادم، بيئة staging، OpenAPI، fixtures مرشح/مقرر/جهاز، وسائط محمية، سياسة الاختبار والمحتوى القانوني.
- **NOT_REQUIRED:** الشاشات الثابتة/التعريفية/404/نصوص الحماية نفسها. لا تختلق API لها.

## تسليم مطلوب من فريق Backend

OpenAPI موثق، HTTPS staging URL، معرف مشروع Firebase لا أسرار، قواعد مراجعة الوثائق، حالات entitlement، `request_id`، fixtures تغطي رفض/انتهاء/إلغاء/جهاز مخالف، حدود رفع الملفات، TTL للفيديو، سياسة الاختبار، أجوبة 401/403/422، عناوين المتاجر وسياسة حذف البيانات. انظر `BACKEND_HANDOFF_CHECKLIST.md` و`MASTER_BACKEND_API_SPEC.md`.
