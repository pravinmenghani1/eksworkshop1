#!/bin/bash
set -e

echo "Verifying deployment..."

kubectl get pods -n ecommerce
kubectl get services -n ecommerce

echo ""
echo "Getting LoadBalancer URL..."
kubectl get service frontend -n ecommerce -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'
echo ""

echo "Application is running!"
echo "Next step: Run ./05-setup-container-insights.sh"
