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
