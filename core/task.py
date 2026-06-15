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
