#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

if [ -f .env ]; then
    set -a
    . ./.env
    set +a
fi

: "${ADMIN_PASSWORD:?ADMIN_PASSWORD must be set (in the environment or in k8s/.env)}"

if [ ! -f jwt-private-key.pem ]; then
    openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out jwt-private-key.pem 2>/dev/null
fi

kubectl create namespace inno --dry-run=client -o yaml | kubectl apply -f -
kubectl -n inno create secret generic inno-secrets \
    --from-literal=DB_USERNAME="${DB_USERNAME:-postgres}" \
    --from-literal=DB_PASSWORD="${DB_PASSWORD:-postgres}" \
    --from-literal=MONGO_USERNAME="${MONGO_USERNAME:-mongo}" \
    --from-literal=MONGO_PASSWORD="${MONGO_PASSWORD:-mongo}" \
    --from-literal=ADMIN_LOGIN="${ADMIN_LOGIN:-admin}" \
    --from-literal=ADMIN_PASSWORD="$ADMIN_PASSWORD" \
    --from-file=JWT_PRIVATE_KEY=jwt-private-key.pem \
    --dry-run=client -o yaml | kubectl apply -f -
