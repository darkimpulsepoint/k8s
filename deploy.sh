#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

SERVICES=(auth-service user-service order-service payment-service api-gateway)

if ! minikube status > /dev/null 2>&1; then
    minikube start --cpus="${MINIKUBE_CPUS:-4}" --memory="${MINIKUBE_MEMORY:-8g}"
fi
minikube addons enable ingress

for service in "${SERVICES[@]}"; do
    echo "Building $service"
    minikube image build -t "$service:latest" "../$service"
done

./create-secrets.sh
kubectl apply -k .

for service in "${SERVICES[@]}"; do
    kubectl -n inno rollout restart deployment "$service"
done
for service in "${SERVICES[@]}"; do
    kubectl -n inno rollout status deployment "$service" --timeout=10m
done

echo "The system is available at http://$(minikube ip)/api"
