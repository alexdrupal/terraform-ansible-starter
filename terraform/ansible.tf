# Generates the Ansible inventory from Terraform outputs.
# ../ansible is mounted at /ansible in the terraform container.
resource "local_file" "ansible_inventory" {
  filename        = "${path.module}/../ansible/inventory/hosts.ini"
  file_permission = "0644"
  content         = <<-EOF
    [servers]
    ${aws_instance.server.public_ip} ansible_user=ubuntu
  EOF
}
