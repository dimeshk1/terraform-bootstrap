# outputs.tf
# -----------------------------------------------------------------------------
# Outputs expose values required by downstream Terraform projects.
#
# These values will be used when configuring the remote backend
# in terraform-platform.
# -----------------------------------------------------------------------------

output "terraform_state_bucket_name" {
  description = "S3 bucket name used for Terraform remote state storage."
  value       = aws_s3_bucket.terraform_state.bucket
}


output "terraform_state_bucket_arn" {
  description = "ARN of the Terraform state S3 bucket."
  value       = aws_s3_bucket.terraform_state.arn
}


output "terraform_lock_table_name" {
  description = "DynamoDB table name used for Terraform state locking."
  value       = aws_dynamodb_table.terraform_locks.name
}


output "terraform_lock_table_arn" {
  description = "ARN of the DynamoDB Terraform lock table."
  value       = aws_dynamodb_table.terraform_locks.arn
}