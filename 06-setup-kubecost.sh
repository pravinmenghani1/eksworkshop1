#!/bin/bash
set -e

echo "Installing Kubecost..."

helm repo add kubecost https://kubecost.github.io/cost-analyzer/
helm repo update

kubectl create namespace kubecost || true

helm install kubecost kubecost/cost-analyzer \
  --namespace kubecost \
  --version 1.108.1 \
  --set kubecostToken="aGVsbUBrdWJlY29zdC5jb20=xm343yadf98" \
  --set persistentVolume.enabled=false \
  --set prometheus.server.persistentVolume.enabled=false

echo "Waiting for Kubecost to be ready..."
kubectl wait --for=condition=ready --timeout=300s pod -l app=cost-analyzer -n kubecost

echo "Kubecost installed successfully!"
echo "Access Kubecost UI: kubectl port-forward -n kubecost svc/kubecost-cost-analyzer 9090:9090"
echo "Then open: http://localhost:9090"
echo "Next step: Run ./07-test-application.sh"
