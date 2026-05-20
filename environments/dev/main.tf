# ============================================================================
#  DEV environment — calls the shared modules with DEV-specific values
# ============================================================================
#  Read top-to-bottom:
#    1. network   — creates VPC + IGW + subnet + route table for dev
#    2. ec2       — creates SG + key + EC2 inside dev's network
#    3. s3        — creates a dev S3 bucket (versioning OFF, force_destroy ON)
#
#  The modules are SHARED with stage and prod. Only inputs differ per env.
# ============================================================================

module "network" {
  source = "../../modules/network"

  environment       = var.environment
  vpc_cidr          = var.vpc_cidr
  subnet_cidr       = var.subnet_cidr
  availability_zone = var.availability_zone
}

module "ec2" {
  source = "../../modules/ec2"

  environment       = var.environment
  vpc_id            = module.network.vpc_id
  subnet_id         = module.network.public_subnet_id
  ami_id            = var.ami_id
  instance_type     = var.instance_type
  ssh_public_key    = var.ssh_public_key
  allowed_ssh_cidrs = var.allowed_ssh_cidrs
}

module "s3" {
  source = "../../modules/s3"

  environment        = var.environment
  bucket_name        = var.bucket_name
  versioning_enabled = false   # dev: cheap, throwaway
  force_destroy      = true    # dev: let terraform destroy wipe non-empty bucket
}

# ─── Outputs ────────────────────────────────────────────────────────────────

output "web_url" {
  description = "Open this in your browser after apply"
  value       = "http://${module.ec2.public_ip}"
}

output "ssh_command" {
  description = "SSH command (replace key path)"
  value       = "ssh -i ~/.ssh/aws-demo ubuntu@${module.ec2.public_dns}"
}

output "bucket_name" {
  description = "The S3 bucket created"
  value       = module.s3.bucket_id
}
