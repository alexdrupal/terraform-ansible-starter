provider "aws" {
  region = var.aws_region

  # null = use AWS_PROFILE from the environment (set in compose.yaml).
  # Profiles are defined in aws/config (see aws/config.example).
  profile = var.aws_profile

  # Optional: assume a role on top of the SSO session.
  dynamic "assume_role" {
    for_each = var.assume_role_arn == null ? [] : [var.assume_role_arn]
    content {
      role_arn     = assume_role.value
      session_name = "terraform"
    }
  }

  default_tags {
    tags = {
      project     = var.project
      scope       = var.scope
      customer    = var.customer
      environment = var.environment
      managed-by  = "terraform"
    }
  }
}
