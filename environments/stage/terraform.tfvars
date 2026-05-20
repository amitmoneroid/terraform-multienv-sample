# ============================================================================
#  STAGE environment values — committed to git (no secrets here!)
# ============================================================================

aws_region        = "us-east-1"
environment       = "stage"

# Network — stage gets its own NON-overlapping CIDR (dev = 10.10, stage = 10.20)
vpc_cidr          = "10.20.0.0/16"
subnet_cidr       = "10.20.1.0/24"
availability_zone = "us-east-1a"

# Compute — stage is mid-sized
ami_id            = "ami-0c7217cdde317cfec"
instance_type     = "t2.small"

# Storage
bucket_name       = "REPLACE-ME-yourname-myapp-stage"

# SSH key
ssh_public_key    = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIMdK/snDBYnyS/az/O7pvZFAXx0+oQwhjkVUwKkH/2Q replace-me@example.com"

# Lock down SSH — stage should be office-IP-only in real use
allowed_ssh_cidrs = ["0.0.0.0/0"]
