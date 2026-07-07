# -----------------------------------------------------------------------------
# versions.tf
#
# Defines the required Terraform version and provider versions.
# Pinning provider versions ensures consistent deployments across
# developer workstations and CI/CD pipelines.
# -----------------------------------------------------------------------------

terraform {
  required_version = ">= 1.8.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}