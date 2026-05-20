# ============================================================================
#  PROD environment values — committed to git (no secrets here!)
# ============================================================================
#  Real prod would typically use even larger instances, an autoscaling group
#  instead of single EC2, multi-AZ subnets, etc. This is a teaching baseline.
# ============================================================================

aws_region        = "us-east-1"
environment       = "prod"

# Network — prod CIDR doesn't overlap dev/stage (dev=10.10, stage=10.20, prod=10.30)
vpc_cidr          = "10.30.0.0/16"
subnet_cidr       = "10.30.1.0/24"
availability_zone = "us-east-1a"

# Compute — prod is bigger
ami_id            = "ami-0c7217cdde317cfec"
instance_type     = "t3.medium"

# Storage
bucket_name       = "REPLACE-ME-yourname-myapp-prod"

# SSH key
ssh_public_key    = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIMdK/snDBYnyS/az/O7pvZFAXx0+oQwhjkVUwKkH/2Q replace-me@example.com"

# LOCK DOWN: only your office/VPN IPs should reach prod SSH
allowed_ssh_cidrs = ["203.0.113.0/24"]   # ← REPLACE with your real CIDR
