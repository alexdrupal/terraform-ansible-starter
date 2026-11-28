# Example workload: one Ubuntu EC2 instance in the default VPC, reachable over
# SSH from var.allowed_cidr. Replace or extend this file for your project.

resource "tls_private_key" "ssh" {
  algorithm = "ED25519"
}

resource "aws_key_pair" "ssh" {
  key_name   = local.name
  public_key = tls_private_key.ssh.public_key_openssh

  tags = {
    Name = local.name
  }
}

resource "local_sensitive_file" "ssh_private_key" {
  content         = tls_private_key.ssh.private_key_openssh
  filename        = "${path.module}/keys/id_ed25519"
  file_permission = "0600"
}

resource "aws_security_group" "server" {
  name        = local.name
  description = "Security group for ${local.name}"

  tags = {
    Name = local.name
  }
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.server.id

  description = "SSH from administrator"
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
  cidr_ipv4   = var.allowed_cidr
}

resource "aws_vpc_security_group_egress_rule" "all" {
  count = var.allow_outbound ? 1 : 0

  security_group_id = aws_security_group.server.id

  description = "Allow all outbound traffic"
  ip_protocol = "-1"
  cidr_ipv4   = "0.0.0.0/0"
}

resource "aws_instance" "server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.ssh.key_name
  vpc_security_group_ids = [aws_security_group.server.id]

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = "gp3"
    encrypted   = true
  }

  metadata_options {
    http_tokens = "required" # IMDSv2 only
  }

  lifecycle {
    ignore_changes = [ami]
  }

  tags = {
    Name      = local.name
    component = "server"
  }
}
