from functools import lru_cache
from qdrant_client import QdrantClient, models
from sentence_transformers import SentenceTransformer
from .config import settings

COLLECTION = "curricula"

@lru_cache
def client() -> QdrantClient:
    return QdrantClient(url=settings.qdrant_url)

@lru_cache
def embedder() -> SentenceTransformer:
    return SentenceTransformer(settings.embed_model)

def embed(texts: list[str], query: bool = False) -> list[list[float]]:
    p = "query: " if query else "passage: "  # صيغة e5
    return embedder().encode([p + t for t in texts], normalize_embeddings=True).tolist()

def ensure_collection():
    c = client()
    if not c.collection_exists(COLLECTION):
        size = embedder().get_sentence_embedding_dimension()
        c.create_collection(COLLECTION, vectors_config=models.VectorParams(size=size, distance=models.Distance.COSINE))
        for f in ("country", "grade", "subject"):
            c.create_payload_index(COLLECTION, f, models.PayloadSchemaType.KEYWORD)

def search(q: str, country: str, grade: str, subject: str, k: int = 5) -> list[dict]:
    flt = models.Filter(must=[models.FieldCondition(key=n, match=models.MatchValue(value=v))
                              for n, v in (("country", country), ("grade", grade), ("subject", subject))])
    hits = client().query_points(COLLECTION, query=embed([q], True)[0], query_filter=flt, limit=k).points
    return [{**h.payload, "score": h.score} for h in hits]
