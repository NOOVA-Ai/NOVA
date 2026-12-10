"""رفع كتب المنهج: python -m scripts.ingest data/curricula/eg/physics_sec3.pdf --country eg --grade sec3 --subject physics
استخدم فقط كتب مفتوحة أو لديك ترخيص بها."""
import argparse, uuid
from pypdf import PdfReader
from qdrant_client import models
from app import rag

def chunks(text: str, size=900, overlap=150):
    i = 0
    while i < len(text):
        yield text[i:i + size]
        i += size - overlap

def main():
    p = argparse.ArgumentParser()
    p.add_argument("pdf"); p.add_argument("--country", required=True)
    p.add_argument("--grade", required=True); p.add_argument("--subject", required=True)
    a = p.parse_args()
    rag.ensure_collection()
    rows = []
    for n, page in enumerate(PdfReader(a.pdf).pages, 1):
        for c in chunks((page.extract_text() or "").strip()):
            if len(c) > 80:
                rows.append({"text": c, "page": n, "source": a.pdf.split("/")[-1],
                             "country": a.country, "grade": a.grade, "subject": a.subject})
    for i in range(0, len(rows), 64):
        b = rows[i:i + 64]
        vecs = rag.embed([r["text"] for r in b])
        rag.client().upsert(rag.COLLECTION, [models.PointStruct(id=str(uuid.uuid4()), vector=v, payload=r) for v, r in zip(vecs, b)])
    print(f"تم رفع {len(rows)} مقطع")

if __name__ == "__main__":
    main()
