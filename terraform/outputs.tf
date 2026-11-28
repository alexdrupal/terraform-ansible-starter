output "aws_account_id" {
  description = "AWS account Terraform is running against"
  value       = data.aws_caller_identity.current.account_id
}

output "instance_id" {
  description = "ID of the example EC2 instance"
  value       = aws_instance.server.id
}

output "instance_public_ip" {
  description = "Public IP of the example EC2 instance"
  value       = aws_instance.server.public_ip
}

output "ssh_command" {
  description = "SSH command (run from the terraform/ folder)"
  value       = "ssh -i keys/id_ed25519 ubuntu@${aws_instance.server.public_ip}"
}
