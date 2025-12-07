#!/bin/bash
set -e

echo "Testing e-commerce application..."

LB_URL=$(kubectl get service frontend -n ecommerce -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

if [ -z "$LB_URL" ]; then
  echo "LoadBalancer URL not ready yet. Wait a few minutes and try again."
  exit 1
fi

echo "Frontend URL: http://$LB_URL"
echo "Testing connectivity..."

for i in {1..5}; do
  echo "Test $i:"
  curl -s -o /dev/null -w "HTTP Status: %{http_code}\n" http://$LB_URL || true
  sleep 2
done

echo ""
echo "Check pod logs:"
echo "kubectl logs -n ecommerce -l app=product-service"
echo "kubectl logs -n ecommerce -l app=payment-service"
echo "kubectl logs -n ecommerce -l app=order-service"
echo ""
echo "Next step: Run ./08-cleanup.sh when done"
