import uuid
from pypdf import PdfReader
from qdrant_client import models
from . import rag

def _chunks(text: str, size=900, overlap=150):
    i = 0
    while i < len(text):
        yield text[i:i + size]
        i += size - overlap

def ingest_pdf(fileobj, name: str, country: str, grade: str, subject: str) -> int:
    rag.ensure_collection()
    rows = []
    for n, page in enumerate(PdfReader(fileobj).pages, 1):
        for c in _chunks((page.extract_text() or "").strip()):
            if len(c) > 80:
                rows.append({"text": c, "page": n, "source": name, "country": country, "grade": grade, "subject": subject})
    for i in range(0, len(rows), 64):
        b = rows[i:i + 64]
        vecs = rag.embed([r["text"] for r in b])
        rag.client().upsert(rag.COLLECTION, [models.PointStruct(id=str(uuid.uuid4()), vector=v, payload=r) for v, r in zip(vecs, b)])
    return len(rows)
