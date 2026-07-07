# providers.tf
# Configures the AWS provider.
# Credentials are sourced from the environment (AWS CLI profile, env vars, or IAM role).
# Never hardcode credentials here.

provider "aws" {
  profile = var.aws_profile
  region  = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}
