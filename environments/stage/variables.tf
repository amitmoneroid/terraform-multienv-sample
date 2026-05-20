variable "aws_region" {
  description = "AWS region for this environment"
  type        = string
}

variable "environment" {
  description = "Environment name (stage)"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
}

variable "subnet_cidr" {
  description = "Public subnet CIDR"
  type        = string
}

variable "availability_zone" {
  description = "AZ for the public subnet"
  type        = string
}

variable "ami_id" {
  description = "AMI ID (region-specific)"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance size"
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key content (~/.ssh/*.pub)"
  type        = string
}

variable "allowed_ssh_cidrs" {
  description = "CIDRs allowed to SSH"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "bucket_name" {
  description = "Globally-unique S3 bucket name"
  type        = string
}
