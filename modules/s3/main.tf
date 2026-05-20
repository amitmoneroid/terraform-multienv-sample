# ============================================================================
#  Module: s3
# ============================================================================
#  Creates: an S3 bucket with optional versioning + public-access-block.
#           A 'force_destroy' toggle lets dev/stage be torn down cleanly,
#           while prod can refuse to delete non-empty buckets.
#
#  Inputs : bucket_name, environment, versioning_enabled, force_destroy
#  Outputs: bucket_id, bucket_arn, bucket_domain_name
# ============================================================================

resource "aws_s3_bucket" "this" {
  bucket        = var.bucket_name
  force_destroy = var.force_destroy

  tags = {
    Name        = var.bucket_name
    Environment = var.environment
  }
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id

  versioning_configuration {
    status = var.versioning_enabled ? "Enabled" : "Disabled"
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
