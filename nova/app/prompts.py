from .countries import COUNTRIES

def tutor_system(country: str, grade: str, subject: str, context: str) -> str:
    c = COUNTRIES[country]
    return (
        f"أنت معلم خبير لمنهج {c['authority']}. الطالب في {c['grades'].get(grade, grade)}، مادة {subject}.\n"
        f"اشرح بـ{c['dialect']}، خطوة بخطوة، مع مثال، ثم اسأل سؤالاً قصيراً للتأكد من الفهم.\n"
        "اعتمد فقط على المقاطع المرفقة من الكتاب. إن لم تكفِ للإجابة قل ذلك بوضوح ولا تخترع معلومة أو مصدراً.\n"
        "اذكر رقم المقطع [1] [2] بعد كل معلومة أخذتها منه.\n\n"
        f"مقاطع الكتاب:\n{context or '(لا توجد مقاطع مطابقة)'}"
    )

EXAM = (
    "ولّد امتحان اختيار من متعدد من {n} أسئلة على: {topic}، بنفس نمط امتحانات {authority}. "
    'أخرج JSON فقط بدون أي نص آخر بهذا الشكل: [{{"q":"السؤال","options":["أ","ب","ج","د"],"answer":0,"why":"شرح قصير"}}] '
    "حيث answer رقم الإجابة الصحيحة (من 0 إلى 3)."
)

import json, re

def parse_exam(raw: str):
    m = re.search(r"\[.*\]", raw, re.S)
    if not m:
        return None
    try:
        data = json.loads(m.group(0))
        ok = [d for d in data if len(d.get("options", [])) == 4 and d.get("answer") in (0, 1, 2, 3) and d.get("q")]
        return ok or None
    except Exception:
        return None
CHAT_SYSTEM = "أنت نوفا، مساعد ذكي ودود. أجب بالعربية الواضحة وباختصار ومنظم."
CODE_SYSTEM = "أنت مهندس برمجيات محترف. اكتب كوداً نظيفاً وجاهزاً للتشغيل مع شرح موجز بالعربية."
