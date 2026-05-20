# ============================================================================
#  Provider — AWS region for DEV
# ============================================================================
#  Credentials are NEVER in this file. Pick ONE of:
#    1. Env vars:   export AWS_ACCESS_KEY_ID=...  AWS_SECRET_ACCESS_KEY=...
#    2. Shared file: ~/.aws/credentials profile
#    3. EC2 instance role (if running Terraform from inside AWS)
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
