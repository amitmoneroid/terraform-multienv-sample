# ============================================================================
#  Remote state backend for DEV — COMMENTED OUT until you create the bucket
# ============================================================================
#  Phase 1 (start here): leave commented. Terraform uses LOCAL state in
#                        this folder (terraform.tfstate).
#
#  Phase 2 (when ready): uncomment, replace placeholders with real values,
#                        then run:   terraform init -migrate-state
#
#  IMPORTANT:
#    - Each environment MUST use a DIFFERENT bucket OR a different `key`.
#      Mixing state files = disaster.
#    - The bucket + dynamodb table must EXIST before init can read them.
#    - Backend config cannot use variables — values must be hard-coded strings.
# ============================================================================

# terraform {
#   backend "s3" {
#     bucket         = "REPLACE-yourname-tfstate-dev"
#     key            = "terraform.tfstate"
#     region         = "us-east-1"
#     dynamodb_table = "terraform-state-lock"
#     encrypt        = true
#   }
# }
