#!/usr/bin/env bash
# Atelier 7 : Architecture Kubernetes avec Minikube.
# Lancer depuis la racine du projet : bash atelier7.sh
# Les sorties sont enregistrées dans docs/atelier7-resultats.txt
set -euo pipefail
mkdir -p docs
exec > >(tee docs/atelier7-resultats.txt) 2>&1
run() { echo; echo "\$ $*"; "$@"; }

echo "=== Prérequis ==="
for c in docker kubectl minikube; do
  command -v "$c" >/dev/null || { echo "$c introuvable : installez-le puis relancez."; exit 1; }
done
run docker --version
run kubectl version --client

echo; echo "=== Partie 1 : démarrer Minikube ==="
run minikube start --driver=docker --cpus=2 --memory=2048 --disk-size=20g
run minikube status
run kubectl get nodes
run kubectl cluster-info

echo; echo "=== Partie 2 : explorer l'architecture ==="
run kubectl get pods -n kube-system
run kubectl describe node minikube
run minikube ssh -- hostname

echo; echo "=== Partie 3 : le Control Plane en action avec notre backend ==="
export MSYS_NO_PATHCONV=1
ROOT="$(pwd -W 2>/dev/null || pwd)"
run docker run --rm -v "$ROOT/backend:/app" -w /app maven:3.9-eclipse-temurin-17 mvn -B clean package
run docker build -t backend-app:local backend
run minikube image load backend-app:local
run kubectl apply -f k8s/atelier7-pod.yaml
run kubectl wait --for=condition=Ready pod/gestion-projets-pod --timeout=600s
run kubectl get pods -o wide
run kubectl describe pod gestion-projets-pod
run kubectl logs gestion-projets-pod -c backend --tail=30

echo; echo "Terminé. Après les captures : kubectl delete -f k8s/atelier7-pod.yaml"
