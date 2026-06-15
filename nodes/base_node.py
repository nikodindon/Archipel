"""
Archipel — API FastAPI de base pour chaque nœud
Démarrer avec : uvicorn nodes.base_node:app --host 0.0.0.0 --port 8090
"""
import json
import httpx
import logging
from datetime import datetime
from pathlib import Path
from typing import Any, Optional
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

logger = logging.getLogger("archipel.node")

# Charger la config locale (chaque machine a son propre config/node_local.yaml)
NODE_ID = "base"
NODE_ROLE = "generic"
LLM_URL = "http://localhost:8080"
MEMORY_FILE = Path("data/local/memory.json")
MEMORY_FILE.parent.mkdir(parents=True, exist_ok=True)

app = FastAPI(title=f"Archipel Node — {NODE_ID}", version="0.1.0")


# ── Modèles Pydantic ──────────────────────────────────────────────────────────

class TaskRequest(BaseModel):
    task_id: str
    type: str
    payload: dict[str, Any]
    priority: int = 1
    timeout_s: int = 300
    callback_url: Optional[str] = None
    created_at: Optional[str] = None

class MemoryEntry(BaseModel):
    type: str
    topic: str
    summary: str
    tags: list[str] = []
    importance_score: float = 0.5
    source_hash: Optional[str] = None


# ── Mémoire locale ────────────────────────────────────────────────────────────

def load_memory() -> list:
    if MEMORY_FILE.exists():
        return json.loads(MEMORY_FILE.read_text())
    return []

def save_memory(entries: list):
    MEMORY_FILE.write_text(json.dumps(entries, ensure_ascii=False, indent=2))

def append_memory(entry: dict):
    entries = load_memory()
    entry["timestamp"] = datetime.utcnow().isoformat()
    entries.insert(0, entry)
    entries = entries[:500]           # Garder les 500 plus récents
    save_memory(entries)


# ── Routes ────────────────────────────────────────────────────────────────────

@app.get("/health")
async def health():
    return {"status": "ok", "node": NODE_ID, "timestamp": datetime.utcnow().isoformat()}

@app.get("/status")
async def status():
    return {
        "node_id": NODE_ID,
        "role": NODE_ROLE,
        "llm_url": LLM_URL,
        "memory_entries": len(load_memory()),
        "timestamp": datetime.utcnow().isoformat(),
    }

@app.get("/memory")
async def get_memory(limit: int = 20):
    entries = load_memory()
    return entries[:limit]

@app.post("/memory")
async def post_memory(entry: MemoryEntry):
    append_memory(entry.dict())
    return {"status": "ok", "message": "Entrée mémoire ajoutée"}

@app.post("/task")
async def post_task(task: TaskRequest):
    """Point d'entrée principal — déléguer à la logique du nœud."""
    logger.info(f"Tâche reçue: {task.type} [{task.task_id[:8]}]")

    if task.type == "ping":
        return {"task_id": task.task_id, "status": "ok", "result": "pong"}

    # Les nœuds spécialisés (penseur.py, veilleur.py, memorialiste.py)
    # surclassent cette méthode pour implémenter leur logique propre.
    raise HTTPException(status_code=501, detail=f"Type de tâche non implémenté: {task.type}")


async def call_llm(prompt: str, system: str = "", max_tokens: int = 2048, timeout: int = 300) -> str:
    """Appel llama-server local (OpenAI-compat)."""
    messages = []
    if system:
        messages.append({"role": "system", "content": system})
    messages.append({"role": "user", "content": prompt})

    payload = {
        "model": "local",
        "messages": messages,
        "max_tokens": max_tokens,
        "temperature": 0.7,
        "stream": False,
    }

    async with httpx.AsyncClient(timeout=timeout) as client:
        r = await client.post(f"{LLM_URL}/v1/chat/completions", json=payload)
        r.raise_for_status()
        data = r.json()
        return data["choices"][0]["message"]["content"]
