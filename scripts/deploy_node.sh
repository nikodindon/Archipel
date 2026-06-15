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
