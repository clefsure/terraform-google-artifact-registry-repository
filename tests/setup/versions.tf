################################################################################
#
# artifact-registry-test-setup
#   Supplies a unique repository suffix and the caller IAM member to module
#   integration tests.
#
# versions.tf
#   Terraform, Google, random, and external provider constraints.
#
################################################################################

terraform {
  required_version = "= 1.14.7"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "= 8.12.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    external = {
      source  = "hashicorp/external"
      version = "~> 2.3"
    }
  }
}
