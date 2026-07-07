# terraform-bootstrap

One-time Terraform project to provision the remote backend infrastructure used by all other Terraform projects in this AWS environment.

## What this provisions

- S3 bucket — stores Terraform state files
- DynamoDB table — provides state locking and consistency checks
- KMS key — encrypts the S3 bucket at rest

## Prerequisites

- Terraform >= 1.8
- AWS CLI configured with credentials that have sufficient IAM permissions
- An existing AWS account and target region

## Usage

1. Copy and populate the variables:

   ```hcl
   # terraform.tfvars
   aws_region   = "us-east-1"
   project      = "myproject"
   environment  = "shared"
   ```

2. Initialise with a **local** backend (no remote state yet):

   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

3. Record the outputs — they are the backend configuration values for all downstream projects.

## Important

Do **not** store the state of this project remotely in the bucket it creates.  
Keep `terraform.tfstate` in a secure location (e.g. encrypted version control or a secrets manager).
