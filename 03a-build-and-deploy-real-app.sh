#!/bin/bash
set -e

echo "Building and deploying real e-commerce application..."

# Get AWS account ID
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
REGION="us-west-2"
ECR_REGISTRY="${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"

echo "Creating ECR repositories..."
for service in product-service payment-service order-service frontend; do
    aws ecr create-repository --repository-name ecommerce/${service} --region ${REGION} 2>/dev/null || echo "Repository ecommerce/${service} already exists"
done

echo "Logging into ECR..."
aws ecr get-login-password --region ${REGION} | docker login --username AWS --password-stdin ${ECR_REGISTRY}

echo "Building and pushing images..."
for service in product-service payment-service order-service frontend; do
    echo "Building ${service}..."
    docker buildx build --platform linux/amd64 -t ${ECR_REGISTRY}/ecommerce/${service}:latest app/${service}/ --push
done

echo "Updating Kubernetes manifests with ECR images..."
sed -i.bak "s|image: nginx:alpine|image: ${ECR_REGISTRY}/ecommerce/product-service:latest|g" k8s-manifests/product-service.yaml
sed -i.bak "s|image: nginx:alpine|image: ${ECR_REGISTRY}/ecommerce/payment-service:latest|g" k8s-manifests/payment-service.yaml
sed -i.bak "s|image: nginx:alpine|image: ${ECR_REGISTRY}/ecommerce/order-service:latest|g" k8s-manifests/order-service.yaml
sed -i.bak "s|image: nginx:alpine|image: ${ECR_REGISTRY}/ecommerce/frontend:latest|g" k8s-manifests/frontend.yaml

echo "Redeploying with real applications..."
kubectl apply -f k8s-manifests/product-service.yaml
kubectl apply -f k8s-manifests/payment-service.yaml
kubectl apply -f k8s-manifests/order-service.yaml
kubectl apply -f k8s-manifests/frontend.yaml

echo "Waiting for rollout..."
kubectl rollout restart deployment product-service -n ecommerce
kubectl rollout restart deployment payment-service -n ecommerce
kubectl rollout restart deployment order-service -n ecommerce
kubectl rollout restart deployment frontend -n ecommerce

kubectl rollout status deployment product-service -n ecommerce
kubectl rollout status deployment payment-service -n ecommerce
kubectl rollout status deployment order-service -n ecommerce
kubectl rollout status deployment frontend -n ecommerce

echo ""
echo "✓ Real e-commerce application deployed!"
echo "Get URL: kubectl get service frontend -n ecommerce -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'"
