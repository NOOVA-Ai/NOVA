from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    chat_model: str = "ollama/qwen2.5:7b"
    edu_model: str = "ollama/qwen2.5:7b"
    code_model: str = "ollama/qwen2.5-coder:7b"
    llm_api_base: str | None = None
    qdrant_url: str = "http://localhost:6333"
    embed_model: str = "intfloat/multilingual-e5-small"
    api_key: str = "change-me"
    free_credits: int = 50

    class Config:
        env_file = ".env"

settings = Settings()
