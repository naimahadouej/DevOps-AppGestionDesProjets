#!/usr/bin/env bash
# Deploiement complet sur Minikube. Lancer depuis la racine : bash deploy-k8s.sh
set -euo pipefail
export MSYS_NO_PATHCONV=1
for c in docker kubectl minikube; do
  command -v "$c" >/dev/null || { echo "$c introuvable : installez-le puis relancez."; exit 1; }
done
[ -f k8s-app/mysql/secret.yaml ] || {
  read -rsp "Mot de passe root MySQL a utiliser : " PW; echo
  sed "s|change-me|\"$PW\"|" k8s-app/mysql/secret.yaml.example > k8s-app/mysql/secret.yaml
}
minikube start --driver=docker --cpus=2 --memory=4096

ROOT="$(pwd -W 2>/dev/null || pwd)"
docker run --rm -v "$ROOT/backend:/app" -w /app maven:3.9-eclipse-temurin-17 mvn -B clean package
docker build -t backend-app:local backend
docker build -t frontend-app:local frontend
minikube image load backend-app:local
minikube image load frontend-app:local

kubectl apply -f k8s-app/namespace.yaml
kubectl apply -f k8s-app/mysql/secret.yaml -f k8s-app/mysql/configmap.yaml -f k8s-app/mysql/pv.yaml \
  -f k8s-app/mysql/pvc.yaml -f k8s-app/mysql/deployment.yaml -f k8s-app/mysql/service.yaml
kubectl rollout status deployment/mysql -n devops --timeout=600s
kubectl apply -f k8s-app/backend/
kubectl rollout status deployment/backend -n devops --timeout=600s
kubectl apply -f k8s-app/frontend/
kubectl rollout status deployment/frontend -n devops --timeout=300s
kubectl get all -n devops
kubectl get pv,pvc -n devops
echo "Ouvrir : kubectl port-forward -n devops svc/frontend-service 4200:80  puis http://localhost:4200"
