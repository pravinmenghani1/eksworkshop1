# EKS E-Commerce Workshop - Step-by-Step Guide

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                         Internet Users                       │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                    AWS Load Balancer (ELB)                   │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                      EKS Cluster                             │
│  ┌────────────────────────────────────────────────────────┐ │
│  │  Frontend Service (2 pods)                             │ │
│  └────────────────────────────────────────────────────────┘ │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │  Product     │  │  Order       │  │  Payment         │  │
│  │  Service     │  │  Service     │  │  Service (NFT)   │  │
│  │  (2 pods)    │  │  (2 pods)    │  │  (2 pods)        │  │
│  └──────────────┘  └──────────────┘  └──────────────────┘  │
│                                                              │
│  Node Group: 2 x t3.medium (Managed)                        │
└─────────────────────────┬────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────────┐
│  Observability Layer                                         │
│  ┌──────────────────────┐  ┌──────────────────────────────┐ │
│  │ CloudWatch Container │  │ Kubecost                     │ │
│  │ Insights             │  │ (Cost Visibility)            │ │
│  └──────────────────────┘  └──────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

## E-Commerce Platform Details

**Products Sold:**
- 📱 Smartphones (Latest mobile devices)
- 💻 MacBooks (High-end Apple laptops)
- 🎮 Gaming Laptops (ASUS & Dell)

**Payment Methods:**
- 💰 Traditional payments
- 🪙 NFT (Non-Fungible Tokens) - Cryptocurrency support

---

## Step 1: Create EKS Cluster

### Command
```bash
./01-create-eks-cluster.sh
```

### What It Does
1. Creates an EKS cluster named `ecommerce-eks-cluster` in `us-west-2` region
2. Provisions 2 managed worker nodes using t3.medium instances
3. Configures auto-scaling (min: 2, max: 4 nodes)
4. Automatically sets up:
   - VPC with public and private subnets
   - Security groups
   - IAM roles and policies
   - kubectl context configuration

### Behind the Scenes
- eksctl creates CloudFormation stacks
- EKS control plane is provisioned (managed by AWS)
- Managed node group launches EC2 instances
- Nodes automatically join the cluster
- AWS CNI plugin is installed for pod networking

### Duration
⏱️ 15-20 minutes

### Cost
💰 ~$0.10/hour for EKS control plane + ~$0.08/hour per t3.medium node

### Expected Output
```
[ℹ]  eksctl version 0.x.x
[ℹ]  using region us-west-2
[ℹ]  creating EKS cluster "ecommerce-eks-cluster"
...
[✔]  EKS cluster "ecommerce-eks-cluster" in "us-west-2" region is ready
```

---

## Step 2: Verify Cluster

### Command
```bash
./02-verify-cluster.sh
```

### What It Does
1. Tests kubectl connectivity to the cluster
2. Lists all nodes (should show 2 nodes in Ready state)
3. Displays default Kubernetes namespaces
4. Confirms cluster is operational

### What to Check
- Both nodes show STATUS: Ready
- Node names follow pattern: `ip-192-168-x-x.ec2.internal`
- Default namespaces exist: default, kube-system, kube-public, kube-node-lease

### Expected Output
```
NAME                              STATUS   ROLES    AGE
ip-192-168-x-x.ec2.internal      Ready    <none>   5m
ip-192-168-y-y.ec2.internal      Ready    <none>   5m

NAME              STATUS   AGE
default           Active   10m
kube-node-lease   Active   10m
kube-public       Active   10m
kube-system       Active   10m
```

### Troubleshooting
- **Nodes show NotReady**: Wait 2-3 more minutes for initialization
- **kubectl connection error**: Check AWS credentials with `aws sts get-caller-identity`
- **No nodes visible**: Verify in AWS Console → EKS → Clusters

---

## Step 3: Deploy E-Commerce Application

### Command
```bash
./03-deploy-ecommerce-app.sh
```

### What It Does
1. Creates `ecommerce` namespace for application isolation
2. Deploys 4 microservices:
   - **Frontend** (2 replicas) - User interface
   - **Product Service** (2 replicas) - Product catalog management
   - **Order Service** (2 replicas) - Order processing
   - **Payment Service** (2 replicas) - Payment processing with NFT support
3. Creates Kubernetes Services:
   - Frontend: LoadBalancer (external access)
   - Others: ClusterIP (internal only)
4. Provisions AWS Load Balancer automatically
5. Waits for all deployments to reach Ready state

### Kubernetes Resources Created
- 1 Namespace
- 4 Deployments
- 4 Services
- 8 Pods (total)

### Duration
⏱️ 3-5 minutes

### Expected Output
```
namespace/ecommerce created
deployment.apps/product-service created
service/product-service created
deployment.apps/payment-service created
service/payment-service created
deployment.apps/order-service created
service/order-service created
deployment.apps/frontend created
service/frontend created
deployment.apps/product-service condition met
deployment.apps/payment-service condition met
deployment.apps/order-service condition met
deployment.apps/frontend condition met
```

### Architecture Pattern
This implements a microservices architecture where:
- Each service is independently deployable
- Services communicate via internal DNS (service names)
- Frontend is the only externally accessible service
- High availability with 2 replicas per service

---

## Step 4: Verify Deployment

### Command
```bash
./04-verify-deployment.sh
```

### What It Does
1. Lists all pods in the ecommerce namespace
2. Shows service endpoints and types
3. Retrieves the LoadBalancer URL for frontend access

### What to Check
✅ All 8 pods show STATUS: Running
✅ Frontend service has EXTERNAL-IP (LoadBalancer DNS)
✅ Other services have CLUSTER-IP (internal IPs)
✅ All pods show READY: 1/1

### Expected Output
```
NAME                               READY   STATUS    RESTARTS   AGE
frontend-xxxxxxxxx-xxxxx           1/1     Running   0          2m
frontend-xxxxxxxxx-xxxxx           1/1     Running   0          2m
product-service-xxxxxxxxx-xxxxx    1/1     Running   0          2m
product-service-xxxxxxxxx-xxxxx    1/1     Running   0          2m
order-service-xxxxxxxxx-xxxxx      1/1     Running   0          2m
order-service-xxxxxxxxx-xxxxx      1/1     Running   0          2m
payment-service-xxxxxxxxx-xxxxx    1/1     Running   0          2m
payment-service-xxxxxxxxx-xxxxx    1/1     Running   0          2m

NAME              TYPE           EXTERNAL-IP                    PORT(S)
frontend          LoadBalancer   a1b2c3...us-west-2.elb.amazonaws.com   80:xxxxx/TCP
product-service   ClusterIP      10.100.x.x                     80/TCP
order-service     ClusterIP      10.100.x.x                     80/TCP
payment-service   ClusterIP      10.100.x.x                     80/TCP
```

### Important Note
⚠️ LoadBalancer DNS may take 2-3 minutes to become active. Copy the URL for testing.

---

## Step 5: Setup Container Insights

### Command
```bash
./05-setup-container-insights.sh
```

### What It Does
1. Enables EKS control plane logging (API, audit, authenticator, controller, scheduler)
2. Creates CloudWatch namespace in Kubernetes
3. Deploys CloudWatch agent as DaemonSet (runs on every node)
4. Configures metric collection from pods and nodes
5. Sends logs and metrics to CloudWatch

### Metrics Collected
- **CPU Usage**: Per pod, node, and cluster
- **Memory Usage**: Working set, RSS, cache
- **Network I/O**: Bytes sent/received
- **Disk I/O**: Read/write operations
- **Pod Count**: Running, pending, failed
- **Container Restarts**: Restart count and reasons

### Duration
⏱️ 2-3 minutes

### Cost
💰 Based on CloudWatch Logs ingestion and Metrics pricing
- Logs: $0.50 per GB ingested
- Metrics: $0.30 per custom metric per month

### Viewing Metrics
1. Go to AWS Console → CloudWatch
2. Navigate to Container Insights
3. Select your cluster: `ecommerce-eks-cluster`
4. View dashboards for:
   - Cluster performance
   - Node performance
   - Pod performance
   - Namespace performance

### What You Can Monitor
- Real-time resource utilization
- Performance bottlenecks
- Container failures and restarts
- Log aggregation from all pods

---

## Step 6: Setup Kubecost

### Command
```bash
./06-setup-kubecost.sh
```

### What It Does
1. Adds Kubecost Helm repository
2. Creates `kubecost` namespace
3. Installs Kubecost with Prometheus for metrics
4. Configures cost allocation tracking
5. Sets up cluster ID for multi-cluster support

### Kubecost Features
- **Cost Allocation**: Per namespace, deployment, pod, service, label
- **Resource Efficiency**: Identifies over-provisioned resources
- **Budget Alerts**: Set spending limits and get notifications
- **Forecasting**: Predict future costs based on usage trends
- **Recommendations**: Right-sizing suggestions
- **Multi-cluster**: Compare costs across clusters

### Duration
⏱️ 3-5 minutes

### Accessing Kubecost UI
```bash
kubectl port-forward -n kubecost svc/kubecost-cost-analyzer 9090:9090
```
Then open: http://localhost:9090

### What You'll See
- Real-time cost breakdown by namespace
- Cost per microservice (product, order, payment, frontend)
- Node utilization and efficiency scores
- Historical cost trends
- Savings recommendations

### Cost Visibility Example
```
Namespace: ecommerce
├── frontend: $X.XX/day
├── product-service: $X.XX/day
├── order-service: $X.XX/day
└── payment-service: $X.XX/day
```

---

## Step 7: Test Application

### Command
```bash
./07-test-application.sh
```

### What It Does
1. Retrieves the LoadBalancer URL from frontend service
2. Performs 5 HTTP health checks
3. Displays HTTP status codes
4. Provides commands for manual testing

### Expected Output
```
Frontend URL: http://a1b2c3...us-west-2.elb.amazonaws.com
Testing connectivity...
Test 1: HTTP Status: 200
Test 2: HTTP Status: 200
Test 3: HTTP Status: 200
Test 4: HTTP Status: 200
Test 5: HTTP Status: 200
```

### Manual Testing Commands

**Access Frontend in Browser:**
```bash
# Get URL
kubectl get service frontend -n ecommerce -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'
```

**Check Pod Logs:**
```bash
kubectl logs -n ecommerce -l app=product-service
kubectl logs -n ecommerce -l app=payment-service
kubectl logs -n ecommerce -l app=order-service
kubectl logs -n ecommerce -l app=frontend
```

**Exec into Pod:**
```bash
kubectl exec -it -n ecommerce <pod-name> -- sh
```

**Test Internal Service Communication:**
```bash
kubectl run test-pod --rm -it --image=busybox -n ecommerce -- sh
# Inside pod:
wget -O- http://product-service
wget -O- http://payment-service
wget -O- http://order-service
```

### What to Verify
✅ HTTP 200 responses from frontend
✅ All services responding
✅ No error logs in pods
✅ Inter-service communication working

---

## Step 8: Cleanup

### Command
```bash
./08-cleanup.sh
```

### What It Does
1. Uninstalls Kubecost Helm release
2. Deletes kubecost namespace
3. Deletes ecommerce namespace (removes all pods, services, deployments)
4. Deletes EKS cluster
5. Removes all associated AWS resources:
   - Load Balancers
   - Security Groups
   - VPC and Subnets
   - IAM Roles
   - CloudFormation Stacks

### Duration
⏱️ 10-15 minutes

### Important Warning
⚠️ This will permanently delete ALL resources created in this workshop. Make sure you've saved any important data or configurations.

### Expected Output
```
Cleaning up resources...
release "kubecost" uninstalled
namespace "kubecost" deleted
namespace "ecommerce" deleted
Deleting EKS cluster...
[ℹ]  deleting EKS cluster "ecommerce-eks-cluster"
...
[✔]  all cluster resources were deleted
```

---

## Workshop Summary

### What You've Accomplished

✅ **Infrastructure**: Created production-grade EKS cluster with managed nodes
✅ **Microservices**: Deployed 4-tier e-commerce application with 8 pods
✅ **Networking**: Configured LoadBalancer and internal service mesh
✅ **Observability**: Implemented CloudWatch Container Insights
✅ **Cost Management**: Set up Kubecost for cost visibility
✅ **Testing**: Validated application functionality

### Key Concepts Learned

1. **EKS Cluster Management**: Using eksctl for cluster creation
2. **Kubernetes Deployments**: Managing replicas and rolling updates
3. **Service Types**: LoadBalancer vs ClusterIP
4. **Namespaces**: Resource isolation and organization
5. **Observability**: Metrics, logs, and monitoring
6. **Cost Optimization**: Tracking and analyzing cloud spend

### Total Resources Created

- 1 EKS Cluster
- 2 EC2 Instances (t3.medium)
- 1 Load Balancer
- 2 Namespaces (ecommerce, kubecost)
- 4 Deployments
- 8 Pods
- 4 Services
- CloudWatch Log Groups
- Kubecost + Prometheus

### Estimated Total Cost

💰 **Hourly**: ~$0.30/hour
💰 **Daily**: ~$7.20/day (if left running)

**Breakdown:**
- EKS Control Plane: $0.10/hour
- 2 x t3.medium nodes: $0.16/hour
- Load Balancer: $0.025/hour
- CloudWatch: Variable based on logs/metrics
- Data transfer: Variable

---

## Next Steps

### Extend This Workshop

1. **Add Database**: Deploy PostgreSQL or MongoDB
2. **Implement CI/CD**: Use AWS CodePipeline or GitHub Actions
3. **Add Ingress**: Replace LoadBalancer with ALB Ingress Controller
4. **Enable HTTPS**: Add TLS certificates with cert-manager
5. **Implement Service Mesh**: Deploy Istio or AWS App Mesh
6. **Add Autoscaling**: Configure HPA (Horizontal Pod Autoscaler)
7. **Implement GitOps**: Use ArgoCD or Flux

### Learn More

- [EKS Best Practices Guide](https://aws.github.io/aws-eks-best-practices/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Container Insights Documentation](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/ContainerInsights.html)
- [Kubecost Documentation](https://docs.kubecost.com/)

---

## Troubleshooting Guide

### Cluster Creation Fails
- Check AWS service quotas (EC2 instances, VPCs)
- Verify IAM permissions
- Check CloudFormation stack events in AWS Console

### Pods Not Starting
```bash
kubectl describe pod <pod-name> -n ecommerce
kubectl logs <pod-name> -n ecommerce
```

### LoadBalancer Not Getting External IP
- Wait 3-5 minutes for AWS to provision
- Check security groups allow inbound traffic
- Verify subnet tags for ELB discovery

### Container Insights Not Showing Data
- Wait 5-10 minutes for initial data
- Verify CloudWatch agent pods are running: `kubectl get pods -n amazon-cloudwatch`
- Check IAM permissions for CloudWatch

### Kubecost Not Accessible
```bash
kubectl get pods -n kubecost
kubectl logs -n kubecost -l app=cost-analyzer
```

---

## Additional Resources

### Useful kubectl Commands

```bash
# Get all resources in namespace
kubectl get all -n ecommerce

# Describe a resource
kubectl describe deployment frontend -n ecommerce

# Scale deployment
kubectl scale deployment frontend --replicas=3 -n ecommerce

# View events
kubectl get events -n ecommerce --sort-by='.lastTimestamp'

# Port forward to a pod
kubectl port-forward -n ecommerce <pod-name> 8080:80

# Get pod resource usage
kubectl top pods -n ecommerce
kubectl top nodes
```

### AWS CLI Commands

```bash
# List EKS clusters
aws eks list-clusters --region us-west-2

# Describe cluster
aws eks describe-cluster --name ecommerce-eks-cluster --region us-west-2

# Update kubeconfig
aws eks update-kubeconfig --name ecommerce-eks-cluster --region us-west-2

# List node groups
aws eks list-nodegroups --cluster-name ecommerce-eks-cluster --region us-west-2
```
