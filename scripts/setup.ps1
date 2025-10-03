# Recrutr Infrastructure Setup Script (PowerShell)
# This script helps set up the initial infrastructure for Recrutr

param(
    [string]$DevProject = "recrutr-dev",
    [string]$PpeProject = "recrutr-ppe", 
    [string]$ProdProject = "recrutr-prod",
    [string]$GitHubRepo = ""
)

# Function to print colored output
function Write-Status {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Blue
}

function Write-Success {
    param([string]$Message)
    Write-Host "[SUCCESS] $Message" -ForegroundColor Green
}

function Write-Warning {
    param([string]$Message)
    Write-Host "[WARNING] $Message" -ForegroundColor Yellow
}

function Write-Error {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

# Function to check if command exists
function Test-Command {
    param([string]$Command)
    try {
        Get-Command $Command -ErrorAction Stop | Out-Null
        return $true
    }
    catch {
        return $false
    }
}

# Function to check prerequisites
function Test-Prerequisites {
    Write-Status "Checking prerequisites..."
    
    if (-not (Test-Command "terraform")) {
        Write-Error "Terraform is not installed. Please install Terraform >= 1.0"
        exit 1
    }
    
    if (-not (Test-Command "gcloud")) {
        Write-Error "Google Cloud SDK is not installed. Please install gcloud CLI"
        exit 1
    }
    
    Write-Success "Prerequisites check passed"
}

# Function to create GCS bucket for Terraform state
function New-StateBucket {
    param([string]$ProjectId)
    
    $bucketName = "recrutr-terraform-state"
    Write-Status "Creating Terraform state bucket: $bucketName"
    
    # Check if bucket exists
    $bucketExists = gsutil ls -b "gs://$bucketName" 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Warning "Bucket $bucketName already exists"
    } else {
        gsutil mb -p $ProjectId "gs://$bucketName"
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Created bucket: $bucketName"
        } else {
            Write-Error "Failed to create bucket: $bucketName"
            exit 1
        }
    }
    
    # Enable versioning
    gsutil versioning set on "gs://$bucketName"
    if ($LASTEXITCODE -eq 0) {
        Write-Success "Enabled versioning on bucket: $bucketName"
    }
}

# Function to enable required APIs
function Enable-APIs {
    param([string]$ProjectId)
    
    Write-Status "Enabling required Google Cloud APIs for project: $ProjectId"
    
    # Set the project
    gcloud config set project $ProjectId
    
    # List of APIs to enable
    $apis = @(
        "compute.googleapis.com",
        "cloudsql.googleapis.com", 
        "secretmanager.googleapis.com",
        "servicenetworking.googleapis.com",
        "vpcaccess.googleapis.com",
        "run.googleapis.com",
        "storage.googleapis.com",
        "iam.googleapis.com"
    )
    
    foreach ($api in $apis) {
        Write-Status "Enabling API: $api"
        gcloud services enable $api
    }
    
    Write-Success "All required APIs enabled"
}

# Function to create service account for GitHub Actions
function New-GitHubServiceAccount {
    param([string]$ProjectId)
    
    $saName = "github-actions"
    $saEmail = "$saName@$ProjectId.iam.gserviceaccount.com"
    
    Write-Status "Creating service account for GitHub Actions: $saEmail"
    
    # Check if service account exists
    $saExists = gcloud iam service-accounts describe $saEmail 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Warning "Service account $saEmail already exists"
    } else {
        gcloud iam service-accounts create $saName `
            --display-name="GitHub Actions" `
            --description="Service account for GitHub Actions CI/CD"
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Created service account: $saEmail"
        } else {
            Write-Error "Failed to create service account: $saEmail"
            exit 1
        }
    }
    
    # Grant necessary roles
    Write-Status "Granting roles to service account..."
    gcloud projects add-iam-policy-binding $ProjectId `
        --member="serviceAccount:$saEmail" `
        --role="roles/editor"
    
    gcloud projects add-iam-policy-binding $ProjectId `
        --member="serviceAccount:$saEmail" `
        --role="roles/secretmanager.admin"
    
    Write-Success "Granted roles to service account"
}

# Function to setup Workload Identity Federation
function Set-WorkloadIdentity {
    param([string]$ProjectId, [string]$GitHubRepo)
    
    Write-Status "Setting up Workload Identity Federation..."
    
    # Get project number
    $projectNumber = gcloud projects describe $ProjectId --format="value(projectNumber)"
    
    # Create Workload Identity Pool
    $poolName = "github-pool"
    $poolId = "projects/$projectNumber/locations/global/workloadIdentityPools/$poolName"
    
    $poolExists = gcloud iam workload-identity-pools describe $poolName --location="global" 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Warning "Workload Identity Pool $poolName already exists"
    } else {
        gcloud iam workload-identity-pools create $poolName `
            --location="global" `
            --display-name="GitHub Pool" `
            --description="Workload Identity Pool for GitHub Actions"
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Created Workload Identity Pool: $poolName"
        }
    }
    
    # Create Workload Identity Provider
    $providerName = "github-provider"
    $providerId = "$poolId/providers/$providerName"
    
    $providerExists = gcloud iam workload-identity-pools providers describe $providerName `
        --workload-identity-pool=$poolName `
        --location="global" 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Warning "Workload Identity Provider $providerName already exists"
    } else {
        gcloud iam workload-identity-pools providers create-oidc $providerName `
            --location="global" `
            --workload-identity-pool=$poolName `
            --display-name="GitHub Provider" `
            --attribute-mapping="google.subject=assertion.sub,attribute.repository=assertion.repository" `
            --issuer-uri="https://token.actions.githubusercontent.com"
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Created Workload Identity Provider: $providerName"
        }
    }
    
    # Allow GitHub Actions to impersonate the service account
    $saEmail = "github-actions@$ProjectId.iam.gserviceaccount.com"
    $principalSet = "principalSet://iam.googleapis.com/$poolId/attribute.repository/$GitHubRepo"
    
    Write-Status "Allowing GitHub Actions to impersonate service account..."
    gcloud iam service-accounts add-iam-policy-binding $saEmail `
        --role="roles/iam.workloadIdentityUser" `
        --member=$principalSet
    
    Write-Success "Workload Identity Federation setup completed"
    
    # Output the values needed for GitHub secrets
    Write-Host ""
    Write-Status "GitHub Secrets Configuration:"
    Write-Host "WIF_PROVIDER: $providerId"
    Write-Host "WIF_SERVICE_ACCOUNT: $saEmail"
    Write-Host ""
    Write-Warning "Add these values as secrets in your GitHub repository settings"
}

# Function to copy terraform.tfvars files
function Set-TerraformVars {
    Write-Status "Setting up Terraform variable files..."
    
    $environments = @("dev", "ppe", "prod")
    foreach ($env in $environments) {
        $exampleFile = "envs/$env/terraform.tfvars.example"
        $varsFile = "envs/$env/terraform.tfvars"
        
        if (Test-Path $varsFile) {
            Write-Warning "$varsFile already exists, skipping..."
        } else {
            Copy-Item $exampleFile $varsFile
            Write-Success "Created $varsFile from example"
        }
    }
}

# Main execution
Write-Host "🚀 Recrutr Infrastructure Setup Script" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Check prerequisites
Test-Prerequisites

# Get GitHub repository if not provided
if ([string]::IsNullOrEmpty($GitHubRepo)) {
    $GitHubRepo = Read-Host "GitHub repository (owner/repo)"
}

Write-Host ""
Write-Status "Setting up projects: $DevProject, $PpeProject, $ProdProject"

# Setup each project
$projects = @($DevProject, $PpeProject, $ProdProject)
foreach ($project in $projects) {
    Write-Host ""
    Write-Status "Setting up project: $project"
    
    # Create state bucket (only for dev project)
    if ($project -eq $DevProject) {
        New-StateBucket $project
    }
    
    # Enable APIs
    Enable-APIs $project
    
    # Create service account
    New-GitHubServiceAccount $project
}

# Setup Workload Identity Federation (only for dev project)
if (-not [string]::IsNullOrEmpty($GitHubRepo)) {
    Write-Host ""
    Set-WorkloadIdentity $DevProject $GitHubRepo
}

# Setup Terraform variables
Write-Host ""
Set-TerraformVars

Write-Host ""
Write-Success "Setup completed successfully!"
Write-Host ""
Write-Status "Next steps:"
Write-Host "1. Update the terraform.tfvars files with your specific values"
Write-Host "2. Add the GitHub secrets to your repository"
Write-Host "3. Deploy the development environment: cd envs/dev && terraform init && terraform apply"
Write-Host "4. Configure your DNS records to point to the load balancer IP"
Write-Host ""
