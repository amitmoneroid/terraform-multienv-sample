variable "environment" {
  description = "Environment name (dev / stage / prod)"
  type        = string
}

variable "vpc_id" {
  description = "VPC where the security group lives"
  type        = string
}

variable "subnet_id" {
  description = "Subnet where the EC2 will be launched"
  type        = string
}

variable "ami_id" {
  description = "AMI ID — region specific! Ubuntu 22.04 LTS in us-east-1 = ami-0c7217cdde317cfec"
  type        = string
}

variable "instance_type" {
  description = "EC2 size (t2.micro / t2.small / t3.medium etc.)"
  type        = string
}

variable "ssh_public_key" {
  description = "Contents of your ~/.ssh/*.pub file"
  type        = string
}

variable "allowed_ssh_cidrs" {
  description = "CIDR blocks allowed to SSH in. Lock this down in prod!"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
