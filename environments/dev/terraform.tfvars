# ============================================================================
#  DEV environment values — committed to git (no secrets here!)
# ============================================================================
#  Notes:
#   - AWS credentials are NOT in this file. They come from env vars or
#     ~/.aws/credentials (see provider.tf).
#   - You MUST change bucket_name (globally unique) and ssh_public_key
#     before running `terraform apply`.
# ============================================================================

aws_region        = "us-east-1"
environment       = "dev"

# Network — dev gets its own non-overlapping CIDR
vpc_cidr          = "10.10.0.0/16"
subnet_cidr       = "10.10.1.0/24"
availability_zone = "us-east-1a"

# Compute — dev is cheap and small
ami_id            = "ami-0c7217cdde317cfec"   # Ubuntu 22.04 LTS in us-east-1
instance_type     = "t2.micro"                # free-tier eligible

# Storage — REPLACE the bucket name with something globally unique
bucket_name       = "REPLACE-ME-yourname-myapp-dev"

# SSH key — REPLACE with your real public key (cat ~/.ssh/id_rsa.pub)
ssh_public_key    = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIMdK/snDBYnyS/az/O7pvZFAXx0+oQwhjkVUwKkH/2Q replace-me@example.com"

# Lock SSH to your IP in stage/prod; dev can stay open while learning
allowed_ssh_cidrs = ["0.0.0.0/0"]
