"""
Archipel — Le Mémorialiste
Archivage, indexation, mémoire longue terme.
Démarrer avec : uvicorn nodes.memorialiste:app --host 0.0.0.0 --port 8090
"""
import json
import sqlite3
from pathlib import Path
from datetime import datetime
from nodes.base_node import app, TaskRequest, call_llm, append_memory
from fastapi import HTTPException
import logging

logger = logging.getLogger("archipel.memorialiste")

NODE_ID = "memorialiste"
NODE_ROLE = "memory"

DB_PATH = Path("data/local/archive.sqlite")
DB_PATH.parent.mkdir(parents=True, exist_ok=True)

SYSTEM_MEMO = """Tu es Le Mémorialiste, le nœud de mémoire longue du réseau Archipel.
Tu contextualises avec l'histoire, tu détectes les patterns, tu relies le présent au passé.
Tu réponds toujours en français, de façon structurée."""


def get_db():
    conn = sqlite3.connect(DB_PATH)
    conn.execute("""CREATE TABLE IF NOT EXISTS articles (
        hash TEXT PRIMARY KEY,
        title TEXT,
        source TEXT,
        tags TEXT,
        summary TEXT,
        analysis TEXT,
        importance REAL,
        created_at TEXT
    )""")
    conn.execute("CREATE VIRTUAL TABLE IF NOT EXISTS articles_fts USING fts5(title, summary, analysis)")
    conn.commit()
    return conn


@app.post("/task")
async def post_task(task: TaskRequest):
    logger.info(f"Mémorialiste — tâche: {task.type} [{task.task_id[:8]}]")

    if task.type == "ping":
        return {"task_id": task.task_id, "status": "ok", "result": "pong — Le Mémorialiste se souvient"}

    if task.type == "archive":
        doc = task.payload.get("document", {})
        conn = get_db()
        try:
            conn.execute(
                "INSERT OR REPLACE INTO articles VALUES (?,?,?,?,?,?,?,?)",
                (doc.get("hash", ""), doc.get("title", ""), doc.get("source", ""),
                 json.dumps(doc.get("tags", [])), doc.get("summary", ""),
                 doc.get("analysis", ""), doc.get("importance", 0.5),
                 datetime.utcnow().isoformat())
            )
            conn.commit()
        finally:
            conn.close()
        append_memory({"type": "archive", "topic": doc.get("title", ""), "summary": doc.get("summary", "")[:200], "tags": doc.get("tags", [])})
        return {"task_id": task.task_id, "status": "ok", "result": "Archivé"}

    if task.type == "retrieve":
        query = task.payload.get("query", "")
        limit = task.payload.get("limit", 5)
        conn = get_db()
        try:
            rows = conn.execute(
                "SELECT title, source, summary, tags, created_at FROM articles WHERE summary LIKE ? OR title LIKE ? ORDER BY importance DESC LIMIT ?",
                (f"%{query}%", f"%{query}%", limit)
            ).fetchall()
        finally:
            conn.close()
        results = [{"title": r[0], "source": r[1], "summary": r[2], "tags": json.loads(r[3]), "date": r[4]} for r in rows]

        if results:
            context_prompt = f"""En te basant sur ces archives, fournis le contexte historique pour la requête : "{query}"

Archives disponibles :
{json.dumps(results, ensure_ascii=False, indent=2)}

Synthétise en 3-5 phrases les patterns et tendances observés."""
            context = await call_llm(context_prompt, system=SYSTEM_MEMO, max_tokens=512, timeout=120)
            return {"task_id": task.task_id, "status": "ok", "result": {"raw": results, "synthesis": context}}

        return {"task_id": task.task_id, "status": "ok", "result": {"raw": [], "synthesis": "Aucune archive trouvée pour cette requête."}}

    raise HTTPException(status_code=501, detail=f"Type de tâche non géré par Le Mémorialiste: {task.type}")
