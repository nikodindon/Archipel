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
