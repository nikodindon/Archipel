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
