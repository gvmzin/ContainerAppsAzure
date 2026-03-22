# ============================================================================
# Blog Deployment Script - Docker + Azure Container Apps
# ============================================================================
# 
# SECURITY REQUIREMENTS:
# - Configure environment variables BEFORE running this script
# - Never commit credentials to Git!

# ============================================================================
# Configuration Variables (Update these)
# ============================================================================

$TENANT_ID = ""                                    # Your Azure Tenant ID
$RESOURCE_GROUP = "cointainerappslabdio003gustavo"
$ACR_NAME = "cointainerappslabdiogustavo"
$IMAGE_NAME = "blog-gustavo-app"
$IMAGE_TAG = "latest"
$CONTAINER_APP_NAME = "blog-gustavo-app"
$LOCATION = "eastus"

# ACR Credentials (via environment variables - NEVER hardcode!)
# Set these before running:
# $env:ACR_USERNAME = "cointainerappslabdiogustavo"
# $env:ACR_PASSWORD = "your-password-here"

$ACR_USERNAME = $env:ACR_USERNAME
$ACR_PASSWORD = $env:ACR_PASSWORD
$ACR_URL = "$ACR_NAME.azurecr.io"
$FULL_IMAGE_URI = "$ACR_URL/$IMAGE_NAME`:$IMAGE_TAG"

# ============================================================================
# Step 1: Validate Configuration
# ============================================================================

Write-Host "🔍 Validating configuration..." -ForegroundColor Cyan

if ([string]::IsNullOrEmpty($TENANT_ID)) {
    Write-Host "❌ Error: TENANT_ID not set" -ForegroundColor Red
    exit 1
}

if ([string]::IsNullOrEmpty($ACR_USERNAME) -or [string]::IsNullOrEmpty($ACR_PASSWORD)) {
    Write-Host "❌ Error: ACR credentials not set in environment variables" -ForegroundColor Red
    Write-Host "   Set: `$env:ACR_USERNAME = 'username'" -ForegroundColor Yellow
    Write-Host "   Set: `$env:ACR_PASSWORD = 'password'" -ForegroundColor Yellow
    exit 1
}

Write-Host "✅ Configuration valid" -ForegroundColor Green

# ============================================================================
# Step 2: Build Docker Image Locally
# ============================================================================

Write-Host "`n🐳 Building Docker image..." -ForegroundColor Cyan
docker build -t "$IMAGE_NAME`:$IMAGE_TAG" .
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Docker build failed" -ForegroundColor Red
    exit 1
}
Write-Host "✅ Docker build successful" -ForegroundColor Green

# ============================================================================
# Step 3: Test Locally (Optional)
# ============================================================================

Write-Host "`n⏭️  Skipping local test (optional)" -ForegroundColor Yellow
Write-Host "   To test: docker run -d -p 8080:80 --name blog-test $IMAGE_NAME`:$IMAGE_TAG" -ForegroundColor Gray
Write-Host "   Then: http://localhost:8080" -ForegroundColor Gray

# ============================================================================
# Step 4: Azure Login
# ============================================================================

Write-Host "`n🔐 Logging into Azure..." -ForegroundColor Cyan
az login --tenant $TENANT_ID
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Azure login failed" -ForegroundColor Red
    exit 1
}
Write-Host "✅ Azure login successful" -ForegroundColor Green

# ============================================================================
# Step 5: Create Resource Group
# ============================================================================

Write-Host "`n📦 Creating Resource Group: $RESOURCE_GROUP..." -ForegroundColor Cyan
az group create `
    --name $RESOURCE_GROUP `
    --location $LOCATION
if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠️  Resource Group might already exist (OK)" -ForegroundColor Yellow
} else {
    Write-Host "✅ Resource Group created" -ForegroundColor Green
}

# ============================================================================
# Step 6: Create Azure Container Registry
# ============================================================================

Write-Host "`n📦 Creating Container Registry: $ACR_NAME..." -ForegroundColor Cyan
az acr create `
    --resource-group $RESOURCE_GROUP `
    --name $ACR_NAME `
    --sku Basic
if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠️  ACR might already exist (OK)" -ForegroundColor Yellow
} else {
    Write-Host "✅ Container Registry created" -ForegroundColor Green
}

# ============================================================================
# Step 7: Login to ACR
# ============================================================================

Write-Host "`n🔑 Logging into ACR: $ACR_URL..." -ForegroundColor Cyan
az acr login --name $ACR_NAME
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ ACR login failed" -ForegroundColor Red
    exit 1
}
Write-Host "✅ ACR login successful" -ForegroundColor Green

# ============================================================================
# Step 8: Tag Docker Image with Registry URL
# ============================================================================

Write-Host "`n🏷️  Tagging image: $FULL_IMAGE_URI..." -ForegroundColor Cyan
docker tag "$IMAGE_NAME`:$IMAGE_TAG" "$FULL_IMAGE_URI"
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Docker tag failed" -ForegroundColor Red
    exit 1
}
Write-Host "✅ Image tagged successfully" -ForegroundColor Green

# ============================================================================
# Step 9: Push Image to ACR
# ============================================================================

Write-Host "`n⬆️  Pushing image to ACR..." -ForegroundColor Cyan
docker push "$FULL_IMAGE_URI"
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Docker push failed" -ForegroundColor Red
    exit 1
}
Write-Host "✅ Image pushed successfully" -ForegroundColor Green

# ============================================================================
# Step 10: Create Container App Environment
# ============================================================================

Write-Host "`n🌍 Creating Container App Environment..." -ForegroundColor Cyan
az containerapp env create `
    --name "$RESOURCE_GROUP-env" `
    --resource-group $RESOURCE_GROUP `
    --location $LOCATION
if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠️  Environment might already exist (OK)" -ForegroundColor Yellow
} else {
    Write-Host "✅ Container App Environment created" -ForegroundColor Green
}

# ============================================================================
# Step 11: Create Container App
# ============================================================================

Write-Host "`n🚀 Creating Container App: $CONTAINER_APP_NAME..." -ForegroundColor Cyan
az containerapp create `
    --name $CONTAINER_APP_NAME `
    --resource-group $RESOURCE_GROUP `
    --environment "$RESOURCE_GROUP-env" `
    --image $FULL_IMAGE_URI `
    --target-port 80 `
    --ingress 'external' `
    --registry-server $ACR_URL `
    --registry-username $ACR_USERNAME `
    --registry-password $ACR_PASSWORD
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Container App creation failed" -ForegroundColor Red
    exit 1
}
Write-Host "✅ Container App created successfully" -ForegroundColor Green

# ============================================================================
# Step 12: Display Result
# ============================================================================

Write-Host "`n" -ForegroundColor Green
Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║           🎉 DEPLOYMENT SUCCESSFUL! 🎉                    ║" -ForegroundColor Green
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Green

$appInfo = az containerapp show `
    --name $CONTAINER_APP_NAME `
    --resource-group $RESOURCE_GROUP `
    --query '{name:name, url:properties.configuration.ingress.fqdn, status:properties.runningStatus}' `
    --output json | ConvertFrom-Json

Write-Host "`n📋 Container App Info:" -ForegroundColor Cyan
Write-Host "   Name:   $($appInfo.name)"
Write-Host "   Status: $($appInfo.status)"
Write-Host "`n🔗 Access your application:" -ForegroundColor Cyan
Write-Host "   https://$($appInfo.url)" -ForegroundColor Blue

Write-Host "`n💡 Useful Commands:" -ForegroundColor Cyan
Write-Host "   View logs:      az containerapp logs show --name $CONTAINER_APP_NAME --resource-group $RESOURCE_GROUP --stream"
Write-Host "   Update app:     az containerapp update --name $CONTAINER_APP_NAME --resource-group $RESOURCE_GROUP --image <new-image>"
Write-Host "   Delete all:     az group delete --name $RESOURCE_GROUP --yes"

Write-Host "`n✨ Done!" -ForegroundColor Green