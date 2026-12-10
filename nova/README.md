# نوفا — الباك إند (MVP)

FastAPI + LiteLLM (توجيه النماذج) + Qdrant (RAG للمناهج). جاهز لمرحلة: تعليم مصر + شات + كود.


```bash
cp .env.example .env
docker compose up -d
docker compose exec ollama ollama pull qwen2.5:7b
docker compose exec api python -m scripts.ingest data/curricula/eg/physics_sec3.pdf --country eg --grade sec3 --subject physics
```
ثم افتح http://localhost:8000/docs

## اختبار
`pytest -q` (اختبارات لا تحتاج النماذج)

## أمثلة
```bash
curl -N localhost:8000/edu/ask -H 'x-api-key: change-me' -H 'x-user-id: u1' -H 'content-type: application/json' \
 -d '{"grade":"sec3","subject":"physics","messages":[{"role":"user","content":"اشرحلي قانون أوم"}]}'
```

## الخطوات التالية
1. استبدال credits.py بـ Postgres + حسابات مستخدمين (JWT) ودفع.
2. دولة جديدة = مدخل في countries.py + رفع كتبها.
3. صور (FLUX/ComfyUI) وفيديو (Wan 2.x) كخدمات منفصلة بطابور مهام (Celery/Redis).
4. مراجعة بشرية من مدرسين وتقييم دقة الإجابات قبل الإطلاق.
5. حقوق الكتب: ارفع المفتوح فقط أو بترخيص من الوزارة/الناشر.

## نشر على Render (الأسهل)
1. Qdrant Cloud: أنشئ Cluster مجاني وخذ الرابط والمفتاح.
2. مزود النموذج: خذ مفتاح API (OpenAI أو Gemini...).
3. render.com ← New ← Blueprint ← اختر الريبو (فولدر nova) ← أدخل المتغيرات.
4. افتح `https://اسمك.onrender.com/docs`، ومن `/admin/ingest` ارفع كتاب PDF (Authorize بالـ x-admin-key).
5. ضع رابط السيرفر في تشغيل Build APK (api_url) وقيمة API_KEY نفسها.
