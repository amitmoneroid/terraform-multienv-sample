# ============================================================================
#  PROD environment — calls the shared modules with PROD-specific values
# ============================================================================
#  Compared to dev/stage:
#    - Bigger instance type
#    - 10.30.x.x CIDR (no overlap with dev/stage so VPC peering is possible)
#    - S3 versioning ON, force_destroy OFF (safety: destroy refuses on non-empty bucket)
#    - In real org: SEPARATE AWS account, see provider.tf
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
  versioning_enabled = true     # prod: ALWAYS versioned
  force_destroy      = false    # prod: SAFETY — destroy refuses on non-empty bucket
}

# ─── Outputs ────────────────────────────────────────────────────────────────

output "web_url" {
  description = "Public URL of the web server"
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
