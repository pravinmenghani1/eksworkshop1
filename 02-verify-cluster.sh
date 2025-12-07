#!/bin/bash
set -e

echo "Verifying EKS cluster setup..."

kubectl get nodes
kubectl get namespaces

echo "Cluster is ready!"
echo "Next step: Run ./03-deploy-ecommerce-app.sh"
