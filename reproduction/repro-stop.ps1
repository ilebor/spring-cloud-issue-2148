# =============================================================================
# Reproduction Cleanup Script (Windows/Rancher Desktop)
# =============================================================================

$SCRIPT_DIR = Split-Path -Parent $MyInvocation.MyCommand.Path
$K8S_PATH = Join-Path $SCRIPT_DIR "k8s"

Write-Host "==========================================" -ForegroundColor Yellow
Write-Host "Cleaning up Kubernetes resources..."
Write-Host "=========================================="

kubectl delete -f "$K8S_PATH/" --ignore-not-found=true

Write-Host "`nCleanup complete!" -ForegroundColor Green
Write-Host "`nTo run the reproduction again:"
Write-Host "  .\repro-start.ps1"