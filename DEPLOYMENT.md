# Recrutr Infrastructure Deployment Guide

This guide provides step-by-step instructions for deploying the Recrutr shared infrastructure across all environments.

## Prerequisites

Before starting the deployment, ensure you have:

1. **Google Cloud CLI** installed and authenticated
2. **Terraform** >= 1.0 installed
3. **Three GCP projects** created:
   - `recrutr-dev` (development)
   - `recrutr-ppe` (pre-production) 
   - `recrutr-prod` (production)
4. **Domain ownership** for:
   - `dev.recrutr.in` and `*.dev.recrutr.in`
   - `ppe.recrutr.in` and `*.ppe.recrutr.in`
   - `recrutr.in` and `*.recrutr.in`

## Initial Setup

### 1. Run the Setup Script

Use the provided setup script to configure your GCP projects:

**On Linux/macOS:**
```bash
./scripts/setup.sh
```

**On Windows:**
```powershell
.\scripts\setup.ps1
```

The script will:
- Create a GCS bucket for Terraform state
- Enable required Google Cloud APIs
- Create service accounts for GitHub Actions
- Set up Workload Identity Federation
- Copy terraform.tfvars example files

### 2. Configure Terraform Variables

Update the `terraform.tfvars` files in each environment directory:

```bash
# Update project IDs and other values
vim envs/dev/terraform.tfvars
vim envs/ppe/terraform.tfvars  
vim envs/prod/terraform.tfvars
```

Key values to update:
- `project_id`: Your actual GCP project ID
- `ssl_domains`: Your actual domain names
- Any other environment-specific configurations

### 3. Configure GitHub Secrets

Add the following secrets to your GitHub repository:

- `WIF_PROVIDER`: Workload Identity Federation provider (from setup script output)
- `WIF_SERVICE_ACCOUNT`: Service account email (from setup script output)

## Deployment Process

### Development Environment (Automatic)

The development environment deploys automatically when you push to the `develop` branch.

1. **Make changes** to the infrastructure code
2. **Commit and push** to the `develop` branch
3. **Monitor** the GitHub Actions workflow
4. **Verify** the deployment in the GCP Console

### PPE Environment (Manual)

For pre-production deployments:

1. **Go to GitHub Actions** in your repository
2. **Select** "Terraform PPE Environment" workflow
3. **Click** "Run workflow"
4. **Fill in parameters**:
   - Action: `plan` (to preview) or `apply` (to deploy)
   - Reason: Describe why you're deploying
5. **Review** the plan output
6. **Run apply** if the plan looks correct

### Production Environment (Manual with Confirmation)

For production deployments:

1. **Go to GitHub Actions** in your repository
2. **Select** "Terraform Production Environment" workflow
3. **Click** "Run workflow"
4. **Fill in parameters**:
   - Action: `plan` (to preview) or `apply` (to deploy)
   - Reason: Describe why you're deploying
   - Confirmation: Type "DEPLOY TO PRODUCTION" exactly
5. **Review** the plan output carefully
6. **Run apply** only after thorough review

## Manual Deployment (Alternative)

If you prefer to deploy manually without GitHub Actions:

### 1. Initialize Terraform

```bash
cd envs/dev
terraform init
```

### 2. Plan the Deployment

```bash
terraform plan
```

### 3. Apply the Changes

```bash
terraform apply
```

### 4. Repeat for Other Environments

```bash
cd ../ppe
terraform init
terraform plan
terraform apply

cd ../prod
terraform init
terraform plan
terraform apply
```

## Post-Deployment Configuration

### 1. DNS Configuration

After deployment, configure your DNS records:

1. **Get the load balancer IP** from Terraform outputs:
   ```bash
   terraform output load_balancer_ip
   ```

2. **Create A records** pointing to the load balancer IP:
   - `dev.recrutr.in` → Load Balancer IP
   - `ppe.recrutr.in` → Load Balancer IP
   - `recrutr.in` → Load Balancer IP

3. **Create CNAME records** for wildcard subdomains:
   - `*.dev.recrutr.in` → `dev.recrutr.in`
   - `*.ppe.recrutr.in` → `ppe.recrutr.in`
   - `*.recrutr.in` → `recrutr.in`

### 2. SSL Certificate Verification

SSL certificates are automatically provisioned, but this can take up to 60 minutes:

1. **Check certificate status** in GCP Console:
   - Go to Network Services → Load Balancing
   - Click on your load balancer
   - Check SSL certificate status

2. **Verify domains** are accessible via HTTPS

### 3. Cloud Run Service Integration

When you deploy your Cloud Run services:

1. **Update terraform.tfvars** with service information:
   ```hcl
   auth_service_name = "auth-service"
   auth_service_url  = "https://auth-service-xxx-uc.a.run.app"
   ```

2. **Redeploy infrastructure** to update routing:
   ```bash
   terraform apply
   ```

## Monitoring and Maintenance

### 1. Infrastructure Monitoring

- **Load Balancer**: Monitor in GCP Console → Network Services
- **Cloud SQL**: Monitor in GCP Console → SQL
- **VPC Connector**: Monitor in GCP Console → Serverless VPC Access

### 2. Log Analysis

- **Load Balancer Logs**: Available in Cloud Logging
- **Cloud SQL Logs**: Query logs and error logs
- **Terraform State**: Stored in GCS bucket with versioning

### 3. Regular Maintenance

- **Review** infrastructure costs monthly
- **Update** Terraform and provider versions quarterly
- **Rotate** database passwords annually
- **Monitor** SSL certificate expiration

## Troubleshooting

### Common Issues

#### SSL Certificate Not Provisioning

**Symptoms**: Certificate shows "PROVISIONING" status for >60 minutes

**Solutions**:
1. Verify DNS records are correctly configured
2. Check domain ownership in Google Search Console
3. Ensure domains are accessible via HTTP

#### VPC Connector Issues

**Symptoms**: Cloud Run services can't connect to VPC resources

**Solutions**:
1. Check VPC connector status in GCP Console
2. Verify firewall rules allow traffic
3. Ensure Cloud Run services are in the same region

#### Terraform State Issues

**Symptoms**: Terraform plan shows unexpected changes

**Solutions**:
1. Check if resources were modified outside Terraform
2. Verify state file is not corrupted
3. Use `terraform refresh` to sync state

#### GitHub Actions Authentication

**Symptoms**: Workflow fails with authentication errors

**Solutions**:
1. Verify Workload Identity Federation is configured
2. Check GitHub secrets are correctly set
3. Ensure service account has required permissions

### Getting Help

1. **Check logs** in GitHub Actions or GCP Console
2. **Review** Terraform plan output for details
3. **Consult** GCP documentation for specific services
4. **Contact** your team's infrastructure lead

## Security Considerations

### 1. Access Control

- **Service accounts** have minimal required permissions
- **Workload Identity Federation** eliminates service account keys
- **Terraform state** is encrypted and versioned

### 2. Network Security

- **Private IP** for Cloud SQL instances
- **Firewall rules** restrict traffic appropriately
- **VPC** isolates environments

### 3. Secrets Management

- **Database credentials** stored in Secret Manager
- **SSL certificates** automatically managed
- **No hardcoded secrets** in Terraform code

## Cost Optimization

### 1. Development Environment

- **Small instance sizes** for non-production workloads
- **Regional availability** for cost savings
- **Automatic scaling** for VPC connector

### 2. Production Environment

- **Appropriate instance sizes** for production workloads
- **Regional availability** for high availability
- **Monitoring** for cost optimization opportunities

### 3. Resource Cleanup

- **Regular review** of unused resources
- **Environment-specific** resource sizing
- **Automated cleanup** where possible

## Backup and Recovery

### 1. Terraform State

- **GCS bucket** with versioning enabled
- **Regular backups** of state files
- **State locking** prevents concurrent modifications

### 2. Cloud SQL

- **Automated backups** configured
- **Point-in-time recovery** enabled
- **Cross-region backup** for production

### 3. Infrastructure as Code

- **Git repository** serves as infrastructure backup
- **Tagged releases** for rollback capability
- **Documentation** for recovery procedures

## Next Steps

After successful deployment:

1. **Deploy your application services** to Cloud Run
2. **Configure monitoring and alerting**
3. **Set up CI/CD pipelines** for your applications
4. **Implement backup and disaster recovery** procedures
5. **Train your team** on infrastructure management

For questions or issues, refer to the main README.md or contact your infrastructure team.
