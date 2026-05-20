# ============================================================================
#  Remote state backend for PROD — REQUIRED in real prod use
# ============================================================================
#  PROD state MUST live in a separate, encrypted, versioned S3 bucket
#  with strict IAM. Don't share the dev/stage bucket.
#
#  Recommended bucket settings (set ONCE manually, not via this Terraform):
#    - Bucket versioning ENABLED  → ability to roll state back
#    - Default encryption (AES256 or KMS)
#    - Block ALL public access
#    - Strict IAM policy: only the prod deploy role can read/write
# ============================================================================

# terraform {
#   backend "s3" {
#     bucket         = "REPLACE-yourname-tfstate-prod"
#     key            = "terraform.tfstate"
#     region         = "us-east-1"
#     dynamodb_table = "terraform-state-lock-prod"
#     encrypt        = true
#   }
# }
