"""
Archipel — Le Veilleur
Surveillance RSS, ingestion YouTube, scoring d'importance.
Démarrer avec : uvicorn nodes.veilleur:app --host 0.0.0.0 --port 8090
"""
import hashlib
import feedparser
from datetime import datetime
from nodes.base_node import app, TaskRequest, call_llm, append_memory
from fastapi import HTTPException
import logging

logger = logging.getLogger("archipel.veilleur")

NODE_ID = "veilleur"
NODE_ROLE = "monitoring"

SYSTEM_VEILLEUR = """Tu es Le Veilleur, le nœud de surveillance du réseau Archipel.
Tu es factuel, synthétique, et tu alertes sur les tendances.
Tu réponds toujours en français, de façon concise et structurée."""


def article_hash(title: str, url: str) -> str:
    return hashlib.md5(f"{title}{url}".encode()).hexdigest()


async def fetch_feed(url: str) -> list[dict]:
    """Récupère et parse un flux RSS."""
    feed = feedparser.parse(url)
    articles = []
    for entry in feed.entries[:10]:
        articles.append({
            "title": entry.get("title", ""),
            "url": entry.get("link", ""),
            "summary": entry.get("summary", "")[:500],
            "published": entry.get("published", ""),
            "source": feed.feed.get("title", url),
            "hash": article_hash(entry.get("title", ""), entry.get("link", "")),
        })
    return articles


@app.post("/task")
async def post_task(task: TaskRequest):
    logger.info(f"Veilleur — tâche: {task.type} [{task.task_id[:8]}]")

    if task.type == "ping":
        return {"task_id": task.task_id, "status": "ok", "result": "pong — Le Veilleur surveille"}

    if task.type == "monitor":
        feeds = task.payload.get("feeds", [])
        all_articles = []
        for feed_url in feeds:
            try:
                articles = await fetch_feed(feed_url)
                all_articles.extend(articles)
                logger.info(f"  RSS: {len(articles)} articles depuis {feed_url}")
            except Exception as e:
                logger.warning(f"  Erreur RSS {feed_url}: {e}")
        return {"task_id": task.task_id, "status": "ok", "result": all_articles, "count": len(all_articles)}

    if task.type == "score":
        article = task.payload.get("article", {})
        prompt = f"""Évalue l'importance de cet article sur une échelle de 0.0 à 1.0.
Retourne uniquement un JSON : {{"score": 0.X, "reason": "...", "tags": [...]}}

Article: {article.get('title', '')}
Résumé: {article.get('summary', '')}"""
        result = await call_llm(prompt, system=SYSTEM_VEILLEUR, max_tokens=200, timeout=60)
        return {"task_id": task.task_id, "status": "ok", "result": result}

    raise HTTPException(status_code=501, detail=f"Type de tâche non géré par Le Veilleur: {task.type}")
