# Recrutr Shared Infrastructure Deployment

This repository contains Terraform configurations for deploying shared infrastructure components for the Recrutr SaaS product across multiple environments (dev, ppe, prod).

## Architecture Overview

The infrastructure is organized into modular components:

- **Network Module**: VPC, subnets, firewall rules, VPC connector, optional NAT
- **Load Balancer Module**: Global HTTPS load balancer with static IP and managed SSL certificates
- **Routing Module**: Serverless NEGs for Cloud Run services and URL map routing
- **SQL Module**: Cloud SQL MySQL instances with private IP and Secret Manager integration

## Repository Structure

```
rtr-shared-infra-deployment/
├── modules/
│   ├── network/          # VPC, subnets, firewall, SVPC connector, NAT
│   ├── lb/              # HTTPS LB, static IP, managed certs, URL map
│   ├── routing/         # Serverless NEGs, backend services, health checks
│   └── sql/             # Cloud SQL instances, database users, secrets
├── envs/
│   ├── dev/             # Development environment configuration
│   ├── ppe/             # Pre-production environment configuration
│   └── prod/            # Production environment configuration
└── .github/workflows/
    ├── tf-dev.yaml      # Automated deployment for dev
    ├── tf-ppe.yaml      # Manual deployment for PPE
    └── tf-prod.yaml     # Manual deployment for production
```

## Environments

### Development (dev)
- **Project**: `recrutr-dev`
- **Domains**: `dev.recrutr.in`, `*.dev.recrutr.in`
- **SQL**: Enabled with `db-f1-micro` instance
- **Deployment**: Automatic on push to `develop` branch

### Pre-Production (ppe)
- **Project**: `recrutr-ppe`
- **Domains**: `ppe.recrutr.in`, `*.ppe.recrutr.in`
- **SQL**: Disabled initially
- **Deployment**: Manual approval required

### Production (prod)
- **Project**: `recrutr-prod`
- **Domains**: `recrutr.in`, `*.recrutr.in`
- **SQL**: Disabled initially
- **Deployment**: Manual approval with confirmation required

## Quick Start

### Prerequisites

1. **GCP Projects**: Create the three GCP projects (`recrutr-dev`, `recrutr-ppe`, `recrutr-prod`)
2. **Terraform State Bucket**: Create a GCS bucket named `recrutr-terraform-state`
3. **Workload Identity Federation**: Set up OIDC for GitHub Actions
4. **Domain Setup**: Configure DNS for your domains

### Initial Setup

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd rtr-shared-infra-deployment
   ```

2. **Configure environment variables**:
   ```bash
   # Copy example files
   cp envs/dev/terraform.tfvars.example envs/dev/terraform.tfvars
   cp envs/ppe/terraform.tfvars.example envs/ppe/terraform.tfvars
   cp envs/prod/terraform.tfvars.example envs/prod/terraform.tfvars
   
   # Update project IDs and other values in each terraform.tfvars file
   ```

3. **Deploy development environment**:
   ```bash
   cd envs/dev
   terraform init
   terraform plan
   terraform apply
   ```

### GitHub Actions Setup

1. **Configure secrets** in your GitHub repository:
   - `WIF_PROVIDER`: Workload Identity Federation provider
   - `WIF_SERVICE_ACCOUNT`: Service account email for WIF

2. **Workload Identity Federation** setup:
   ```bash
   # Create service account
   gcloud iam service-accounts create github-actions \
     --display-name="GitHub Actions" \
     --description="Service account for GitHub Actions"
   
   # Grant necessary permissions
   gcloud projects add-iam-policy-binding recrutr-dev \
     --member="serviceAccount:github-actions@recrutr-dev.iam.gserviceaccount.com" \
     --role="roles/editor"
   
   # Create Workload Identity Pool
   gcloud iam workload-identity-pools create github-pool \
     --location="global" \
     --display-name="GitHub Pool"
   
   # Create Workload Identity Provider
   gcloud iam workload-identity-pools providers create-oidc github-provider \
     --location="global" \
     --workload-identity-pool="github-pool" \
     --display-name="GitHub Provider" \
     --attribute-mapping="google.subject=assertion.sub,attribute.repository=assertion.repository" \
     --issuer-uri="https://token.actions.githubusercontent.com"
   
   # Allow GitHub Actions to impersonate the service account
   gcloud iam service-accounts add-iam-policy-binding \
     --role="roles/iam.workloadIdentityUser" \
     --member="principalSet://iam.googleapis.com/projects/PROJECT_NUMBER/locations/global/workloadIdentityPools/github-pool/attribute.repository/YOUR_GITHUB_REPO" \
     github-actions@recrutr-dev.iam.gserviceaccount.com
   ```

## Usage

### Development Environment

The development environment deploys automatically when you push to the `develop` branch. Changes to the `envs/dev/` directory or any modules will trigger a deployment.

### PPE and Production Environments

For PPE and production environments, use the GitHub Actions workflow dispatch:

1. Go to the **Actions** tab in your GitHub repository
2. Select the appropriate workflow (`Terraform PPE Environment` or `Terraform Production Environment`)
3. Click **Run workflow**
4. Fill in the required parameters:
   - **Action**: Choose `plan` to preview changes or `apply` to deploy
   - **Reason**: Describe why you're deploying
   - **Confirmation**: For production, type "DEPLOY TO PRODUCTION" exactly

### Adding Cloud Run Services

When you deploy your Cloud Run services, update the routing configuration:

1. **Update terraform.tfvars** in the target environment:
   ```hcl
   auth_service_name = "auth-service"
   auth_service_url  = "https://auth-service-xxx-uc.a.run.app"
   ```

2. **Redeploy the infrastructure** to update the load balancer routing

### Enabling SQL in PPE/Production

To enable Cloud SQL in PPE or production:

1. **Update terraform.tfvars**:
   ```hcl
   sql_enabled = true
   ```

2. **Deploy the changes** using the appropriate workflow

## Module Details

### Network Module

Creates the foundational networking infrastructure:
- VPC with custom subnets
- Firewall rules for internal and external traffic
- Serverless VPC Connector for Cloud Run
- Optional Cloud NAT for egress traffic

### Load Balancer Module

Sets up the global HTTPS load balancer:
- Static IP address reservation
- Managed SSL certificates for your domains
- URL map with path-based routing
- HTTP to HTTPS redirect

### Routing Module

Manages Cloud Run service integration:
- Serverless Network Endpoint Groups (NEGs)
- Backend services with health checks
- URL map updates for service routing

### SQL Module

Provides database infrastructure:
- Cloud SQL MySQL instances with private IP
- Database and user creation
- Secret Manager integration for credentials
- Backup and maintenance configuration

## Security Considerations

- All Cloud SQL instances use private IP addresses
- Database credentials are stored in Secret Manager
- Workload Identity Federation eliminates the need for service account keys
- Firewall rules restrict traffic appropriately
- SSL certificates are automatically managed by Google

## Monitoring and Logging

- Load balancer access logs are enabled
- Cloud SQL insights and query logging are configured
- All resources include appropriate labels for monitoring

## Troubleshooting

### Common Issues

1. **SSL Certificate Provisioning**: Can take up to 60 minutes. Check certificate status in GCP Console.

2. **VPC Connector Issues**: Ensure the connector CIDR doesn't overlap with other networks.

3. **Terraform State**: Always use the GCS backend for state storage in production.

4. **Service Account Permissions**: Ensure the GitHub Actions service account has sufficient permissions.

### Getting Help

- Check the GitHub Actions logs for detailed error messages
- Review the Terraform plan output before applying changes
- Verify GCP project permissions and quotas

## Contributing

1. Make changes to the appropriate module or environment
2. Test in the development environment first
3. Create a pull request with a clear description
4. Ensure all Terraform validations pass
5. Get approval before merging to main branches

## License

This project is proprietary to Recrutr. All rights reserved.
