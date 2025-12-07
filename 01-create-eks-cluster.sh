#!/bin/bash
set -e

CLUSTER_NAME="ecommerce-eks-cluster"
REGION="us-west-2"

echo "Creating EKS cluster: $CLUSTER_NAME"

eksctl create cluster \
  --name $CLUSTER_NAME \
  --region $REGION \
  --version 1.32 \
  --nodegroup-name standard-workers \
  --node-type t3.medium \
  --nodes 2 \
  --nodes-min 2 \
  --nodes-max 4 \
  --managed

echo "Cluster creation initiated. This will take 15-20 minutes."
echo "Next step: Run ./02-verify-cluster.sh"
