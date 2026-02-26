#!/bin/bash
# =============================================================================
# Spring Cloud Kubernetes Bug Reproduction Script
# =============================================================================
# This script sets up a local Kubernetes environment using Minikube and
# builds the application images using the Maven Jib plugin to reproduce
# the issue.
#
# Usage:
#   ./repro-start.sh
# =============================================================================

# For Windows Users in Git Bash, explicitly set DOCKER_HOST
if [[ "$(uname -s)" == *"_NT-"* ]]; then
  export DOCKER_HOST="npipe:////./pipe/docker_engine"
fi

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
 
echo "===================================================================="
echo "Spring Cloud Kubernetes Bug Reproduction Setup"
echo "This will use Minikube and the Maven Jib plugin."
echo "===================================================================="
 
# Step 1: Start Minikube if not already running
echo ""
echo "[1/5] Checking Minikube status..."
MINIKUBE_STATUS=$(minikube status 2>/dev/null || true)
if echo "$MINIKUBE_STATUS" | grep -q "host: Running" &&
  echo "$MINIKUBE_STATUS" | grep -q "kubelet: Running" &&
  echo "$MINIKUBE_STATUS" | grep -q "apiserver: Running"; then
  echo "Minikube is already running."
else
  echo "Starting Minikube..."
  minikube start
fi
 
# Step 2: Configure Docker environment to use Minikube's daemon
echo ""
echo "[2/5] Configuring Docker environment to use Minikube's daemon..."
eval "$(minikube docker-env)"
echo "Docker environment set."
 
# Step 3: Set Kubernetes context
echo ""
echo "[3/5] Setting Kubernetes context to 'minikube'..."
if kubectl config current-context | grep -q "minikube"; then
  echo "Kubernetes context is already set to minikube."
else
  echo "Setting Kubernetes context to minikube..."
  kubectl config use-context minikube
fi
 
# Step 4: Build applications and Docker images using Jib
echo ""
echo "[4/5] Building applications and Docker images with Jib..."
 
pushd "$PROJECT_ROOT" >/dev/null
./mvnw compile jib:dockerBuild -DskipTests
popd >/dev/null
echo "image built successfully."

# Step 5: Clean up and deploy Kubernetes manifests
echo ""
echo "[5/5] Cleaning up and deploying Kubernetes manifests..."
echo "Cleaning up existing Kubernetes resources..."
kubectl delete -f "$SCRIPT_DIR/k8s/" --ignore-not-found=true
 
echo "Applying new Kubernetes manifests..."
kubectl apply -f "$SCRIPT_DIR/k8s/rbac.yaml"
kubectl apply -f "$SCRIPT_DIR/k8s/configMap.yaml"
kubectl apply -f "$SCRIPT_DIR/k8s/secrets.yaml"
kubectl apply -f "$SCRIPT_DIR/k8s/deployment.yaml"
kubectl apply -f "$SCRIPT_DIR/k8s/ingress.yaml"
kubectl apply -f "$SCRIPT_DIR/k8s/service.yaml"
 
echo ""
echo "Waiting for deployment to be ready..."
kubectl rollout status deployment.apps/my-app-deployment --timeout=120s

echo ""
echo "===================================================================="
echo "Reproduction setup complete!"
echo "===================================================================="
echo ""
echo "Current pods:"
kubectl get pods -o wide
echo ""
echo "Current services:"
kubectl get services
echo ""
echo "To test the issue, edit the config map and let spring cloud pick up the changes"
echo "      kubectl edit cm/my-app-cm"
echo " or use minikube dashboard to edit the config map"
echo ""
