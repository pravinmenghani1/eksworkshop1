#!/bin/bash
set -e

echo "Deploying e-commerce microservices..."

kubectl apply -f k8s-manifests/namespace.yaml
kubectl apply -f k8s-manifests/product-service.yaml
kubectl apply -f k8s-manifests/payment-service.yaml
kubectl apply -f k8s-manifests/order-service.yaml
kubectl apply -f k8s-manifests/frontend.yaml

echo "Waiting for deployments to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment --all -n ecommerce

echo "Application deployed successfully!"
echo "Next step: Run ./04-verify-deployment.sh"
