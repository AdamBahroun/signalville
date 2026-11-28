#!/usr/bin/env bash
# Mise en service en environnement de test (staging).
# Tire l'image DÉJÀ PUBLIÉE sur ghcr.io (jamais de build), puis contrôle la santé.
# Usage : scripts/deployer.sh vX.Y.Z
# Le retour arrière est le même appel avec la version précédente.
# Code de sortie : 0 si la version est en service et saine, 1 sinon.

set -u

cd "$(dirname "$0")/.." || exit 1

version="${1:-}"
# Un tag explicite est obligatoire : "latest" ou une valeur vide sont refusés
if ! [[ "$version" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Usage : scripts/deployer.sh vX.Y.Z (exemple : v1.0.0)"
  exit 1
fi

export VERSION="$version"
compose="docker compose -f compose.staging.yaml"

echo "Mise en service de $version"
$compose pull api || { echo "[ECHEC] image introuvable : $version n'est pas publiée"; exit 1; }
$compose up -d --no-build || { echo "[ECHEC] démarrage impossible"; exit 1; }
bash scripts/verifier.sh http://localhost:3001 || { echo "[ECHEC] $version ne répond pas sainement"; exit 1; }

echo "[OK] $version est en service sur http://localhost:3001"