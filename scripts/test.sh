#!/usr/bin/env bash
# Run the module checks and Terraform tests.
# Requires TF_VAR_project_id and Application Default Credentials.
# Extra arguments are forwarded to terraform test, for example:
#   ./scripts/test.sh -filter=tests/validation.tftest.hcl

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

if [[ -z "${TF_VAR_project_id:-}" ]]; then
  echo "TF_VAR_project_id is required. Export the GCP project id used for Artifact Registry tests." >&2
  exit 1
fi

if ! gcloud auth application-default print-access-token >/dev/null; then
  echo "Application Default Credentials are unavailable. Run 'gcloud auth application-default login' and try again." >&2
  exit 1
fi

terraform fmt -check -recursive
terraform init -backend=false
terraform validate
terraform test "$@"
