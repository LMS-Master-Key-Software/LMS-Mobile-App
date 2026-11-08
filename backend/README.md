# backend/ — مواصفات الـ APIs اللي التطبيق واقف عليها

الفولدر ده **مش فيه كود سيرفر**. ده عقد الـ APIs المستخرج من كود تطبيق الفلاتر،
جاهز تسلّمه لمبرمج الباك إند (لارافيل) ينفّذ عليه.

| الملف | إيه ده |
|---|---|
| **[API_CONTRACT.md](API_CONTRACT.md)** | ابدأ من هنا. كل endpoint بحقوله وأنواعه، والأخطاء اللي بتكسّر التطبيق |
| **[openapi.yaml](openapi.yaml)** | OpenAPI 3.1 — 40 مسار / 49 operation. يفتح في Swagger UI أو Postman |
| **[laravel-routes.php](laravel-routes.php)** | هيكل `routes/api.php` جاهز بنفس المسارات والـ verbs بالحرف |
| **[examples/](examples/)** | 14 نموذج JSON حقيقي للردود الصح (ولرسائل الخطأ) |

## من فين اتولدت دي

مش تخمين — كل حقل هنا مقروء فعلاً في:

- `lib/src/services/api/api_contract.dart` — المسارات (المصدر الوحيد للمسارات في التطبيق)
- `lib/src/services/api/api_dto.dart` — التحقّقات، وهي **صارمة**: حقل ناقص أو
  نوعه غلط = `ServerFailure` والشاشة تعرض error مش محتوى
- `lib/src/services/api/candidate_api_gateway.dart` — الـ verb والـ body والـ query لكل نداء
- `lib/src/middleware/auth_token_interceptor.dart` — الـ headers على كل request

## الوضع الحالي

الباك إند الحالي (`https://clinic.rcvryclub.tech/api`) منه **4 endpoints شغالة**:
login، logout، initial-password، me. الـ **45 الباقيين بيرجعوا 404**.

وفي حاجتين لازم تتحل برّه كود الـ API:

1. **شهادة TLS مش مغطّية `clinic.rcvryclub.tech`** — الشهادة فيها
   `rcvryclub.tech` و `www.rcvryclub.tech` بس، فـ Dio/Android/iOS بيرفضوا
   الاتصال (`CERTIFICATE_VERIFY_FAILED`)، و`curl -k` بس هو اللي بيوصل. يا تتعمل
   شهادة تغطّي الهوست، يا الـ API يتنقل لهوست مغطّي. **مش هنحط
   certificate-bypass في التطبيق.**
2. `/v1/me` و `/v1/auth/logout` بيرجعوا 403 لحد ما الباسورد الأولي يتغيّر.
   التطبيق بيتعامل مع ده صح (بيوجّه لشاشة تغيير الباسورد)، بس يتأكد إن ده مقصود.

## أسرع طريق لتشغيل التطبيق كامل

الترتيب بالتفصيل في [API_CONTRACT.md § 4](API_CONTRACT.md#4-suggested-build-order)،
وملخصه:

1. `candidate/profile` + `candidate/entitlements` + الكتالوج
   (`courses`، `candidate/courses`، `courses/{id}`، `lectures`، `progress`)
2. `playback-authorizations` + progress المحاضرة — مفيش فيديو يتشغّل قبلها
3. الكويز، الإشعارات، المناقشات
4. التوثيق والجهاز والدعم والإعلانات

## أكتر 5 حاجات بتكسّر التطبيق

1. `id` راجع رقم بدل نص → `'id' => (string) $this->id`
2. `simplePaginate()` بدل `paginate()` → `meta.last_page` و `total` ناقصين
3. `401` في مكان `403` → المستخدم يتسجّل خروج وسط الاستخدام
4. `is_newly_registered` أو `profile_complete` ناقصين من البروفايل
5. `entitlement_status` ناقص من الكورس، أو `completed` ناقص من المحاضرة

القائمة الكاملة (10 حاجات) في
[API_CONTRACT.md § 5](API_CONTRACT.md#5-ten-mistakes-that-will-break-the-app).

---

> أي حاجة مش واضحة في العقد ده، يكلّم فريق الفلاتر قبل ما ينفّذها — أرخص بكتير من
> اكتشاف اختلاف في شكل الـ response على الجهاز.
