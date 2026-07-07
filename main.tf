# main.tf
# -----------------------------------------------------------------------------
# Provisions the Terraform remote backend infrastructure:
#
#   - S3 Bucket
#       Stores Terraform state files for downstream Terraform projects.
#
#   - DynamoDB Table
#       Provides Terraform state locking to prevent concurrent state updates.
#
# Security Features:
#
#   - S3 versioning enabled
#   - S3 server-side encryption enabled
#   - Public access blocked
#   - Bucket ownership enforced
#   - Resource deletion protection enabled
#
# -----------------------------------------------------------------------------

# -----------------------------------------------------------------------------
# Data Sources
# -----------------------------------------------------------------------------

# Retrieves the current AWS account ID.
# Used to create a globally unique S3 bucket name.
data "aws_caller_identity" "current" {}


# -----------------------------------------------------------------------------
# Locals
# -----------------------------------------------------------------------------

locals {

  # Resource naming prefix.
  # Example:
  # terraform-bootstrap-dev
  name_prefix = "${var.project_name}-${var.environment}"


  # S3 bucket name.
  # Example:
  # terraform-bootstrap-dev-123456789012-state
  bucket_name = "${local.name_prefix}-${data.aws_caller_identity.current.account_id}-state"


  # DynamoDB lock table name.
  # Example:
  # terraform-bootstrap-dev-locks
  lock_table_name = "${local.name_prefix}-locks"


  # Common resource tags.
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }

}


# -----------------------------------------------------------------------------
# S3 Bucket - Terraform Remote State Storage
# -----------------------------------------------------------------------------

resource "aws_s3_bucket" "terraform_state" {

  bucket = local.bucket_name

  # Prevent Terraform destroy from deleting the state bucket.
  # Terraform state is critical infrastructure.
  force_destroy = false


  lifecycle {

    # Protect the bucket from accidental deletion.
    prevent_destroy = true

  }


  tags = local.common_tags
}


# -----------------------------------------------------------------------------
# S3 Bucket Ownership Controls
# -----------------------------------------------------------------------------

resource "aws_s3_bucket_ownership_controls" "terraform_state" {

  bucket = aws_s3_bucket.terraform_state.id


  rule {

    # Disables ACL usage.
    # Bucket owner automatically owns all objects.
    object_ownership = "BucketOwnerEnforced"

  }

}


# -----------------------------------------------------------------------------
# S3 Public Access Block
# -----------------------------------------------------------------------------

resource "aws_s3_bucket_public_access_block" "terraform_state" {

  bucket = aws_s3_bucket.terraform_state.id


  block_public_acls = true

  block_public_policy = true

  ignore_public_acls = true

  restrict_public_buckets = true

}


# -----------------------------------------------------------------------------
# S3 Versioning
# -----------------------------------------------------------------------------

resource "aws_s3_bucket_versioning" "terraform_state" {

  bucket = aws_s3_bucket.terraform_state.id


  versioning_configuration {

    status = "Enabled"

  }

}


# -----------------------------------------------------------------------------
# S3 Server Side Encryption
# -----------------------------------------------------------------------------

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {

  bucket = aws_s3_bucket.terraform_state.id


  rule {

    apply_server_side_encryption_by_default {

      # AWS managed S3 encryption key.
      sse_algorithm = "AES256"

    }

  }

}


# -----------------------------------------------------------------------------
# DynamoDB Table - Terraform State Locking
# -----------------------------------------------------------------------------

resource "aws_dynamodb_table" "terraform_locks" {

  name = local.lock_table_name


  # Pay only for requests.
  # Suitable for Terraform state locking.
  billing_mode = "PAY_PER_REQUEST"


  # Terraform backend requires LockID as partition key.
  hash_key = "LockID"


  attribute {

    name = "LockID"

    type = "S"

  }


  lifecycle {

    # Prevent accidental deletion of lock table.
    prevent_destroy = true

  }


  tags = local.common_tags

}