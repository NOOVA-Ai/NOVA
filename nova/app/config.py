from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    # أي نموذج يدعمه LiteLLM، والمفتاح بمتغير بيئة حسب المزود (OPENAI_API_KEY / GEMINI_API_KEY / ANTHROPIC_API_KEY ...)
    chat_model: str = "openai/gpt-4o-mini"
    edu_model: str = "openai/gpt-4o-mini"
    code_model: str = "openai/gpt-4o-mini"
    llm_api_base: str | None = None
    embed_model: str = "openai/text-embedding-3-small"
    qdrant_url: str = ""  # فارغ = تخزين محلي داخل السيرفر (للتجربة)
    qdrant_api_key: str | None = None
    api_key: str = "change-me"          # مفتاح التطبيق
    admin_key: str = "change-admin"     # مفتاح رفع الكتب
    free_credits: int = 50

    class Config:
        env_file = ".env"

settings = Settings()
