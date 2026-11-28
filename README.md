# DevOps toolbox: Terraform + Ansible on AWS (SSO)

A starter template that runs Terraform and Ansible in Docker Compose. It authenticates to AWS with IAM Identity Center (SSO) profiles, so there are no static access keys.

This is a GitHub template repository. Click **Use this template** to start a new project from it.

## Prerequisites

- Docker with Compose v2 (`docker compose`)
- An AWS account with IAM Identity Center (SSO) access

## Layout

```
compose.yaml              terraform + ansible containers
terraform.Dockerfile      Terraform + AWS CLI v2
ansible.Dockerfile        Ansible + AWS CLI v2
aws/                      mounted as /root/.aws (config + SSO token cache, git-ignored)
  config.example
terraform/                mounted as /project
  terraform.tf            versions, (optional) remote backend
  provider.tf             AWS provider: SSO profile, optional assume_role, default tags
  variables.tf
  main.tf                 locals, caller identity, Ubuntu AMI lookup
  server.tf               example EC2 + security group + generated SSH key
  ansible.tf              writes ../ansible/inventory/hosts.ini
  outputs.tf
  terraform.tfvars.example
  keys/                   generated SSH private key (git-ignored)
ansible/                  mounted as /ansible
  ansible.cfg
  inventory/group_vars/all.yml
  playbooks/site.yml
  roles/common/
```

## Setup

1. **AWS SSO profile.** Copy `aws/config.example` to `aws/config` and fill in your start URL, account and role. You can also generate it by running `aws configure sso` inside the container.
2. **Profile name.** Set the profile name in `compose.yaml` (`AWS_PROFILE`), or export `AWS_PROFILE` before running compose.
3. **Variables.** Copy `terraform/terraform.tfvars.example` to `terraform/terraform.tfvars` and set `project` and `allowed_cidr`.
4. **Build and log in.**

   ```bash
   docker compose build
   docker compose run --rm terraform aws sso login --use-device-code
   docker compose run --rm terraform aws sts get-caller-identity
   ```

   The SSO token is cached in `aws/sso/cache` and shared by both containers until it expires.

## Usage

```bash
docker compose run --rm terraform terraform init
docker compose run --rm terraform terraform plan -out=tfplan
docker compose run --rm terraform terraform apply tfplan

docker compose run --rm ansible ansible-playbook playbooks/site.yml

docker compose run --rm terraform terraform destroy
```

`terraform apply` writes the SSH key to `terraform/keys/id_ed25519` and the inventory to `ansible/inventory/hosts.ini`. Ansible picks up both automatically.

> **Cost:** `terraform apply` creates a billable EC2 instance. Run `terraform destroy` when you are done.

State is local (`terraform/terraform.tfstate`, git-ignored). For shared use, enable the S3 backend in `terraform/terraform.tf`.

## Starting a new project

Replace `terraform/server.tf` and `ansible/roles/common` with your own resources and roles. Keep `provider.tf`, `terraform.tf` and the compose setup.

## AWS tags

`provider.tf` applies these tags to every resource through `default_tags`. Set `Name` and `component` on each resource.

```
Name
project
scope          = internal | customer
customer       = internal | <customer-id>
environment    = dev | staging | prod | demo
component      = web | db | cache | worker | ...
managed-by     = manual | terraform | cloudformation
```

## License

MIT, see [LICENSE](LICENSE).
