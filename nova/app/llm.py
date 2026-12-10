"""طبقة التوجيه: كل قسم له نموذجه. تغيير النموذج = تغيير سطر في .env"""
import litellm
from .config import settings

ROUTES = {"chat": settings.chat_model, "edu": settings.edu_model, "code": settings.code_model}

async def complete(section: str, system: str, messages: list[dict], stream: bool = False):
    return await litellm.acompletion(
        model=ROUTES[section],
        api_base=settings.llm_api_base,
        messages=[{"role": "system", "content": system}, *messages],
        stream=stream,
        temperature=0.3 if section == "edu" else 0.7,
    )

async def text(section: str, system: str, messages: list[dict]) -> str:
    r = await complete(section, system, messages)
    return r.choices[0].message.content
