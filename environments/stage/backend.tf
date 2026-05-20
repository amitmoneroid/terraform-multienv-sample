# ============================================================================
#  Remote state backend for STAGE — COMMENTED OUT until you create the bucket
# ============================================================================
#  Must point at a DIFFERENT bucket (or key) than dev and prod.
#  Mixing state files across environments = real disaster (resources from
#  one env get destroyed when you apply another).
# ============================================================================

# terraform {
#   backend "s3" {
#     bucket         = "REPLACE-yourname-tfstate-stage"
#     key            = "terraform.tfstate"
#     region         = "us-east-1"
#     dynamodb_table = "terraform-state-lock"
#     encrypt        = true
#   }
# }
