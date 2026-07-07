# variables.tf
# -----------------------------------------------------------------------------
# Input variables for the Terraform bootstrap project.
#
# This project provisions the remote Terraform backend infrastructure
# (S3 bucket and DynamoDB table).
# -----------------------------------------------------------------------------

variable "aws_profile" {
  description = "AWS CLI profile used to authenticate with AWS."
  type        = string
}

variable "aws_region" {
  description = "AWS region where the backend infrastructure will be created."
  type        = string
}

variable "project_name" {
  description = "Project name used for naming and tagging AWS resources."
  type        = string

  validation {
    condition     = length(var.project_name) > 2
    error_message = "Project name must contain at least 3 characters."
  }
}

variable "environment" {
  description = "Deployment environment (e.g. dev, qa, stage, prod)."
  type        = string
  default     = "dev"

  validation {
    condition = contains(
      ["dev", "qa", "stage", "prod"],
      var.environment
    )
    error_message = "Environment must be one of: dev, qa, stage, prod."
  }
}