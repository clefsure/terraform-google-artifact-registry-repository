################################################################################
#
# artifact-registry-repository
#   Creates Google Artifact Registry repositories and grants read-only access
#   to the members of each repository.
#
# versions.tf
#   Terraform and Google provider version constraints.
#
################################################################################

terraform {
  required_version = "= 1.14.7"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "= 8.12.0"
    }
  }
}
