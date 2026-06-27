from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import httpx
from bs4 import BeautifulSoup
from urllib.parse import urljoin
import re

app = FastAPI(title="Micron Watch API", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

MICRON_NEWS_URL = "https://investors.micron.com/latest-news"
date_re = re.compile(r"\b(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*.?s+d{1,2},s+d{4}\b")

@app.get("/api/v1/micron/latest-news")
async def micron_latest_news():
    async with httpx.AsyncClient(timeout=20.0, follow_redirects=True) as client:
        r = await client.get(MICRON_NEWS_URL)

    soup = BeautifulSoup(r.text, "html.parser")
    items = []

    for a in soup.select("a"):
        text = a.get_text(" ", strip=True)
        href = a.get("href")
        if not text or not href:
            continue
        if len(text) < 10:
            continue
        if "Read more" in text:
            continue

        date_match = date_re.search(text)
        published_at = date_match.group(0) if date_match else ""
        cleaned_title = date_re.sub("", text).strip(" -–|")
        if len(cleaned_title) < 10:
            continue

        items.append({
            "title": cleaned_title,
            "published_at": published_at,
            "url": urljoin(MICRON_NEWS_URL, href)
        })

    seen = set()
    unique_items = []
    for item in items:
        key = (item["title"], item["url"])
        if key not in seen:
            seen.add(key)
            unique_items.append(item)

    return {"source": MICRON_NEWS_URL, "items": unique_items[:10]}