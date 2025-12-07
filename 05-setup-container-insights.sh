#!/bin/bash
set -e

CLUSTER_NAME="ecommerce-eks-cluster"
REGION="us-west-2"

echo "Setting up Container Insights..."

aws eks update-cluster-config \
  --region $REGION \
  --name $CLUSTER_NAME \
  --logging '{"clusterLogging":[{"types":["api","audit","authenticator","controllerManager","scheduler"],"enabled":true}]}'

kubectl apply -f https://raw.githubusercontent.com/aws-samples/amazon-cloudwatch-container-insights/latest/k8s-deployment-manifest-templates/deployment-mode/daemonset/container-insights-monitoring/cloudwatch-namespace.yaml

kubectl apply -f https://raw.githubusercontent.com/aws-samples/amazon-cloudwatch-container-insights/latest/k8s-deployment-manifest-templates/deployment-mode/daemonset/container-insights-monitoring/cwagent/cwagent-serviceaccount.yaml

curl -O https://raw.githubusercontent.com/aws-samples/amazon-cloudwatch-container-insights/latest/k8s-deployment-manifest-templates/deployment-mode/daemonset/container-insights-monitoring/cwagent/cwagent-configmap.yaml
sed -i.bak "s/{{cluster_name}}/$CLUSTER_NAME/g" cwagent-configmap.yaml
sed -i.bak "s/{{region_name}}/$REGION/g" cwagent-configmap.yaml
kubectl apply -f cwagent-configmap.yaml

kubectl apply -f https://raw.githubusercontent.com/aws-samples/amazon-cloudwatch-container-insights/latest/k8s-deployment-manifest-templates/deployment-mode/daemonset/container-insights-monitoring/cwagent/cwagent-daemonset.yaml

echo "Container Insights setup complete!"
echo "View metrics in CloudWatch Console: https://console.aws.amazon.com/cloudwatch/"
echo "Next step: Run ./06-setup-kubecost.sh"
