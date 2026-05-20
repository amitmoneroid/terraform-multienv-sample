# ============================================================================
#  Provider — AWS region for PROD
# ============================================================================
#  In a real org, PROD often uses a SEPARATE AWS ACCOUNT than dev/stage.
#  You'd typically assume a cross-account role here. Example:
#
#    provider "aws" {
#      region = var.aws_region
#      assume_role { role_arn = "arn:aws:iam::PROD_ACCOUNT_ID:role/TerraformProd" }
#    }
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
