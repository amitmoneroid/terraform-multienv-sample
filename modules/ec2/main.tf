# ============================================================================
#  Module: ec2
# ============================================================================
#  Creates: Security Group + ingress/egress rules + Key Pair + EC2 instance
#           with user_data installing nginx.
#
#  Inputs : environment, vpc_id, subnet_id, ami_id, instance_type,
#           ssh_public_key, allowed_ssh_cidrs
#  Outputs: instance_id, public_ip, public_dns
# ============================================================================

resource "aws_security_group" "this" {
  name        = "${var.environment}-web-sg"
  description = "Web SG for ${var.environment} — allows SSH + HTTP"
  vpc_id      = var.vpc_id

  tags = {
    Name        = "${var.environment}-web-sg"
    Environment = var.environment
  }
}

resource "aws_security_group_rule" "ssh_in" {
  security_group_id = aws_security_group.this.id
  type              = "ingress"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = var.allowed_ssh_cidrs
  description       = "SSH ingress"
}

resource "aws_security_group_rule" "http_in" {
  security_group_id = aws_security_group.this.id
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "HTTP from anywhere"
}

resource "aws_security_group_rule" "all_out" {
  security_group_id = aws_security_group.this.id
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "All outbound"
}

resource "aws_key_pair" "this" {
  key_name   = "${var.environment}-key"
  public_key = var.ssh_public_key
}

resource "aws_instance" "this" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.this.id]
  key_name                    = aws_key_pair.this.key_name
  associate_public_ip_address = true

  user_data = <<-EOF
              #!/bin/bash
              apt-get update -y
              apt-get install -y nginx
              INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)
              cat > /var/www/html/index.html <<HTML
              <!DOCTYPE html>
              <html><head><title>${var.environment}</title></head>
              <body style="font-family:sans-serif;text-align:center;padding:50px;">
                <h1>Hello from ${var.environment}!</h1>
                <p>Instance ID: <code>$INSTANCE_ID</code></p>
              </body></html>
              HTML
              systemctl restart nginx
              EOF

  tags = {
    Name        = "${var.environment}-web"
    Environment = var.environment
  }
}
