# ============================================================================
#  Provider — AWS region for STAGE
# ============================================================================
#  Same provider config as dev/prod. Credentials come from env vars or
#  ~/.aws/credentials — NEVER hard-code them here.
# ============================================================================

terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}
