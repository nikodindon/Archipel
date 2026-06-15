# 🏝️ Archipel

> *Un réseau de nœuds IA autonomes, chacun spécialisé, qui collaborent pour produire une intelligence collective locale.*

**Archipel** est une infrastructure d'intelligence distribuée sur matériel modeste. Chaque machine de ton réseau Tailscale devient un nœud autonome avec une personnalité, une spécialité, et une mémoire propre. Ensemble, ils produisent des synthèses, des débats, et des briefings que aucun d'eux n'aurait pu construire seul.

Pas de cloud. Pas d'API payante. Juste tes machines, tes modèles, et une question fondamentale : **jusqu'où peut-on aller avec du matériel modeste et des modèles locaux ?**

---

## 🌐 Vision

La plupart des projets multi-agents font tourner tous les agents sur la même machine. Archipel fait quelque chose de différent : il distribue l'intelligence sur du vrai matériel géographiquement séparé, connecté via Tailscale.

La latence, les pannes, les différences de capacité entre les nœuds — ce ne sont pas des bugs. Ce sont des features. Un nœud qui tombe, le réseau s'adapte. Un nœud qui revient, il se resynchronise. Un nœud lent qui reçoit une tâche lourde, l'orchestrateur reroute.

Archipel fait converger tout ce que tu as déjà construit :
- **Nova-Atlas** devient le système de diffusion radio d'Archipel
- **Arena** devient le moteur de débat entre nœuds
- **YT-Insight** devient un ingesteur de contenu pour le Veilleur
- **Mnemo** devient la couche de compression mémorielle
- **NikoForge** devient l'outil de développement interne du réseau

---

## 🖥️ Infrastructure de référence

```
Machine A — Desktop (Ryzen 1600 AF + GTX 1650 Super 4GB + 32GB RAM)
  └── Rôle : Le Penseur — raisonnement profond, gros modèle GPU
  └── Modèle : Qwen3.6 35B-A3B IQ4_XS (inférence GPU)
  └── Port llama-server : 8080

Machine B — Nitro AN515 (i5-8300H + GTX 1050 4GB + 16GB RAM)
  └── Rôle : Le Veilleur — surveillance continue, ingestion de flux
  └── Modèle : Qwen3.6 35B-A3B IQ1_M (partiel GPU)
  └── Port llama-server : 8080

Machine C — Vivobook (Ryzen 5 5500U + 20GB RAM, CPU only)
  └── Rôle : Le Mémorialiste — archivage, indexation, mémoire longue
  └── Modèle : petit modèle CPU (3-7B), ex: Qwen2.5-Coder-7B Q4
  └── Port llama-server : 8080

Réseau : Tailscale mesh — déjà en place ✅
```

---

## 🗺️ Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                          ARCHIPEL NETWORK                           │
│                                                                     │
│  ┌───────────────────┐    ┌───────────────────┐    ┌─────────────┐ │
│  │   Le Penseur      │    │   Le Veilleur      │    │  Le Mémo-   │ │
│  │   (Desktop)       │    │   (Nitro)          │    │  rialiste   │ │
│  │                   │    │                   │    │  (Vivobook) │ │
│  │ Qwen3.6 35B GPU   │    │ Qwen3.6 35B GPU    │    │ Qwen2.5 7B  │ │
│  │                   │    │                   │    │  CPU only   │ │
│  │ - Raisonnement    │    │ - RSS / scraping   │    │ - Archivage │ │
│  │ - Synthèse        │    │ - YT-Insight       │    │ - Mémoire   │ │
│  │ - Débats (Arena)  │    │ - Détection        │    │ - Index     │ │
│  │ - Nova-Atlas      │    │   tendances        │    │ - Mnemo     │ │
│  └────────┬──────────┘    └────────┬──────────┘    └──────┬──────┘ │
│           │                        │                       │        │
│           └────────────────────────┴───────────────────────┘        │
│                                    │                                │
│                         ┌──────────▼──────────┐                    │
│                         │   ORCHESTRATEUR     │                    │
│                         │   (Desktop ou       │                    │
│                         │    machine dédiée)  │                    │
│                         │                     │                    │
│                         │  - Task routing     │                    │
│                         │  - Health checks    │                    │
│                         │  - Memory sync      │                    │
│                         │  - Workflow runner  │                    │
│                         └──────────┬──────────┘                    │
│                                    │                                │
│           ┌────────────────────────┼────────────────────────┐      │
│           ▼                        ▼                         ▼      │
│  ┌────────────────┐   ┌──────────────────────┐  ┌─────────────────┐│
│  │  Nova-Atlas    │   │  Shared Memory Store  │  │   Arena Debat   ││
│  │  Radio Engine  │   │  (JSON + SQLite)      │  │   Engine        ││
│  │  (Icecast)     │   │                       │  │                 ││
│  └────────────────┘   └──────────────────────┘  └─────────────────┘│
└─────────────────────────────────────────────────────────────────────┘
```

### Protocole de communication inter-nœuds

Chaque nœud expose une API HTTP minimale (FastAPI, ~50 lignes) :

```
POST /task        reçoit une tâche JSON, la traite avec le LLM local, renvoie le résultat
GET  /status      identité du nœud, charge CPU/GPU, modèle actif, tâche en cours
GET  /memory      expose les N dernières entrées de mémoire locale
POST /memory      permet à l'orchestrateur d'écrire dans la mémoire du nœud
GET  /health      ping simple
```

Structure d'une tâche :

```json
{
  "task_id": "uuid-v4",
  "type": "analyze | summarize | debate | archive | retrieve",
  "priority": 1,
  "payload": {
    "content": "...",
    "context": [...],
    "instructions": "..."
  },
  "timeout_s": 300,
  "callback_url": "http://orchestrateur:8090/results"
}
```

---

## 🧠 Les Nœuds en détail

### 🔵 Le Penseur (Desktop — GPU)

Le Penseur est le cerveau lourd du réseau. Il fait le travail qui demande le plus de raisonnement.

**Responsabilités :**
- Analyse en profondeur des articles ingérés par le Veilleur
- Génération du briefing quotidien (texte + voix via Nova-Atlas)
- Animateur des débats Arena (rôle Débatteur POUR / CONTRE selon le sujet)
- Synthèse multi-sources (cross-referencing plusieurs articles sur un même sujet)
- Réponse aux questions complexes posées par l'utilisateur

**Spécificités :**
- Modèle le plus puissant du réseau (35B+ avec GPU offload)
- Tâches longues acceptées (timeouts étendus)
- Ne tourne pas en continu — activé à la demande ou sur schedule
- Cache KV partageable avec llama-server

### 🟡 Le Veilleur (Nitro — GPU partiel)

Le Veilleur ne dort jamais. Il surveille le monde en continu.

**Responsabilités :**
- Polling RSS toutes les 15 minutes (sources configurable en YAML)
- Intégration YT-Insight : transcription + analyse légère de vidéos YouTube sélectionnées
- Détection de tendances : compare les flux actuels avec la mémoire des 7 derniers jours
- Signalement d'événements "breaking" (pic d'articles sur un même sujet)
- Pré-filtrage et scoring des articles avant de les passer au Penseur

**Spécificités :**
- Tourne en service continu (systemd / Docker)
- Modèle léger pour les tâches de filtrage, lourd pour l'analyse de contenu
- Produit un flux JSON d'articles enrichis → shared store

### 🟢 Le Mémorialiste (Vivobook — CPU only)

La bibliothèque vivante du réseau. Il se souvient de tout.

**Responsabilités :**
- Archive tout ce que le réseau produit : articles analysés, briefings, débats, synthèses
- Indexation sémantique légère (BM25 ou embeddings locaux)
- Réponses aux requêtes "qu'est-ce qu'on sait sur X ?"
- Compression mémorielle (Mnemo) : stocker l'intention plutôt que le contenu
- Détection de patterns longue durée : "ça fait 3 semaines que les articles sur l'IA mentionnent..."
- Diff temporel : compare ce qui se dit aujourd'hui vs il y a 2 semaines sur un sujet

**Spécificités :**
- CPU only → modèles légers (3-7B, Q4/Q5)
- Accès lecture/écriture à une base SQLite partagée (montée via réseau ou synced)
- Uptime maximal : c'est la mémoire du réseau, elle doit toujours être disponible

---

## 🔄 Workflows principaux

### Workflow 1 — Le Briefing Matinal

```
06:00 — Cron trigger (orchestrateur)
     │
     ▼
Veilleur : collecte articles des 8 dernières heures
  → filtre les doublons (hash)
  → score d'importance (modèle léger)
  → top 15 articles → shared store
     │
     ▼
Mémorialiste : enrichit chaque article avec contexte historique
  → "Ce sujet a déjà été couvert 4 fois cette semaine"
  → "Tendance détectée depuis J-3 : hausse des mentions de X"
     │
     ▼
Penseur : analyse profonde + rédaction du briefing
  → 5-8 minutes de texte structuré
  → hiérarchisation éditoriale (quoi est vraiment important ?)
  → questions ouvertes ("À surveiller : ...")
     │
     ▼
Nova-Atlas : conversion texte → voix → stream Icecast
  → briefing diffusé en radio locale
  → sauvegardé en MP3 + MD dans les archives
```

### Workflow 2 — Le Débat Autonome

```
Trigger : nouvel article polémique détecté par le Veilleur
  → score de "débattabilité" > seuil
     │
     ▼
Orchestrateur : prépare le sujet du débat
     │
     ▼
Penseur-A : prend position POUR (basé sur le corpus du Mémorialiste)
Penseur-B : prend position CONTRE (même nœud, deux contextes séparés)
     ↕
Arbitre (Mémorialiste ou modèle léger) : modère, score, verdict
     │
     ▼
Résultat : JSON de débat → Nova-Atlas → diffusion radio
  → archivé dans Mémorialiste
```

### Workflow 3 — La Mémoire Collective

```
Query utilisateur : "qu'est-ce que le réseau sait sur l'évolution des LLM open source ?"
     │
     ▼
Orchestrateur : distribue la question aux 3 nœuds
     │
     ├── Veilleur : articles récents (< 7 jours)
     ├── Penseur : synthèse et analyse
     └── Mémorialiste : historique long terme + tendances
     │
     ▼
Orchestrateur : merge des 3 réponses → synthèse finale
     │
     ▼
Réponse utilisateur : perspective multi-temporelle, multi-angle
```

### Workflow 4 — YT-Insight Automatisé

```
Veilleur : détecte une vidéo pertinente (canal suivi, keyword match)
     │
     ▼
Veilleur : transcription locale via faster-whisper
     │
     ▼
Penseur : analyse YT-Insight depth=extreme
     │
     ▼
Mémorialiste : archive l'analyse, maj de l'index
     │
     ▼
Nova-Atlas : extrait 3-5 phrases clés → bulletin radio "vidéo du jour"
```

---

## 💾 Couche mémoire

### Architecture mémoire distribuée

```
shared_memory/
├── articles/
│   └── YYYYMMDD/
│       └── {hash}.json          # Article enrichi (titre, source, résumé, analyse, tags)
│
├── briefings/
│   └── YYYYMMDD_morning.json    # Briefing quotidien structuré
│   └── YYYYMMDD_morning.mp3     # Audio Nova-Atlas
│
├── debates/
│   └── {topic_slug}_{date}.json # Sortie Arena complète
│
├── memory/
│   ├── penseur.json             # Mémoire locale du Penseur (derniers 100 items)
│   ├── veilleur.json            # Mémoire locale du Veilleur
│   └── memorialiste.sqlite      # Index long terme (BM25 + métadonnées)
│
├── seeds/
│   └── {topic}.dns              # Seeds Mnemo pour compression mémorielle
│
└── index/
    └── topics_graph.json        # Graphe de relations inter-sujets
```

### Format mémoire d'un nœud (`memory.json`)

```json
{
  "node_id": "penseur",
  "last_updated": "2026-06-10T14:32:00Z",
  "entries": [
    {
      "timestamp": "2026-06-10T14:30:00Z",
      "type": "analysis",
      "topic": "open source LLM",
      "summary": "Qwen3 dépasse GPT-4 sur plusieurs benchmarks...",
      "source_hash": "e6d5fef6...",
      "importance_score": 0.87,
      "tags": ["LLM", "open source", "benchmark", "Qwen"]
    }
  ],
  "topic_frequency": {
    "LLM": 47,
    "open source": 38,
    "IA locale": 29
  }
}
```

---

## 🛠️ Stack technique

| Composant | Technologie | Justification |
|---|---|---|
| Transport réseau | **Tailscale** | Déjà en place, mesh privé, zero-config |
| API nœuds | **FastAPI** | Léger, async, OpenAPI auto |
| Inférence LLM | **llama-server** (llama.cpp) | Compatible OpenAI API, GPU offload |
| Orchestrateur | **Python asyncio** | Simple, debuggable, pas de framework lourd |
| Mémoire courte | **JSON files** | Lisible, versionnable, pas de dep |
| Mémoire longue | **SQLite + BM25** | Zero infra, performant pour des millions d'articles |
| Embeddings | **nomic-embed-text** (local) | Qualité, gratuit, CPU-friendly |
| Radio | **Nova-Atlas + Icecast** | Déjà en prod sur ton setup |
| TTS | **edge-tts / Kokoro** | Déjà intégré dans Nova-Atlas |
| Scheduling | **APScheduler** (Python) | Simple, pas de Redis requis |
| Monitoring | **Prometheus + Grafana** (optionnel) | Visibilité sur charge GPU, latences |

---

## 📁 Structure du projet

```
archipel/
│
├── README.md
├── .env.example
├── config/
│   ├── nodes.yaml           # IPs Tailscale, ports, rôles des nœuds
│   ├── feeds.yaml           # Sources RSS, canaux YouTube, keywords
│   ├── workflows.yaml       # Définition des workflows et schedules
│   └── personas.yaml        # Personnalités des nœuds (pour Arena)
│
├── core/
│   ├── orchestrator.py      # Chef d'orchestre : routing, scheduling, merge
│   ├── task.py              # Modèle de tâche (dataclass + validation)
│   ├── node_client.py       # Client HTTP pour appeler les nœuds
│   ├── health_monitor.py    # Watchdog : détecte nœuds down, reroute
│   └── memory_sync.py       # Synchronisation des mémoires inter-nœuds
│
├── nodes/
│   ├── base_node.py         # Classe abstraite : API FastAPI + llama client
│   ├── penseur.py           # Nœud Penseur : analyse profonde, synthèse
│   ├── veilleur.py          # Nœud Veilleur : RSS, scraping, scoring
│   └── memorialiste.py      # Nœud Mémorialiste : archive, index, retrieve
│
├── workflows/
│   ├── briefing.py          # Workflow briefing matinal
│   ├── debate.py            # Workflow débat autonome (Arena)
│   ├── yt_insight.py        # Workflow ingestion YouTube
│   └── memory_query.py      # Workflow requête mémoire collective
│
├── memory/
│   ├── store.py             # Interface unifiée lecture/écriture mémoire
│   ├── indexer.py           # BM25 + embeddings sur les archives
│   ├── summarizer.py        # Compression adaptative (Mnemo)
│   └── graph.py             # Graphe de relations inter-sujets
│
├── integrations/
│   ├── nova_atlas.py        # Envoi des outputs vers Nova-Atlas radio
│   ├── arena.py             # Intégration Arena pour les débats
│   ├── yt_insight.py        # Wrapper YT-Insight
│   └── mnemo.py             # Compression DNS (Mnemo)
│
├── scripts/
│   ├── deploy_node.sh       # Déploie l'API nœud sur une machine cible
│   ├── test_network.py      # Vérifie la connectivité entre tous les nœuds
│   └── seed_memory.py       # Initialise la mémoire avec un corpus de base
│
├── data/
│   ├── shared/              # Mémoire partagée (synced via Tailscale drive)
│   └── local/               # Mémoire locale de chaque nœud (ne pas commiter)
│
└── tests/
    ├── test_orchestrator.py
    ├── test_node_api.py
    └── test_workflows.py
```

---

## 🗓️ Roadmap

### Phase 0 — Bootstrap (Semaine 1-2)
*Objectif : faire parler les 3 machines entre elles.*

- [ ] `base_node.py` : API FastAPI minimale (`/task`, `/status`, `/health`, `/memory`)
- [ ] `node_client.py` : client HTTP async pour appeler les nœuds depuis l'orchestrateur
- [ ] `test_network.py` : script qui ping les 3 nœuds et retourne leur statut
- [ ] `nodes.yaml` : inventaire des machines (IPs Tailscale, ports, rôles)
- [ ] Test du premier aller-retour : orchestrateur → Veilleur → réponse
- [ ] Documentation du protocole de tâche (JSON schema)

**Critère de succès :** `python test_network.py` retourne les statuts des 3 nœuds en < 2s.

### Phase 1 — Le Premier Workflow (Semaine 3-4)
*Objectif : le briefing matinal bout en bout.*

- [ ] `veilleur.py` : polling RSS basique (reprend la logique Nova-Atlas)
- [ ] `memorialiste.py` : archivage JSON + déduplication par hash
- [ ] `penseur.py` : analyse en profondeur (prompt Penseur, accès mémoire Mémorialiste)
- [ ] `briefing.py` : orchestration du workflow complet
- [ ] Intégration Nova-Atlas : le briefing généré est diffusé en radio
- [ ] Cron setup : trigger automatique à 06:00

**Critère de succès :** chaque matin à 06:00, un briefing audio tourne sur Nova-Atlas, généré automatiquement depuis les 3 nœuds.

### Phase 2 — La Mémoire (Semaine 5-6)
*Objectif : le réseau se souvient et compare.*

- [ ] `store.py` : interface unifiée read/write mémoire (JSON + SQLite)
- [ ] `indexer.py` : BM25 sur les archives (sqlite-fts5)
- [ ] `memory_query.py` : workflow "qu'est-ce qu'on sait sur X ?"
- [ ] Enrichissement du briefing avec contexte historique (Mémorialiste)
- [ ] Détection de tendances : alertes quand un topic monte en fréquence

**Critère de succès :** taper `archipel ask "évolution des LLM open source"` retourne une synthèse qui croise les 7 derniers jours.

### Phase 3 — Les Débats (Semaine 7-8)
*Objectif : Arena devient autonome dans le réseau.*

- [ ] `debate.py` : workflow qui prend un article et produit un débat Arena
- [ ] Scoring "débattabilité" dans le Veilleur (certains articles méritent un débat, pas tous)
- [ ] Intégration du JSON de débat dans Nova-Atlas (diffusion radio du débat)
- [ ] Archive des débats dans le Mémorialiste

**Critère de succès :** une fois par semaine, un débat Arena tourne automatiquement sur un sujet choisi par le Veilleur, et s'écoute en radio.

### Phase 4 — YT-Insight Automatisé (Semaine 9-10)
*Objectif : les vidéos rentrent dans la boucle.*

- [ ] `yt_insight.py` : wrapper qui surveille des canaux YouTube configurés
- [ ] Intégration faster-whisper sur le Veilleur (il a un GPU)
- [ ] Analyse depth=extreme par le Penseur
- [ ] "Vidéo du jour" : extrait audio pour la radio Nova-Atlas

**Critère de succès :** une vidéo d'une chaîne suivie est automatiquement transcrite, analysée et citée dans le briefing du lendemain.

### Phase 5 — Résilience et Monitoring (Semaine 11-12)
*Objectif : le réseau survit aux pannes.*

- [ ] `health_monitor.py` : watchdog qui détecte les nœuds down
- [ ] Routing de fallback : si le Penseur est down, déléguer au Veilleur
- [ ] `memory_sync.py` : synchronisation des mémoires quand un nœud revient
- [ ] Dashboard web léger : statut des nœuds, derniers workflows, métriques
- [ ] Alertes : notification Telegram si un nœud est down depuis > 30 min

**Critère de succès :** éteindre un nœud → le réseau continue de produire des briefings, avec un message "Le Penseur est indisponible, briefing allégé".

### Phase 6 — Extension à d'autres personnes (Mois 4+)
*Objectif : ouvrir le réseau à des amis.*

- [ ] Documentation "ajouter un nœud" (guide en 30 minutes)
- [ ] Système de personnalités configurables (le nœud d'un ami = ses propres intérêts)
- [ ] Mémoire fédérée : chaque nœud garde sa mémoire privée, partage des synthèses
- [ ] Interface web d'accueil : carte du réseau, qui est connecté, derniers outputs
- [ ] API publique interne (authentifiée) pour qu'un ami puisse interroger le réseau

---

## 💡 Idées et explorations futures

### Personnalités des nœuds
Chaque nœud peut avoir une "voix" et une sensibilité différente, configurée dans `personas.yaml`. Le Penseur peut être calibré sceptique, le Veilleur optimiste. Cela crée des tensions productives dans les débats et des perspectives complémentaires dans les synthèses.

### Compression mémorielle (Mnemo)
Intégrer le concept de Mnemo : au lieu de garder tous les articles en JSON, le Mémorialiste compresse les connaissances anciennes en seeds (prompt + hash) et reconstruit à la demande. Gain : la mémoire s'étend sans exploser en taille.

### Graph de connaissances vivant
`graph.py` maintient un graphe de relations entre sujets, entités, et événements. "Nvidia" → lié à "GPU" → lié à "LLM" → lié à "Qwen" → etc. Utilisable pour des questions de type "montre-moi ce que le réseau associe à Mistral".

### Mode "fédération amis"
Chaque participant du réseau apporte un nœud avec ses propres sources, centres d'intérêt, modèles. Le réseau produit des synthèses qui croisent des domaines que personne n'aurait combinés seul (géopolitique + IA locale + biologie = ?)

### Briefing vocal personnalisé
Via l'API mobile (Tailscale depuis son téléphone), demander un briefing "sur mesure" à 08h30 dans les transports. Le réseau compose à la volée en fonction de l'heure, de ce qui a changé depuis hier.

### Archéologie des prédictions
Le Mémorialiste maintient un registre des prédictions faites dans les analyses ("d'ici 6 mois, X..."). Un workflow hebdomadaire vérifie si les prédictions passées se sont réalisées.

### Mode autonome complet
Le réseau tourne 24/7 sans intervention humaine. Il produit du contenu, archive, et apprend. Tu peux passer une semaine sans y toucher et revenir à une bibliothèque enrichie de 7 briefings, 2-3 débats, et une douzaine de synthèses.

---

## ⚡ Démarrage rapide (MVP)

```bash
# Cloner sur toutes les machines
git clone https://github.com/nikodindon/archipel.git
cd archipel
pip install -r requirements.txt

# Configurer les nœuds
cp config/nodes.yaml.example config/nodes.yaml
# → éditer avec les IPs Tailscale de chaque machine

# Tester la connectivité
python scripts/test_network.py
# → Node A (Penseur)  : ✅  127ms
# → Node B (Veilleur) : ✅  43ms
# → Node C (Mémo)     : ✅  89ms

# Démarrer l'API sur chaque machine (à lancer sur chacune)
python -m nodes.penseur     # sur Desktop
python -m nodes.veilleur    # sur Nitro
python -m nodes.memorialiste # sur Vivobook

# Lancer le premier workflow depuis l'orchestrateur (Desktop)
python -m workflows.briefing --run-now
```

---

## 🔗 Projets intégrés

| Projet | Rôle dans Archipel |
|---|---|
| [Nova-Atlas](https://github.com/nikodindon/Nova-Atlas) | Diffusion radio des outputs (briefings, débats) |
| [Arena](https://github.com/nikodindon/Arena) | Moteur de débat entre nœuds |
| [YT-Insight](https://github.com/nikodindon/YT-Insight) | Ingestion et analyse de contenu vidéo |
| [Mnemo](https://github.com/nikodindon/mnemo) | Compression mémorielle longue durée |
| [NikoForge](https://github.com/nikodindon/NikoForge) | Développement interne du réseau |
| [MindClash](https://github.com/nikodindon/MindClash) | Évolution possible : MindClash comme frontend éditorial |

---

## 📜 Philosophie

Archipel ne résout pas un problème. Il pose une question :

> *Qu'est-ce qui émerge quand des machines modestes, connectées, dotées de personnalités différentes, travaillent ensemble sur le même flux d'information ?*

La réponse sera différente selon les jours, selon les sujets, selon les pannes et les reprises. C'est ça qui est intéressant. Pas la performance d'un seul modèle — mais la dynamique d'un collectif imparfait.

---

*Créé avec curiosité par [nikodindon](https://github.com/nikodindon) — 2026*

*"L'intelligence distribuée n'est pas la somme des intelligences individuelles. C'est quelque chose d'autre."*
