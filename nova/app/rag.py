from functools import lru_cache
import litellm
from qdrant_client import QdrantClient, models
from .config import settings

COLLECTION = "curricula"

@lru_cache
def client() -> QdrantClient:
    if not settings.qdrant_url:
        return QdrantClient(path="qdrant_data")  # وضع محلي: بيتمسح لما السيرفر المجاني يعيد التشغيل
    return QdrantClient(url=settings.qdrant_url, api_key=settings.qdrant_api_key)

def embed(texts: list[str], query: bool = False) -> list[list[float]]:
    r = litellm.embedding(model=settings.embed_model, input=texts)
    return [d["embedding"] for d in r.data]

def ensure_collection():
    c = client()
    if not c.collection_exists(COLLECTION):
        size = len(embed(["x"])[0])
        c.create_collection(COLLECTION, vectors_config=models.VectorParams(size=size, distance=models.Distance.COSINE))
        for f in ("country", "grade", "subject"):
            c.create_payload_index(COLLECTION, f, models.PayloadSchemaType.KEYWORD)

def search(q: str, country: str, grade: str, subject: str, k: int = 5) -> list[dict]:
    ensure_collection()
    flt = models.Filter(must=[models.FieldCondition(key=n, match=models.MatchValue(value=v))
                              for n, v in (("country", country), ("grade", grade), ("subject", subject))])
    hits = client().query_points(COLLECTION, query=embed([q], True)[0], query_filter=flt, limit=k).points
    return [{**h.payload, "score": h.score} for h in hits]
