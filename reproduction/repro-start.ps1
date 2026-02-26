# =============================================================================
# Spring Cloud Kubernetes Bug Reproduction Script (Windows/Rancher Desktop)
# =============================================================================

$ErrorActionPreference = "Stop"
$SCRIPT_DIR = Split-Path -Parent $MyInvocation.MyCommand.Path
$PROJECT_ROOT = Split-Path -Parent $SCRIPT_DIR

Write-Host "====================================================================" -ForegroundColor Cyan
Write-Host "Spring Cloud Kubernetes Bug Reproduction Setup"
Write-Host "Target: Rancher Desktop & PowerShell"
Write-Host "===================================================================="

# Step 1: Check Rancher Desktop / K8s Status
Write-Host "`n[1/5] Checking Kubernetes status..."
try {
    $context = kubectl config current-context
    Write-Host "Current Kubernetes context: $context"
} catch {
    Write-Error "Kubectl is not responding. Please ensure Rancher Desktop is running."
    exit
}

# Step 2: Configure Environment
# Note: Rancher Desktop usually manages the env. If using 'dockerd',
# no eval is needed like in minikube.
Write-Host "`n[2/5] Environment check complete (Using Rancher Desktop default)."

# Step 3: Set Kubernetes context
Write-Host "`n[3/5] Verifying context..."
# You can manually set this if you have multiple clusters:
# kubectl config use-context rancher-desktop

# Step 4: Build applications and Docker images using Jib
Write-Host "`n[4/5] Building applications and Docker images with Jib..."
Push-Location $PROJECT_ROOT
try {
    # Using .\mvnw.cmd for Windows
    .\mvnw.cmd compile jib:dockerBuild -DskipTests
} finally {
    Pop-Location
}
Write-Host "Image built successfully." -ForegroundColor Green

# Step 5: Clean up and deploy Kubernetes manifests
Write-Host "`n[5/5] Cleaning up and deploying Kubernetes manifests..."
$K8S_PATH = Join-Path $SCRIPT_DIR "k8s"

Write-Host "Cleaning up existing Kubernetes resources..."
kubectl delete -f "$K8S_PATH/" --ignore-not-found=true

Write-Host "Applying new Kubernetes manifests..."
kubectl apply -f "$K8S_PATH/rbac.yaml"
kubectl apply -f "$K8S_PATH/configMap.yaml"
kubectl apply -f "$K8S_PATH/secrets.yaml"
kubectl apply -f "$K8S_PATH/deployment.yaml"
kubectl apply -f "$K8S_PATH/ingress.yaml"
kubectl apply -f "$K8S_PATH/service.yaml"

Write-Host "`nWaiting for deployment to be ready..."
kubectl rollout status deployment.apps/my-app-deployment --timeout=120s

Write-Host "`n====================================================================" -ForegroundColor Cyan
Write-Host "Reproduction setup complete!"
Write-Host "===================================================================="

Write-Host "`nCurrent pods:"
kubectl get pods -o wide
Write-Host "`nCurrent services:"
kubectl get services

Write-Host "`nTo test the issue, edit the config map and let spring cloud pick up the changes"
Write-Host "`n      kubectl edit cm/my-app-cm"
Write-Host "`nor use minikube dashboard to edit the config map"