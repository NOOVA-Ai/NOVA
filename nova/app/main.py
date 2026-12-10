from fastapi import Depends, FastAPI, File, Form, Header, HTTPException, UploadFile
from fastapi.responses import StreamingResponse
from pydantic import BaseModel, Field
from . import credits, llm, prompts, rag
from .ingest import ingest_pdf
from .config import settings
from .countries import COUNTRIES

app = FastAPI(title="Nova API")

def user(x_api_key: str = Header(...), x_user_id: str = Header("anon")) -> str:
    if x_api_key != settings.api_key:
        raise HTTPException(401, "مفتاح غير صحيح")
    return x_user_id

class Msg(BaseModel):
    role: str = Field(pattern="^(user|assistant)$")
    content: str = Field(max_length=8000)

class ChatReq(BaseModel):
    messages: list[Msg]

class EduReq(ChatReq):
    country: str = "eg"
    grade: str
    subject: str

class ExamReq(BaseModel):
    country: str = "eg"
    grade: str
    subject: str
    topic: str
    n: int = Field(5, ge=1, le=15)

def _sse(resp):
    async def gen():
        async for ch in resp:
            d = ch.choices[0].delta.content
            if d:
                yield f"data: {d}\n\n"
    return StreamingResponse(gen(), media_type="text/event-stream")

def _check(country, grade):
    if country not in COUNTRIES or grade not in COUNTRIES[country]["grades"]:
        raise HTTPException(400, "دولة أو صف غير مدعوم")

@app.get("/health")
def health():
    return {"ok": True}

@app.get("/countries")
def countries():
    return COUNTRIES

@app.get("/credits")
def my_credits(u: str = Depends(user)):
    return {"balance": credits.balance(u)}

@app.post("/chat")
async def chat(r: ChatReq, u: str = Depends(user)):
    credits.charge(u, "chat")
    return _sse(await llm.complete("chat", prompts.CHAT_SYSTEM, [m.model_dump() for m in r.messages[-12:]], True))

@app.post("/code")
async def code(r: ChatReq, u: str = Depends(user)):
    credits.charge(u, "code")
    return _sse(await llm.complete("code", prompts.CODE_SYSTEM, [m.model_dump() for m in r.messages[-12:]], True))

@app.post("/edu/ask")
async def edu_ask(r: EduReq, u: str = Depends(user)):
    _check(r.country, r.grade)
    credits.charge(u, "edu")
    q = r.messages[-1].content
    hits = rag.search(q, r.country, r.grade, r.subject)
    ctx = "\n".join(f"[{i+1}] ({h['source']} ص{h['page']}) {h['text']}" for i, h in enumerate(hits))
    sysmsg = prompts.tutor_system(r.country, r.grade, r.subject, ctx)
    return _sse(await llm.complete("edu", sysmsg, [m.model_dump() for m in r.messages[-12:]], True))

@app.post("/edu/exam")
async def edu_exam(r: ExamReq, u: str = Depends(user)):
    _check(r.country, r.grade)
    credits.charge(u, "exam")
    hits = rag.search(r.topic, r.country, r.grade, r.subject, k=8)
    ctx = "\n".join(h["text"] for h in hits)
    c = COUNTRIES[r.country]
    ask = prompts.EXAM.format(n=r.n, topic=r.topic, authority=c["authority"])
    for _ in range(2):  # محاولة ثانية لو الـ JSON فاسد
        out = await llm.text("edu", prompts.tutor_system(r.country, r.grade, r.subject, ctx), [{"role": "user", "content": ask}])
        qs = prompts.parse_exam(out)
        if qs:
            return {"questions": qs}
    raise HTTPException(502, "تعذر توليد الامتحان، حاول تاني")


@app.post("/admin/ingest")
def admin_ingest(file: UploadFile = File(...), country: str = Form("eg"), grade: str = Form(...), subject: str = Form(...),
                 x_admin_key: str = Header(...)):
    if x_admin_key != settings.admin_key:
        raise HTTPException(401, "مفتاح الأدمن غير صحيح")
    _check(country, grade)
    n = ingest_pdf(file.file, file.filename or "book.pdf", country, grade, subject)
    return {"chunks": n}
