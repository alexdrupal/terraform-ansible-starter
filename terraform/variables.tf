# --- AWS access -------------------------------------------------------------

variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "eu-north-1"
}

variable "aws_profile" {
  description = "AWS CLI (SSO) profile. null = use AWS_PROFILE env var"
  type        = string
  default     = null
}

variable "assume_role_arn" {
  description = "Optional IAM role to assume after SSO login. null = use the SSO role directly"
  type        = string
  default     = null
}

# --- Tagging (see README for the tag scheme) --------------------------------

variable "project" {
  description = "Project name, used for tags and resource names"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod", "demo"], var.environment)
    error_message = "environment must be one of: dev, staging, prod, demo."
  }
}

variable "scope" {
  description = "internal | customer"
  type        = string
  default     = "internal"

  validation {
    condition     = contains(["internal", "customer"], var.scope)
    error_message = "scope must be internal or customer."
  }
}

variable "customer" {
  description = "internal | <customer-id>"
  type        = string
  default     = "internal"
}

# --- Example server -----------------------------------------------------------

variable "instance_type" {
  description = "EC2 instance type for the example server"
  type        = string
  default     = "t3.micro"
}

variable "root_volume_size" {
  description = "Root volume size in GiB"
  type        = number
  default     = 20
}

variable "allowed_cidr" {
  description = "CIDR allowed to SSH to the server, e.g. your IP as x.x.x.x/32"
  type        = string

  validation {
    condition     = can(cidrhost(var.allowed_cidr, 0))
    error_message = "allowed_cidr must be a valid CIDR, e.g. 203.0.113.10/32."
  }
}

variable "allow_outbound" {
  description = "Allow all outbound traffic from the server (needed for apt during provisioning)"
  type        = bool
  default     = true
}
