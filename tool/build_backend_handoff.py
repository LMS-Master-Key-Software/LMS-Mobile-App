"""Build the backend handoff from the existing catalog and real captures.

Run after: flutter drive --driver=test_driver/backend_capture.dart
  --target=integration_test/backend_capture_test.dart -d <simulator>
"""

from __future__ import annotations

import hashlib
import html
import re
import struct
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / "docs"
OUT = DOCS / "backend_handoff"
SHOTS = OUT / "screenshots"


def text(path: Path) -> str:
    return path.read_text(encoding="utf-8")


def between(source: str, prefix: str) -> str:
    for line in source.splitlines():
        if line.startswith(prefix):
            return line[len(prefix) :].strip()
    return "غير مذكور في الجرد الحالي"


def first_bold_value(source: str, label: str) -> str:
    match = re.search(rf"\*\*{re.escape(label)}:\*\*\s*([^\n]+)", source)
    return match.group(1).strip() if match else "غير محدد"


catalog = text(DOCS / "COMPLETE_SCREEN_CATALOG.md")
endpoint_source = text(DOCS / "BACKEND_ENDPOINT_HANDOFF.md")
sections = re.findall(
    r"(?ms)^### (S\d{3}) · (.*?) / (.*?)\n(.*?)(?=^### S\d{3} ·|\Z)", catalog
)
screens = []
for sid, arabic, english, body in sections:
    if int(sid[1:]) > 50:
        continue
    line = between(body, "- **الوحدة/المسار/الملف:**")
    parts = [p.strip() for p in line.split(" · ")]
    route = parts[1].strip("`") if len(parts) > 1 else "غير محدد"
    file = parts[2].split("`")[1] if len(parts) > 2 and "`" in parts[2] else "غير محدد"
    feature = parts[0].strip("`") if parts else "غير محدد"
    status = re.search(r"الحالة `([^`]+)`", line)
    purpose = between(body, "- **الغرض والدخول:**")
    actions = between(body, "- **الأفعال المهمة:**")
    data = between(body, "- **المكتمل والبيانات الفعلية:**")
    missing = between(body, "- **الناقص/العائق:**")
    access = between(body, "- **الاعتماد المطلوب للبيانات:**")
    screenshots = sorted(p.name for p in SHOTS.glob(f"{sid}_*.png"))
    screens.append(
        dict(
            id=sid,
            arabic=arabic.strip(),
            english=english.strip(),
            route=route,
            file=file,
            feature=feature,
            status=status.group(1) if status else "غير محدد",
            purpose=purpose,
            actions=actions,
            data=data,
            missing=missing,
            access=access,
            screenshots=screenshots,
        )
    )

endpoints = []
in_table = False
for line in endpoint_source.splitlines():
    if line.startswith("## جرد الـ45 عقدًا"):
        in_table = True
        continue
    if in_table and line.startswith("## "):
        break
    if in_table and line.startswith("| PROPOSED_REQUIRED |"):
        cells = [c.strip() for c in line.strip("|").split("|")]
        if len(cells) >= 7:
            endpoints.append(
                dict(status=cells[0], method=cells[1], path=cells[2].strip('`'), screen=cells[3], request=cells[4], response=cells[5], auth=cells[6])
            )

pngs = sorted(SHOTS.glob("*.png"))
valid = []
invalid = []
digests = {}
duplicates = []
for path in pngs:
    raw = path.read_bytes()
    if len(raw) < 24 or raw[:8] != b"\x89PNG\r\n\x1a\n":
        invalid.append(path.name)
        continue
    width, height = struct.unpack(">II", raw[16:24])
    if width < 300 or height < 500:
        invalid.append(path.name)
        continue
    digest = hashlib.sha256(raw).hexdigest()
    if digest in digests:
        duplicates.append((digests[digest], path.name))
    else:
        digests[digest] = path.name
    valid.append((path.name, width, height))

for screen in screens:
    screen["screenshots"] = [name for name in screen["screenshots"] if name not in invalid]
    screen["endpoints"] = [e for e in endpoints if screen["id"] in re.findall(r"S\d{3}", e["screen"])]

mapped = [s for s in screens if s["screenshots"]]
missing = [s for s in screens if not s["screenshots"]]

expected_states = {
    "S001": "بلا ملف، اختيار/استبدال، رفع جارٍ، pending، خطأ upload، إعادة محاولة",
    "S002": "فارغ، تحقق حقول، حفظ جارٍ، نجاح، خطأ 422/شبكة",
    "S003": "مسودة متاحة أو مفقودة، متابعة/عودة",
    "S004": "not submitted، pending، approved، rejected مع السبب، blocked، خطأ طلب",
    "S012": "بدء وتحميل ثم إعادة توجيه تلقائية",
    "S014": "مرشح جديد، pending/rejected، approved، بيانات فارغة/خطأ",
    "S015": "مقررات فعالة/مقفلة، قائمة فارغة، تحميل/خطأ",
    "S016": "تقدم أو بلا محاضرات، تحميل/خطأ",
    "S017": "أسئلة/محادثات أو فراغ، تحميل/خطأ",
    "S018": "هوية/تحقق/جهاز محدث أو خطأ خدمة",
    "S020": "تاريخ موجود أو فارغ، تحميل/خطأ",
    "S021": "مستوى مصرح/غير مصرح، قائمة فارغة، تحميل/خطأ",
    "S022": "مقرر active/locked/expired/revoked، محاضرات فارغة، تحميل/خطأ",
    "S025": "محاضرة متاحة/مقفلة/غير متاحة، تحميل/خطأ",
    "S026": "ready، loading، playing/paused، resume، fullscreen، expired، device mismatch، playback/connection error",
    "S027": "تعليمات، أسئلة، إجابات ناقصة، إرسال، خطأ/غير متاح",
    "S028": "نجاح/رسوب، مراجعة إجابات مصرح بها أو محجوبة، خطأ جلب",
    "S029": "محادثة موجودة/فارغة، إرسال pending، moderation، فشل/إعادة محاولة",
    "S030": "أسئلة موجودة/فارغة، تحميل/خطأ، غير مصرح",
    "S031": "موضوع وردود أو 404/403، moderation، بلاغ",
    "S032": "نص فارغ/صالح، إرسال pending، نجاح/خطأ 422/429",
    "S033": "إعلانات موجودة/فارغة/غير متاحة، تحميل/خطأ",
    "S034": "تفاصيل، 403/404، تحميل/خطأ",
    "S035": "مقروء/غير مقروء، قائمة فارغة، تحميل/خطأ",
    "S036": "تفاصيل، هدف مصرح/مرفوض، 403/404",
    "S037": "تفضيلات محفوظة/جارٍ حفظها/rollback عند الفشل، تحميل/خطأ",
    "S040": "جهاز مطابق/مختلف/طلب إعادة ضبط pending، تحميل/خطأ",
    "S042": "تأكيد نية، طلب حذف قيد الإرسال، نجاح/فشل؛ لا حذف محلي",
    "S043": "حقول/تحقق، حفظ جارٍ، نجاح/خطأ",
    "S044": "قائمة إعدادات، خروج مؤكد/ملغى، خطأ بيانات الخادم",
    "S046": "رسالة فارغة/صالحة، إرسال، رقم تذكرة/خطأ",
    "S048": "خطأ عام/جلسة/اتصال، إعادة محاولة",
    "S049": "تحديث مطلوب/اختياري، رابط متجر صالح/مفقود",
    "S050": "404 ورجوع للرئيسية",
}

lines = [
    "# خريطة الشاشة وواجهات API — Master Key Academy",
    "",
    "المصدر: `COMPLETE_SCREEN_CATALOG.md` و`BACKEND_ENDPOINT_HANDOFF.md` وصور Flutter الفعلية في هذه الحزمة. جميع مسارات `/v1` أدناه **PROPOSED_REQUIRED**؛ لا يوجد endpoint Laravel مُتحقَّق منه. الصور الموسومة `fixture` تستخدم هوية وحالة محلية للاختبار فقط.",
    "",
    f"الشاشات الإنتاجية: **{len(screens)}**؛ الملتقطة: **{len(mapped)}**؛ بلا صورة: **{len(missing)}**. صور PNG الصالحة: **{len(valid)}**.",
    "",
    "| ID | الشاشة | المسار | الحالة | الصورة |",
    "|---|---|---|---|---|",
]
for s in screens:
    shot = ", ".join(f"[صورة](screenshots/{name})" for name in s["screenshots"]) or "لم تُلتقط"
    lines.append(f"| {s['id']} | {s['arabic']} / {s['english']} | `{s['route']}` | `{s['status']}` | {shot} |")
for s in screens:
    shots = ", ".join(f"[`{n}`](screenshots/{n})" for n in s["screenshots"]) or "لا صورة مؤكدة"
    captured_states = ", ".join(sorted({n.split('_fixture_', 1)[1].removesuffix('.png') for n in s["screenshots"]})) or "لا حالة ملتقطة"
    required_states = expected_states.get(s["id"], "العرض الافتراضي؛ تحقق من loading/error عند وجود طلب خارجي")
    lines.extend([
        "",
        f"## {s['id']} — {s['arabic']} / {s['english']}",
        "",
        f"- **المسار:** `{s['route']}` · **المصدر:** `{s['file']}` · **الوحدة:** `{s['feature']}` · **الحالة الحالية:** `{s['status']}`.",
        f"- **الصورة الفعلية:** {shots}. جميع الصور المتاحة في هذه التجربة fixture محلية؛ ليست دليل نجاح API حي.",
        f"- **الغرض والدخول:** {s['purpose']}",
        f"- **تفاعل المستخدم:** {s['actions']}",
        f"- **مصدر البيانات الفعلي:** {s['data']}",
        f"- **المصادقة/الموافقة/استحقاق المقرر:** {s['access']}",
        f"- **حالات موثقة بالصور:** {captured_states}. **حالات يجب التحقق منها عند الدمج:** {required_states}. غياب صورة حالة لا يعني أن الواجهة غير موجودة؛ ولا يثبت أنها تعمل مع الخادم. **العائق:** {s['missing']}",
    ])
    if s["endpoints"]:
        lines.extend(["", "| الحالة | Method | Endpoint | الطلب | الاستجابة المقترحة | التفويض |", "|---|---|---|---|---|---|"])
        for e in s["endpoints"]:
            lines.append(f"| `{e['status']}` | `{e['method']}` | `{e['path']}` | {e['request']} | {e['response']} | {e['auth']} |")
    elif "Firebase SDK" in s["access"]:
        lines.append("- **التكامل:** Firebase Auth SDK داخل التطبيق؛ لا Laravel endpoint مؤكد لهذه الشاشة.")
    else:
        lines.append("- **التكامل:** `NOT_REQUIRED` / محلي أو محتوى ثابت بحسب الشاشة؛ لا تختلق API لهذا العرض.")
(OUT / "SCREEN_API_MAPPING.md").write_text("\n".join(lines) + "\n", encoding="utf-8")

cards = []
for s in screens:
    thumbnails = "".join(
        f'<a href="screenshots/{html.escape(name)}" target="_blank"><img loading="lazy" src="screenshots/{html.escape(name)}" alt="{html.escape(s["english"])} fixture screenshot"></a>'
        for name in s["screenshots"]
    ) or '<div class="missing">No verified screenshot</div>'
    ep = ", ".join(f"{e['method']} {e['path']}" for e in s["endpoints"]) or "Firebase SDK / local / static"
    cards.append(
        f'<article data-search="{html.escape((s["id"] + " " + s["english"] + " " + s["arabic"] + " " + s["feature"]).lower())}" data-captured="{str(bool(s["screenshots"])).lower()}">'
        f'<div class="shots">{thumbnails}</div><div class="body"><h2>{s["id"]} · {html.escape(s["english"])}</h2>'
        f'<p lang="ar" dir="rtl">{html.escape(s["arabic"])}</p><code>{html.escape(s["route"])}</code>'
        f'<p><b>Status:</b> {html.escape(s["status"])} · <b>Source:</b> {html.escape(s["feature"])}</p>'
        f'<p><b>API:</b> {html.escape(ep)}</p><p class="small">{html.escape(s["purpose"])}</p>'
        f'<a href="SCREEN_API_MAPPING.md">Screen/API details</a></div></article>'
    )
page = f'''<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Master Key Academy · Backend handoff</title><style>
:root{{font-family:system-ui,-apple-system,sans-serif;color:#14213b;background:#e4f1f8}}body{{margin:0}}header{{background:#fff;padding:24px;position:sticky;top:0;box-shadow:0 2px 14px #0001;z-index:2}}h1{{margin:0 0 8px;color:#2475db}}nav a{{margin-right:18px;color:#2475db}}input{{padding:12px;border:1px solid #abc;border-radius:12px;width:min(420px,90%);margin-top:14px}}input[type=checkbox]{{width:auto}}label{{margin-left:12px}}main{{display:grid;grid-template-columns:repeat(auto-fill,minmax(310px,1fr));gap:18px;padding:24px}}article{{background:#fff;border-radius:18px;overflow:hidden;box-shadow:0 4px 18px #0001}}.shots{{display:flex;gap:4px;overflow:auto;height:250px;background:#d4e5ef;align-items:center;justify-content:center}}.shots img{{height:250px;width:auto}}.body{{padding:16px}}h2{{font-size:1.1rem}}p{{line-height:1.4}}code{{overflow-wrap:anywhere}}.small{{font-size:.85rem}}.missing{{color:#6b7280}}footer{{padding:20px}}a{{color:#2475db}}</style></head><body>
<header><h1>Master Key Academy · Backend handoff</h1><p>{len(screens)} production screens · {len(mapped)} screens with verified simulator captures · {len(valid)} PNG images. Screenshots marked fixture use local test data. All /v1 API paths are proposed.</p><nav><a href="SCREEN_API_MAPPING.md">Screen/API mapping</a><a href="USER_FLOWS.md">User flows</a><a href="BACKEND_REQUIREMENTS.md">Backend requirements</a><a href="SCREEN_CAPTURE_REPORT.md">Capture report</a><a href="SCREEN_CATALOG.pdf">PDF catalog</a></nav><input id="search" placeholder="Search screen ID, name, feature"><label><input id="captured" type="checkbox"> Captured only</label></header><main>{''.join(cards)}</main><footer>Actual Flutter iPhone simulator captures. No fabricated screenshots or production user data.</footer><script>const q=document.querySelector('#search'),c=document.querySelector('#captured');function filter(){{for(const a of document.querySelectorAll('article'))a.hidden=!a.dataset.search.includes(q.value.toLowerCase())||(c.checked&&a.dataset.captured!=='true')}}q.oninput=filter;c.onchange=filter</script></body></html>'''
(OUT / "index.html").write_text(page, encoding="utf-8")

captured_ids = {s["id"] for s in mapped}
report = [
    "# تقرير التقاط الشاشات",
    "",
    "- الجهاز: iPhone 16 Pro simulator (iOS)، تشغيل Flutter integration test عبر `flutter drive`.",
    "- الصور من Flutter renderer الفعلي؛ مستخدم وحالة مرشح محليان للاختبار. لا اتصال بخادم إنتاج ولا بيانات مستخدمين حقيقيين.",
    f"- شاشات الإنتاج في الجرد: **{len(screens)}**؛ شاشات لها صورة: **{len(captured_ids)}**؛ شاشات بلا صورة: **{len(missing)}**؛ PNG صحيحة: **{len(valid)}**.",
    f"- ملفات غير صالحة: **{len(invalid)}**؛ بصمات صور مكررة: **{len(duplicates)}**.",
    "- الصور التي تُظهر محتوى مرشح/مقرر/اختبار موسومة `fixture` في الاسم. Firebase login لم يُنفّذ بحساب حقيقي؛ هوية fake auth provider في test فقط.",
    "- التغطية هنا هي **capture على route** وليست إثباتًا لصحة كل زر أو API. حالات loading/error/empty/unauthorized لا تُعد ملتقطة إلا إذا وُجد ملف مستقل موسوم بالحالة.",
    "",
    "## الشاشات التي لم تُلتقط",
    "",
]
report.extend(f"- {s['id']} {s['english']} — `{s['route']}`؛ فشل/تعذر التقاط اختبار التكامل أو إعادة التوجيه. يلزم فحص سجل `flutter drive` وإعادة المحاولة." for s in missing)
if not missing:
    report.append("لا توجد شاشة من الـ50 بدون ملف PNG؛ يلزم فحص الصور بصريًا قبل اعتماد التغطية الوظيفية.")
report.extend(["", "## تغطية حالات إضافية", ""])
for sid, label in [
    ("S004", "pending"), ("S004", "rejected"),
    ("S022", "locked"), ("S022", "expired"),
    ("S021", "unauthorized_level"), ("S026", "device_mismatch"),
    ("S026", "loading"), ("S026", "connectionError"),
    ("S026", "expired"), ("S027", "questions"),
    ("S016", "empty"),
]:
    matches = list(SHOTS.glob(f"{sid}_*_fixture_{label}.png"))
    report.append(f"- {sid} `{label}`: {'صورة فعلية موجودة' if matches else 'لم تُلتقط؛ يلزم التقاط يدوي/إعادة أتمتة' }.")
report.extend(["", "## فحص الملفات", "", "| File | Size |", "|---|---|"])
report.extend(f"| `{n}` | {w}×{h} |" for n, w, h in valid)
if duplicates:
    report.extend(["", "## صور متطابقة البصمة", ""])
    report.extend(f"- `{a}` = `{b}`؛ راجع إعادة التوجيه أو الحالة المتشابهة." for a, b in duplicates)
(OUT / "SCREEN_CAPTURE_REPORT.md").write_text("\n".join(report) + "\n", encoding="utf-8")

archive = DOCS / "MASTER_KEY_BACKEND_HANDOFF.zip"
with zipfile.ZipFile(archive, "w", compression=zipfile.ZIP_DEFLATED) as z:
    for path in sorted(OUT.rglob("*")):
        if path.is_file():
            z.write(path, path.relative_to(DOCS))
print(f"screens={len(screens)} captured={len(mapped)} png={len(valid)} invalid={len(invalid)} duplicates={len(duplicates)} endpoints={len(endpoints)} zip={archive}")
