# EKS E-Commerce Workshop

This workshop guides you through deploying a microservices-based e-commerce platform on Amazon EKS with observability.

## Prerequisites
- AWS CLI configured with appropriate credentials
- kubectl installed
- eksctl installed
- Helm 3 installed
- Docker installed (for building custom images)

## Workshop Structure

### Part 1: Infrastructure Setup
0. `00-setup-prerequisites.sh` - Install required tools (AWS CLI, kubectl, eksctl, Helm)
1. `01-create-eks-cluster.sh` - Create EKS cluster with managed node groups
2. `02-verify-cluster.sh` - Verify cluster setup

### Part 2: Application Deployment
3. `03-deploy-ecommerce-app.sh` - Deploy microservices application (placeholder)
3a. `03a-build-and-deploy-real-app.sh` - Build and deploy real e-commerce app with Docker
4. `04-verify-deployment.sh` - Verify application deployment

### Part 3: Observability
5. `05-setup-container-insights.sh` - Enable Container Insights
6. `06-setup-kubecost.sh` - Install Kubecost for cost visibility

### Part 4: Testing & Validation
7. `07-test-application.sh` - Test the e-commerce platform
8. `08-cleanup.sh` - Clean up resources

## Getting Started

Execute scripts in order:
```bash
chmod +x *.sh
./00-setup-prerequisites.sh  # Install tools
aws configure                 # Configure AWS credentials
./01-create-eks-cluster.sh   # Create cluster
```

**For real e-commerce app (requires Docker):**
```bash
./03a-build-and-deploy-real-app.sh  # After step 3
```

Follow the output instructions after each step.
