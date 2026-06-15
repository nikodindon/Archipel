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
