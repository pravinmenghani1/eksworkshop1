#!/bin/bash
set -e

echo "Installing prerequisites for EKS workshop on macOS..."

# Check if Homebrew is installed
if ! command -v brew &> /dev/null; then
    echo "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Install AWS CLI
if ! command -v aws &> /dev/null; then
    echo "Installing AWS CLI..."
    brew install awscli
else
    echo "✓ AWS CLI already installed"
fi

# Install kubectl
if ! command -v kubectl &> /dev/null; then
    echo "Installing kubectl..."
    brew install kubectl
else
    echo "✓ kubectl already installed"
fi

# Install eksctl
if ! command -v eksctl &> /dev/null; then
    echo "Installing eksctl..."
    brew install eksctl
else
    echo "✓ eksctl already installed"
fi

# Install Helm
if ! command -v helm &> /dev/null; then
    echo "Installing Helm..."
    brew install helm
else
    echo "✓ Helm already installed"
fi

# Install Docker
if ! command -v docker &> /dev/null; then
    echo "Installing Docker..."
    echo "Docker Desktop needs to be installed manually on macOS"
    echo "Download from: https://www.docker.com/products/docker-desktop"
    echo "After installation, start Docker Desktop from Applications"
else
    echo "✓ Docker already installed"
fi

echo ""
echo "=== Installed Versions ==="
aws --version
kubectl version --client
eksctl version
helm version
docker --version 2>/dev/null || echo "Docker: Not installed - download from https://www.docker.com/products/docker-desktop"

echo ""
echo "✓ All prerequisites installed!"
echo ""
echo "Next steps:"
echo "1. If Docker not installed, download and install Docker Desktop"
echo "2. Configure AWS credentials: aws configure"
echo "3. Run: ./01-create-eks-cluster.sh"
