terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.92"
    }

    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }

    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }

  # Local state by default. For team use, switch to a remote backend, e.g.:
  # backend "s3" {
  #   bucket       = "my-tfstate-bucket"
  #   key          = "project/terraform.tfstate"
  #   region       = "eu-north-1"
  #   use_lockfile = true
  # }
}
