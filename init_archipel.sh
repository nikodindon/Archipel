#!/bin/bash
# =============================================================================
#  ARCHIPEL — Script d'initialisation du projet
#  Usage : chmod +x init_archipel.sh && ./init_archipel.sh [chemin/cible]
# =============================================================================

set -e

TARGET="${1:-.}/archipel"
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}"
echo "  ███████████████████████████████████████"
echo "  █                                     █"
echo "  █   🏝️  ARCHIPEL — Bootstrap v1.0     █"
echo "  █                                     █"
echo "  █   Réseau IA distribué local         █"
echo "  █                                     █"
echo "  ███████████████████████████████████████"
echo -e "${NC}"

echo -e "${YELLOW}→ Initialisation dans : ${TARGET}${NC}"
echo ""

# =============================================================================
#  STRUCTURE DES DOSSIERS
# =============================================================================

mkdir -p "$TARGET"/{core,nodes,workflows,memory,integrations,scripts,tests}
mkdir -p "$TARGET"/config
mkdir -p "$TARGET"/data/{shared,local}
mkdir -p "$TARGET"/data/shared/{articles,briefings,debates,seeds,index}
mkdir -p "$TARGET"/data/shared/memory

echo -e "${GREEN}✓ Dossiers créés${NC}"

# =============================================================================
#  CONFIG — nodes.yaml
# =============================================================================

cat > "$TARGET/config/nodes.yaml" << 'EOF'
# =============================================================================
#  ARCHIPEL — Configuration des nœuds
#  Remplace les IPs par tes vraies adresses Tailscale
# =============================================================================

nodes:
  penseur:
    name: "Le Penseur"
    tailscale_ip: "100.x.x.x"       # ← IP Tailscale du Desktop
    port: 8090
    llm_port: 8080
    role: "deep_analysis"
    model: "Qwen3.6-35B-A3B-UD-IQ4_XS.gguf"
    gpu: true
    always_on: false
    description: "Raisonnement profond, synthèses, débats Arena"

  veilleur:
    name: "Le Veilleur"
    tailscale_ip: "100.x.x.x"       # ← IP Tailscale du Nitro
    port: 8090
    llm_port: 8080
    role: "monitoring"
    model: "Qwen3.6-35B-A3B-UD-IQ1_M.gguf"
    gpu: true
    always_on: true
    description: "Surveillance RSS, ingestion YouTube, scoring articles"

  memorialiste:
    name: "Le Mémorialiste"
    tailscale_ip: "100.x.x.x"       # ← IP Tailscale du Vivobook
    port: 8090
    llm_port: 8080
    role: "memory"
    model: "Qwen2.5-7B-Instruct-Q4_K_M.gguf"
    gpu: false
    always_on: true
    description: "Archivage, indexation, mémoire longue terme"

orchestrator:
  host: "0.0.0.0"
  port: 8091
  node: "penseur"                    # nœud qui héberge l'orchestrateur
EOF

echo -e "${GREEN}✓ config/nodes.yaml${NC}"

# =============================================================================
#  CONFIG — feeds.yaml
# =============================================================================

cat > "$TARGET/config/feeds.yaml" << 'EOF'
# =============================================================================
#  ARCHIPEL — Sources d'information
# =============================================================================

rss_feeds:
  tech:
    - name: "Hacker News"
      url: "https://news.ycombinator.com/rss"
      priority: high
    - name: "The Verge"
      url: "https://www.theverge.com/rss/index.xml"
      priority: medium
    - name: "Ars Technica"
      url: "https://feeds.arstechnica.com/arstechnica/index"
      priority: medium

  ai:
    - name: "AI News"
      url: "https://artificialintelligence-news.com/feed/"
      priority: high
    - name: "Hugging Face Blog"
      url: "https://huggingface.co/blog/feed.xml"
      priority: high

  general:
    - name: "Le Monde"
      url: "https://www.lemonde.fr/rss/une.xml"
      priority: medium
    - name: "Reuters"
      url: "https://feeds.reuters.com/reuters/topNews"
      priority: medium

youtube_channels:
  # IDs de chaînes YouTube à surveiller
  - id: "UCXuqSBlHAE6Xw-yeJA0Tunw"   # Linus Tech Tips (exemple)
    name: "Linus Tech Tips"
    keywords: ["AI", "GPU", "local LLM"]
    auto_transcribe: false

polling_interval_minutes: 15
max_articles_per_cycle: 50
min_importance_score: 0.3             # Score minimum pour passer au Penseur
EOF

echo -e "${GREEN}✓ config/feeds.yaml${NC}"

# =============================================================================
#  CONFIG — workflows.yaml
# =============================================================================

cat > "$TARGET/config/workflows.yaml" << 'EOF'
# =============================================================================
#  ARCHIPEL — Définition des workflows et schedules
# =============================================================================

workflows:
  morning_briefing:
    enabled: true
    schedule: "0 6 * * *"            # Tous les jours à 06:00
    nova_atlas: true                  # Diffuser sur Nova-Atlas
    save_audio: true

  evening_summary:
    enabled: false
    schedule: "0 19 * * *"
    nova_atlas: true

  auto_debate:
    enabled: true
    trigger: "high_controversy"       # Déclenché par le Veilleur si score > seuil
    controversy_threshold: 0.75
    min_articles_on_topic: 3
    nova_atlas: true

  memory_cleanup:
    enabled: true
    schedule: "0 2 * * 0"            # Dimanche à 02:00
    compress_older_than_days: 30      # Compresser les entrées > 30 jours (Mnemo)

  health_check:
    enabled: true
    interval_seconds: 120
    alert_after_failures: 3
EOF

echo -e "${GREEN}✓ config/workflows.yaml${NC}"

# =============================================================================
#  CONFIG — personas.yaml
# =============================================================================

cat > "$TARGET/config/personas.yaml" << 'EOF'
# =============================================================================
#  ARCHIPEL — Personnalités des nœuds
#  Ces prompts système définissent la "voix" de chaque nœud
# =============================================================================

personas:
  penseur:
    tone: "analytique, sceptique bienveillant, cherche les nuances"
    style: "pose des questions ouvertes, relie les événements entre eux"
    bias: "privilégie la complexité sur la simplification"
    debate_role: "joue l'avocat du diable, remet en question les consensus"

  veilleur:
    tone: "factuel, synthétique, alerte sur les tendances"
    style: "bullets, chiffres, titres accrocheurs"
    bias: "priorité à l'actualité récente et aux signaux faibles"
    keywords_boost: []                # Ajoute tes mots-clés d'intérêt ici

  memorialiste:
    tone: "historien, comparatiste, contextualise"
    style: "relie le présent au passé, détecte les patterns"
    bias: "méfiant des modes, cherche les tendances de fond"
    memory_depth_days: 90

# Ton profil utilisateur (pour personnaliser les outputs)
user:
  name: "Niko"
  interests:
    - "IA locale"
    - "hardware modeste"
    - "self-hosting"
    - "metal"
    - "open source"
  timezone: "Europe/Paris"
  language: "fr"
EOF

echo -e "${GREEN}✓ config/personas.yaml${NC}"

# =============================================================================
#  CORE — task.py
# =============================================================================

cat > "$TARGET/core/task.py" << 'EOF'
"""
Archipel — Modèle de tâche inter-nœuds
"""
import uuid
from dataclasses import dataclass, field
from typing import Any, Optional
from datetime import datetime


TASK_TYPES = {
    "analyze",      # Analyse en profondeur (Penseur)
    "summarize",    # Résumé rapide (n'importe quel nœud)
    "debate",       # Lancer un débat Arena (Penseur)
    "archive",      # Archiver un document (Mémorialiste)
    "retrieve",     # Chercher dans la mémoire (Mémorialiste)
    "monitor",      # Surveiller des flux (Veilleur)
    "score",        # Scorer un article (Veilleur)
    "ping",         # Health check
}


@dataclass
class Task:
    type: str
    payload: dict[str, Any]
    task_id: str = field(default_factory=lambda: str(uuid.uuid4()))
    priority: int = 1                    # 1 = normal, 2 = high, 3 = urgent
    timeout_s: int = 300
    callback_url: Optional[str] = None
    created_at: str = field(default_factory=lambda: datetime.utcnow().isoformat())

    def to_dict(self) -> dict:
        return {
            "task_id": self.task_id,
            "type": self.type,
            "payload": self.payload,
            "priority": self.priority,
            "timeout_s": self.timeout_s,
            "callback_url": self.callback_url,
            "created_at": self.created_at,
        }

    @classmethod
    def from_dict(cls, d: dict) -> "Task":
        return cls(
            task_id=d.get("task_id", str(uuid.uuid4())),
            type=d["type"],
            payload=d["payload"],
            priority=d.get("priority", 1),
            timeout_s=d.get("timeout_s", 300),
            callback_url=d.get("callback_url"),
            created_at=d.get("created_at", datetime.utcnow().isoformat()),
        )
EOF

echo -e "${GREEN}✓ core/task.py${NC}"

# =============================================================================
#  CORE — node_client.py
# =============================================================================

cat > "$TARGET/core/node_client.py" << 'EOF'
"""
Archipel — Client HTTP pour appeler les nœuds distants
"""
import asyncio
import aiohttp
import json
from typing import Optional
from core.task import Task


class NodeClient:
    """Client async pour un nœud Archipel."""

    def __init__(self, node_id: str, host: str, port: int, timeout: int = 30):
        self.node_id = node_id
        self.base_url = f"http://{host}:{port}"
        self.timeout = aiohttp.ClientTimeout(total=timeout)

    async def health(self) -> dict:
        async with aiohttp.ClientSession(timeout=self.timeout) as session:
            async with session.get(f"{self.base_url}/health") as r:
                return await r.json()

    async def status(self) -> dict:
        async with aiohttp.ClientSession(timeout=self.timeout) as session:
            async with session.get(f"{self.base_url}/status") as r:
                return await r.json()

    async def send_task(self, task: Task) -> dict:
        async with aiohttp.ClientSession(timeout=aiohttp.ClientTimeout(total=task.timeout_s + 10)) as session:
            async with session.post(
                f"{self.base_url}/task",
                json=task.to_dict(),
                headers={"Content-Type": "application/json"},
            ) as r:
                return await r.json()

    async def get_memory(self, limit: int = 20) -> list:
        async with aiohttp.ClientSession(timeout=self.timeout) as session:
            async with session.get(f"{self.base_url}/memory?limit={limit}") as r:
                return await r.json()

    async def write_memory(self, entry: dict) -> dict:
        async with aiohttp.ClientSession(timeout=self.timeout) as session:
            async with session.post(
                f"{self.base_url}/memory",
                json=entry,
            ) as r:
                return await r.json()

    async def is_alive(self) -> bool:
        try:
            await self.health()
            return True
        except Exception:
            return False
EOF

echo -e "${GREEN}✓ core/node_client.py${NC}"

# =============================================================================
#  CORE — health_monitor.py
# =============================================================================

cat > "$TARGET/core/health_monitor.py" << 'EOF'
"""
Archipel — Watchdog : surveille les nœuds, détecte les pannes, reroute
"""
import asyncio
import logging
from datetime import datetime
from core.node_client import NodeClient

logger = logging.getLogger("archipel.health")


class HealthMonitor:
    def __init__(self, nodes: dict[str, NodeClient], check_interval: int = 120, alert_after: int = 3):
        self.nodes = nodes
        self.check_interval = check_interval
        self.alert_after = alert_after
        self._failures: dict[str, int] = {n: 0 for n in nodes}
        self._status: dict[str, bool] = {n: True for n in nodes}

    async def check_all(self) -> dict[str, bool]:
        results = {}
        for name, client in self.nodes.items():
            alive = await client.is_alive()
            results[name] = alive
            if not alive:
                self._failures[name] += 1
                if self._failures[name] >= self.alert_after:
                    logger.warning(f"⚠️  Nœud {name} DOWN depuis {self._failures[name]} checks")
            else:
                if self._failures[name] > 0:
                    logger.info(f"✅ Nœud {name} de retour en ligne")
                self._failures[name] = 0
            self._status[name] = alive
        return results

    def get_available_nodes(self) -> list[str]:
        return [name for name, alive in self._status.items() if alive]

    def is_available(self, node_name: str) -> bool:
        return self._status.get(node_name, False)

    async def run_forever(self):
        logger.info(f"Health monitor démarré (interval: {self.check_interval}s)")
        while True:
            statuses = await self.check_all()
            alive = [n for n, s in statuses.items() if s]
            dead = [n for n, s in statuses.items() if not s]
            logger.debug(f"Nœuds OK: {alive} | Down: {dead}")
            await asyncio.sleep(self.check_interval)
EOF

echo -e "${GREEN}✓ core/health_monitor.py${NC}"

# =============================================================================
#  NODES — base_node.py
# =============================================================================

cat > "$TARGET/nodes/base_node.py" << 'EOF'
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
EOF

echo -e "${GREEN}✓ nodes/base_node.py${NC}"

# =============================================================================
#  NODES — penseur.py (stub)
# =============================================================================

cat > "$TARGET/nodes/penseur.py" << 'EOF'
"""
Archipel — Le Penseur
Raisonnement profond, synthèses, débats Arena.
Démarrer avec : uvicorn nodes.penseur:app --host 0.0.0.0 --port 8090
"""
from nodes.base_node import app, TaskRequest, call_llm, append_memory
from fastapi import HTTPException
import logging

logger = logging.getLogger("archipel.penseur")

NODE_ID = "penseur"
NODE_ROLE = "deep_analysis"

SYSTEM_PENSEUR = """Tu es Le Penseur, le nœud d'analyse profonde du réseau Archipel.
Tu analyses en profondeur, tu cherches les nuances, tu relies les événements entre eux.
Tu poses des questions ouvertes. Tu es sceptique bienveillant.
Tu réponds toujours en français, de façon structurée."""


@app.post("/task")
async def post_task(task: TaskRequest):
    logger.info(f"Penseur — tâche: {task.type} [{task.task_id[:8]}]")

    if task.type == "ping":
        return {"task_id": task.task_id, "status": "ok", "result": "pong — Le Penseur actif"}

    if task.type == "analyze":
        content = task.payload.get("content", "")
        context = task.payload.get("context", "")
        prompt = f"""Analyse en profondeur le contenu suivant.

Contexte mémoriel fourni par le Mémorialiste :
{context if context else "Aucun contexte historique disponible."}

Contenu à analyser :
{content}

Produis une analyse structurée : points clés, implications, questions ouvertes, importance."""

        result = await call_llm(prompt, system=SYSTEM_PENSEUR, max_tokens=2048, timeout=task.timeout_s)
        append_memory({
            "type": "analysis",
            "topic": task.payload.get("topic", "inconnu"),
            "summary": result[:300],
            "tags": task.payload.get("tags", []),
            "importance_score": 0.8,
        })
        return {"task_id": task.task_id, "status": "ok", "result": result}

    if task.type == "summarize":
        content = task.payload.get("content", "")
        prompt = f"Résume ce contenu en 3-5 phrases clés :\n\n{content}"
        result = await call_llm(prompt, system=SYSTEM_PENSEUR, max_tokens=512, timeout=task.timeout_s)
        return {"task_id": task.task_id, "status": "ok", "result": result}

    raise HTTPException(status_code=501, detail=f"Type de tâche non géré par Le Penseur: {task.type}")
EOF

echo -e "${GREEN}✓ nodes/penseur.py${NC}"

# =============================================================================
#  NODES — veilleur.py (stub)
# =============================================================================

cat > "$TARGET/nodes/veilleur.py" << 'EOF'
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
EOF

echo -e "${GREEN}✓ nodes/veilleur.py${NC}"

# =============================================================================
#  NODES — memorialiste.py (stub)
# =============================================================================

cat > "$TARGET/nodes/memorialiste.py" << 'EOF'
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
EOF

echo -e "${GREEN}✓ nodes/memorialiste.py${NC}"

# =============================================================================
#  WORKFLOWS — briefing.py (stub)
# =============================================================================

cat > "$TARGET/workflows/briefing.py" << 'EOF'
"""
Archipel — Workflow : Briefing Matinal
Orchestre Veilleur → Mémorialiste → Penseur → Nova-Atlas
"""
import asyncio
import json
import logging
from datetime import datetime
from pathlib import Path

logger = logging.getLogger("archipel.briefing")


async def run_briefing(clients: dict, feeds: list[str], save_path: Path = None) -> dict:
    """
    Exécute le workflow de briefing matinal complet.
    clients = {"penseur": NodeClient, "veilleur": NodeClient, "memorialiste": NodeClient}
    """
    logger.info("=== Briefing matinal — début ===")
    results = {}

    # ── Étape 1 : collecte RSS via le Veilleur ──────────────────────────────
    from core.task import Task
    logger.info("Étape 1/4 — Collecte RSS (Veilleur)")
    task_monitor = Task(type="monitor", payload={"feeds": feeds}, timeout_s=120)
    response = await clients["veilleur"].send_task(task_monitor)
    articles = response.get("result", [])
    logger.info(f"  → {len(articles)} articles collectés")

    # ── Étape 2 : contexte historique via le Mémorialiste ───────────────────
    logger.info("Étape 2/4 — Contexte historique (Mémorialiste)")
    topics = list({a.get("title", "")[:50] for a in articles[:5]})
    context_tasks = [
        Task(type="retrieve", payload={"query": t, "limit": 3}, timeout_s=60)
        for t in topics
    ]
    contexts = []
    for ct in context_tasks:
        r = await clients["memorialiste"].send_task(ct)
        synthesis = r.get("result", {}).get("synthesis", "")
        if synthesis:
            contexts.append(synthesis)

    # ── Étape 3 : analyse profonde via le Penseur ───────────────────────────
    logger.info("Étape 3/4 — Analyse et rédaction (Penseur)")
    articles_text = "\n\n".join([
        f"**{a['title']}** ({a['source']})\n{a['summary']}"
        for a in articles[:15]
    ])
    context_text = "\n\n".join(contexts)

    briefing_prompt = f"""Tu rédiges le briefing matinal du réseau Archipel pour le {datetime.now().strftime('%d/%m/%Y')}.

Contexte historique du Mémorialiste :
{context_text if context_text else "Premier briefing — pas encore de mémoire longue."}

Articles collectés par le Veilleur :
{articles_text}

Rédige un briefing structuré :
1. Faits marquants (3-5 items)
2. Tendances à surveiller
3. Analyse en profondeur (1 sujet)
4. Questions ouvertes
5. Verdict : importance globale de cette session (haute / moyenne / faible)"""

    task_analyze = Task(type="analyze", payload={"content": briefing_prompt, "context": context_text, "topic": "briefing"}, timeout_s=600)
    response_analyze = await clients["penseur"].send_task(task_analyze)
    briefing_text = response_analyze.get("result", "Erreur lors de la génération du briefing.")

    results = {
        "date": datetime.now().isoformat(),
        "articles_count": len(articles),
        "briefing": briefing_text,
        "sources": list({a["source"] for a in articles}),
    }

    # ── Étape 4 : sauvegarde ────────────────────────────────────────────────
    if save_path:
        save_path.parent.mkdir(parents=True, exist_ok=True)
        save_path.write_text(json.dumps(results, ensure_ascii=False, indent=2))
        logger.info(f"Briefing sauvegardé : {save_path}")

    logger.info("=== Briefing matinal — terminé ===")
    return results


if __name__ == "__main__":
    # Test standalone (sans orchestrateur)
    import yaml
    from core.node_client import NodeClient

    config = yaml.safe_load(open("config/nodes.yaml"))
    feeds_config = yaml.safe_load(open("config/feeds.yaml"))

    clients = {
        name: NodeClient(name, node["tailscale_ip"], node["port"])
        for name, node in config["nodes"].items()
    }

    feeds = [f["url"] for cat in feeds_config["rss_feeds"].values() for f in cat]
    save_path = Path(f"data/shared/briefings/{datetime.now().strftime('%Y%m%d')}_morning.json")

    asyncio.run(run_briefing(clients, feeds, save_path))
EOF

echo -e "${GREEN}✓ workflows/briefing.py${NC}"

# =============================================================================
#  SCRIPTS — test_network.py
# =============================================================================

cat > "$TARGET/scripts/test_network.py" << 'EOF'
#!/usr/bin/env python3
"""
Archipel — Test de connectivité inter-nœuds
Usage : python scripts/test_network.py
"""
import asyncio
import sys
import yaml
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))
from core.node_client import NodeClient

GREEN = "\033[0;32m"
RED = "\033[0;31m"
YELLOW = "\033[1;33m"
NC = "\033[0m"


async def test_all():
    config = yaml.safe_load(open("config/nodes.yaml"))
    nodes = config["nodes"]

    print(f"\n{'='*50}")
    print("  ARCHIPEL — Test de connectivité réseau")
    print(f"{'='*50}\n")

    all_ok = True
    for name, node in nodes.items():
        client = NodeClient(name, node["tailscale_ip"], node["port"], timeout=5)
        try:
            health = await client.health()
            status = await client.status()
            mem = await client.get_memory(limit=1)
            print(f"{GREEN}✅ {name.upper()} ({node['tailscale_ip']}:{node['port']}){NC}")
            print(f"   Rôle    : {node['role']}")
            print(f"   Modèle  : {node['model']}")
            print(f"   Mémoire : {status.get('memory_entries', '?')} entrées")
        except Exception as e:
            print(f"{RED}❌ {name.upper()} ({node['tailscale_ip']}:{node['port']}){NC}")
            print(f"   Erreur  : {e}")
            all_ok = False
        print()

    if all_ok:
        print(f"{GREEN}🏝️  Tous les nœuds sont en ligne. Archipel est opérationnel.{NC}\n")
    else:
        print(f"{YELLOW}⚠️  Certains nœuds sont inaccessibles. Vérifier les IPs Tailscale et que l'API est démarrée.{NC}\n")
    return all_ok


if __name__ == "__main__":
    ok = asyncio.run(test_all())
    sys.exit(0 if ok else 1)
EOF

chmod +x "$TARGET/scripts/test_network.py"
echo -e "${GREEN}✓ scripts/test_network.py${NC}"

# =============================================================================
#  SCRIPTS — deploy_node.sh
# =============================================================================

cat > "$TARGET/scripts/deploy_node.sh" << 'EOF'
#!/bin/bash
# Archipel — Déploie l'API nœud sur une machine distante via SSH
# Usage : ./scripts/deploy_node.sh <user@ip-tailscale> <penseur|veilleur|memorialiste>
# Exemple : ./scripts/deploy_node.sh niko@100.x.x.x veilleur

set -e
TARGET_HOST="$1"
NODE_TYPE="$2"

if [ -z "$TARGET_HOST" ] || [ -z "$NODE_TYPE" ]; then
  echo "Usage: $0 <user@ip> <penseur|veilleur|memorialiste>"
  exit 1
fi

echo "→ Déploiement du nœud '$NODE_TYPE' sur $TARGET_HOST"

# Copier le projet
rsync -avz --exclude='data/' --exclude='.git/' --exclude='__pycache__/' \
  . "$TARGET_HOST:~/archipel/"

# Installer les dépendances et démarrer
ssh "$TARGET_HOST" << ENDSSH
  cd ~/archipel
  pip install -r requirements.txt --quiet
  pkill -f "uvicorn nodes.$NODE_TYPE" 2>/dev/null || true
  nohup uvicorn nodes.$NODE_TYPE:app --host 0.0.0.0 --port 8090 \
    --log-level info > logs/node_$NODE_TYPE.log 2>&1 &
  echo "Nœud $NODE_TYPE démarré (PID: $!)"
ENDSSH

echo "✅ Nœud $NODE_TYPE déployé sur $TARGET_HOST"
EOF

chmod +x "$TARGET/scripts/deploy_node.sh"
echo -e "${GREEN}✓ scripts/deploy_node.sh${NC}"

# =============================================================================
#  FICHIERS RACINE
# =============================================================================

cat > "$TARGET/requirements.txt" << 'EOF'
# Archipel — Dépendances Python
fastapi>=0.110.0
uvicorn[standard]>=0.29.0
aiohttp>=3.9.0
httpx>=0.27.0
feedparser>=6.0.0
pyyaml>=6.0.1
pydantic>=2.0.0
python-dotenv>=1.0.0
# Optionnel — pour le monitoring
prometheus-client>=0.20.0
# Optionnel — embeddings locaux
# sentence-transformers>=3.0.0
EOF

echo -e "${GREEN}✓ requirements.txt${NC}"

cat > "$TARGET/.env.example" << 'EOF'
# Archipel — Variables d'environnement
# Copier en .env et remplir

# Nœud courant (à définir sur chaque machine)
NODE_ID=penseur

# URL llama-server local
LLM_URL=http://localhost:8080

# Clé secrète inter-nœuds (optionnel, pour auth future)
ARCHIPEL_SECRET=changeme

# Nova-Atlas (si intégré)
NOVA_ATLAS_URL=http://localhost:8085
EOF

cat > "$TARGET/.gitignore" << 'EOF'
# Python
__pycache__/
*.pyc
*.pyo
.venv/
venv/
*.egg-info/

# Données locales (ne jamais commiter)
data/local/
data/shared/
.env

# Logs
logs/
*.log

# IDE
.vscode/
.idea/
EOF

# Fichiers __init__.py
for dir in core nodes workflows memory integrations; do
  touch "$TARGET/$dir/__init__.py"
done

# Fichiers stubs vides
for f in \
  "core/orchestrator.py" \
  "core/memory_sync.py" \
  "workflows/debate.py" \
  "workflows/yt_insight.py" \
  "workflows/memory_query.py" \
  "memory/store.py" \
  "memory/indexer.py" \
  "memory/summarizer.py" \
  "memory/graph.py" \
  "integrations/nova_atlas.py" \
  "integrations/arena.py" \
  "integrations/yt_insight.py" \
  "integrations/mnemo.py" \
  "tests/__init__.py" \
  "tests/test_node_api.py" \
  "tests/test_orchestrator.py"; do
  echo '"""Archipel — TODO"""' > "$TARGET/$f"
done

mkdir -p "$TARGET/logs"
touch "$TARGET/logs/.gitkeep"

echo -e "${GREEN}✓ Fichiers racine et stubs${NC}"

# =============================================================================
#  GIT
# =============================================================================

cd "$TARGET"
git init -q
git add .
git commit -q -m "🏝️ Archipel — initialisation du projet" 2>/dev/null || \
  echo -e "  ${YELLOW}(git commit ignoré — configure git user.name/email pour l'activer)${NC}"
cd - > /dev/null

echo ""
echo -e "${GREEN}════════════════════════════════════════════${NC}"
echo -e "${GREEN}  🏝️  Archipel initialisé avec succès !     ${NC}"
echo -e "${GREEN}════════════════════════════════════════════${NC}"
echo ""
echo -e "  Projet créé dans : ${YELLOW}${TARGET}${NC}"
echo ""
echo -e "  Prochaines étapes :"
echo -e "  ${BLUE}1.${NC} Éditer ${YELLOW}config/nodes.yaml${NC} avec tes IPs Tailscale"
echo -e "  ${BLUE}2.${NC} Lancer llama-server sur chaque machine"
echo -e "  ${BLUE}3.${NC} Démarrer chaque nœud :"
echo -e "     ${YELLOW}uvicorn nodes.penseur:app --host 0.0.0.0 --port 8090${NC}"
echo -e "     ${YELLOW}uvicorn nodes.veilleur:app --host 0.0.0.0 --port 8090${NC}"
echo -e "     ${YELLOW}uvicorn nodes.memorialiste:app --host 0.0.0.0 --port 8090${NC}"
echo -e "  ${BLUE}4.${NC} Tester depuis l'orchestrateur :"
echo -e "     ${YELLOW}python scripts/test_network.py${NC}"
echo ""
