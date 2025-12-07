#!/bin/bash
set -e

CLUSTER_NAME="ecommerce-eks-cluster"
REGION="us-west-2"

echo "Cleaning up resources..."

helm uninstall kubecost -n kubecost || true
kubectl delete namespace kubecost || true

kubectl delete namespace ecommerce || true

echo "Deleting EKS cluster..."
eksctl delete cluster --name $CLUSTER_NAME --region $REGION

echo "Cleanup complete!"
