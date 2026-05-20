variable "environment" {
  description = "Environment name (dev / stage / prod) — used as name prefix and tag"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC (e.g. 10.10.0.0/16)"
  type        = string
}

variable "subnet_cidr" {
  description = "CIDR block for the public subnet (must be inside vpc_cidr)"
  type        = string
}

variable "availability_zone" {
  description = "AZ for the public subnet (e.g. us-east-1a)"
  type        = string
}
