"""python -m scripts.ingest كتاب.pdf --country eg --grade sec3 --subject physics"""
import argparse
from app.ingest import ingest_pdf

p = argparse.ArgumentParser()
p.add_argument("pdf"); p.add_argument("--country", required=True)
p.add_argument("--grade", required=True); p.add_argument("--subject", required=True)
a = p.parse_args()
with open(a.pdf, "rb") as f:
    print("تم رفع", ingest_pdf(f, a.pdf.split("/")[-1], a.country, a.grade, a.subject), "مقطع")
