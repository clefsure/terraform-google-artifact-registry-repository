################################################################################
#
# artifact-registry-test-setup
#   Supplies a unique repository suffix and the caller IAM member to module
#   integration tests.
#
# main.tf
#   Random id, caller identity data sources, and the IAM member local.
#
################################################################################

resource "random_id" "suffix" {
  byte_length = 4
}

data "google_client_openid_userinfo" "current" {}

# Userinfo stays null when the ADC token cannot use the userinfo.email scope,
# which happens when Google asks the user to reauthenticate. The external data
# source then reads a service account from the credentials file, or the active
# gcloud account for user credentials.
data "external" "caller" {
  program = ["python3", "${path.module}/caller_email.py"]
}

locals {
  userinfo_email = data.google_client_openid_userinfo.current.email != null ? trimspace(data.google_client_openid_userinfo.current.email) : ""
  email          = local.userinfo_email != "" ? local.userinfo_email : trimspace(data.external.caller.result.email)
  member         = endswith(local.email, ".gserviceaccount.com") ? "serviceAccount:${local.email}" : "user:${local.email}"
}

resource "terraform_data" "caller" {
  input = local.email

  lifecycle {
    precondition {
      condition     = local.email != ""
      error_message = "Could not determine the caller email from Google userinfo, the credentials file, or gcloud."
    }
  }
}
