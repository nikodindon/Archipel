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
