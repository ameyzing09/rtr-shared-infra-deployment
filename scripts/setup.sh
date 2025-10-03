#!/bin/bash

# Recrutr Infrastructure Setup Script
# This script helps set up the initial infrastructure for Recrutr

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    if ! command_exists terraform; then
        print_error "Terraform is not installed. Please install Terraform >= 1.0"
        exit 1
    fi
    
    if ! command_exists gcloud; then
        print_error "Google Cloud SDK is not installed. Please install gcloud CLI"
        exit 1
    fi
    
    print_success "Prerequisites check passed"
}

# Function to create GCS bucket for Terraform state
create_state_bucket() {
    local project_id=$1
    local bucket_name="recrutr-terraform-state"
    
    print_status "Creating Terraform state bucket: $bucket_name"
    
    # Check if bucket exists
    if gsutil ls -b gs://$bucket_name >/dev/null 2>&1; then
        print_warning "Bucket $bucket_name already exists"
    else
        gsutil mb -p $project_id gs://$bucket_name
        print_success "Created bucket: $bucket_name"
    fi
    
    # Enable versioning
    gsutil versioning set on gs://$bucket_name
    print_success "Enabled versioning on bucket: $bucket_name"
}

# Function to enable required APIs
enable_apis() {
    local project_id=$1
    
    print_status "Enabling required Google Cloud APIs for project: $project_id"
    
    # Set the project
    gcloud config set project $project_id
    
    # List of APIs to enable
    apis=(
        "compute.googleapis.com"
        "cloudsql.googleapis.com"
        "secretmanager.googleapis.com"
        "servicenetworking.googleapis.com"
        "vpcaccess.googleapis.com"
        "run.googleapis.com"
        "storage.googleapis.com"
        "iam.googleapis.com"
    )
    
    for api in "${apis[@]}"; do
        print_status "Enabling API: $api"
        gcloud services enable $api
    done
    
    print_success "All required APIs enabled"
}

# Function to create service account for GitHub Actions
create_github_service_account() {
    local project_id=$1
    local sa_name="github-actions"
    local sa_email="$sa_name@$project_id.iam.gserviceaccount.com"
    
    print_status "Creating service account for GitHub Actions: $sa_email"
    
    # Check if service account exists
    if gcloud iam service-accounts describe $sa_email >/dev/null 2>&1; then
        print_warning "Service account $sa_email already exists"
    else
        gcloud iam service-accounts create $sa_name \
            --display-name="GitHub Actions" \
            --description="Service account for GitHub Actions CI/CD"
        print_success "Created service account: $sa_email"
    fi
    
    # Grant necessary roles
    print_status "Granting roles to service account..."
    gcloud projects add-iam-policy-binding $project_id \
        --member="serviceAccount:$sa_email" \
        --role="roles/editor"
    
    gcloud projects add-iam-policy-binding $project_id \
        --member="serviceAccount:$sa_email" \
        --role="roles/secretmanager.admin"
    
    print_success "Granted roles to service account"
}

# Function to setup Workload Identity Federation
setup_workload_identity() {
    local project_id=$1
    local github_repo=$2
    
    print_status "Setting up Workload Identity Federation..."
    
    # Get project number
    local project_number=$(gcloud projects describe $project_id --format="value(projectNumber)")
    
    # Create Workload Identity Pool
    local pool_name="github-pool"
    local pool_id="projects/$project_number/locations/global/workloadIdentityPools/$pool_name"
    
    if gcloud iam workload-identity-pools describe $pool_name --location="global" >/dev/null 2>&1; then
        print_warning "Workload Identity Pool $pool_name already exists"
    else
        gcloud iam workload-identity-pools create $pool_name \
            --location="global" \
            --display-name="GitHub Pool" \
            --description="Workload Identity Pool for GitHub Actions"
        print_success "Created Workload Identity Pool: $pool_name"
    fi
    
    # Create Workload Identity Provider
    local provider_name="github-provider"
    local provider_id="$pool_id/providers/$provider_name"
    
    if gcloud iam workload-identity-pools providers describe $provider_name \
        --workload-identity-pool=$pool_name \
        --location="global" >/dev/null 2>&1; then
        print_warning "Workload Identity Provider $provider_name already exists"
    else
        gcloud iam workload-identity-pools providers create-oidc $provider_name \
            --location="global" \
            --workload-identity-pool=$pool_name \
            --display-name="GitHub Provider" \
            --attribute-mapping="google.subject=assertion.sub,attribute.repository=assertion.repository" \
            --issuer-uri="https://token.actions.githubusercontent.com"
        print_success "Created Workload Identity Provider: $provider_name"
    fi
    
    # Allow GitHub Actions to impersonate the service account
    local sa_email="github-actions@$project_id.iam.gserviceaccount.com"
    local principal_set="principalSet://iam.googleapis.com/$pool_id/attribute.repository/$github_repo"
    
    print_status "Allowing GitHub Actions to impersonate service account..."
    gcloud iam service-accounts add-iam-policy-binding $sa_email \
        --role="roles/iam.workloadIdentityUser" \
        --member="$principal_set"
    
    print_success "Workload Identity Federation setup completed"
    
    # Output the values needed for GitHub secrets
    echo ""
    print_status "GitHub Secrets Configuration:"
    echo "WIF_PROVIDER: $provider_id"
    echo "WIF_SERVICE_ACCOUNT: $sa_email"
    echo ""
    print_warning "Add these values as secrets in your GitHub repository settings"
}

# Function to copy terraform.tfvars files
setup_terraform_vars() {
    print_status "Setting up Terraform variable files..."
    
    for env in dev ppe prod; do
        local example_file="envs/$env/terraform.tfvars.example"
        local vars_file="envs/$env/terraform.tfvars"
        
        if [ -f "$vars_file" ]; then
            print_warning "$vars_file already exists, skipping..."
        else
            cp "$example_file" "$vars_file"
            print_success "Created $vars_file from example"
        fi
    done
}

# Main function
main() {
    echo "🚀 Recrutr Infrastructure Setup Script"
    echo "======================================"
    echo ""
    
    # Check prerequisites
    check_prerequisites
    
    # Get project information
    echo "Please provide the following information:"
    read -p "Development project ID (recrutr-dev): " dev_project
    dev_project=${dev_project:-recrutr-dev}
    
    read -p "PPE project ID (recrutr-ppe): " ppe_project
    ppe_project=${ppe_project:-recrutr-ppe}
    
    read -p "Production project ID (recrutr-prod): " prod_project
    prod_project=${prod_project:-recrutr-prod}
    
    read -p "GitHub repository (owner/repo): " github_repo
    
    echo ""
    print_status "Setting up projects: $dev_project, $ppe_project, $prod_project"
    
    # Setup each project
    for project in "$dev_project" "$ppe_project" "$prod_project"; do
        echo ""
        print_status "Setting up project: $project"
        
        # Create state bucket (only for dev project)
        if [ "$project" = "$dev_project" ]; then
            create_state_bucket "$project"
        fi
        
        # Enable APIs
        enable_apis "$project"
        
        # Create service account
        create_github_service_account "$project"
    done
    
    # Setup Workload Identity Federation (only for dev project)
    if [ -n "$github_repo" ]; then
        echo ""
        setup_workload_identity "$dev_project" "$github_repo"
    fi
    
    # Setup Terraform variables
    echo ""
    setup_terraform_vars
    
    echo ""
    print_success "Setup completed successfully!"
    echo ""
    print_status "Next steps:"
    echo "1. Update the terraform.tfvars files with your specific values"
    echo "2. Add the GitHub secrets to your repository"
    echo "3. Deploy the development environment: cd envs/dev && terraform init && terraform apply"
    echo "4. Configure your DNS records to point to the load balancer IP"
    echo ""
}

# Run main function
main "$@"
