# terraform-google-artifact-registry-repository

Creates one or more Google Artifact Registry repositories in a single project and grants read and write IAM on each of them.

The module requires Terraform 1.14.7 and hashicorp/google 8.12.0. The caller supplies Google credentials and the project.

## Overview

Pass a `project_id` and a list of repositories. Each repository is keyed by `location/name`. The module exports `repository_ids`, a map of those keys to the repository id (`projects/.../locations/.../repositories/...`).

A repository can be Docker (`DOCKER`) or npm (`NPM`), in one of three modes:

- `STANDARD_REPOSITORY` stores packages directly. Docker repositories can enable immutable tags. Any standard repository can set labels, a description, cleanup policies, vulnerability scanning, and platform logging.
- `VIRTUAL_REPOSITORY` serves packages from upstream repositories. Each upstream policy has an id, a priority, and the id of an existing repository. Cleanup policies belong on standard repositories.
- `REMOTE_REPOSITORY` proxies a public or custom upstream. Docker remotes use Docker Hub, npm remotes use npmjs, and `COMMON` remotes use a URI you supply. A remote repository can authenticate with a username and a Secret Manager secret version that holds the password.

Cleanup policies use action `KEEP` or `DELETE`. A policy has either a condition (tag state, prefixes, and an age such as `30d`) or, for `KEEP` only, a count of the most recent versions to retain.

Vulnerability scanning is `INHERITED` or `DISABLED`. Platform logs are `ENABLED` or `DISABLED`, with a severity from `DEBUG` through `EMERGENCY`.

`read_only_members` grants `roles/artifactregistry.reader` on every repository. `write_members` grants `roles/artifactregistry.writer` on every repository. Members can be `allUsers`, `allAuthenticatedUsers`, or a principal such as `user:`, `serviceAccount:`, `group:`, or `domain:`.

## Development

The local test script checks formatting, initializes providers, validates the module, and runs `terraform test`. Apply tests create real repositories in the project you name and destroy them when each test file finishes. Empty repositories are the only cost. A cancelled run can leave repositories behind, so use a project that can be swept.

You need:

- Terraform 1.14.7
- The `gcloud` CLI
- Application Default Credentials
- A non-production project with the Artifact Registry API enabled
- Permission to create and delete repositories and set repository IAM. `roles/artifactregistry.admin` is sufficient.

```bash
gcloud auth application-default login
gcloud auth application-default set-quota-project "$PROJECT"
gcloud services enable artifactregistry.googleapis.com --project "$PROJECT"

export TF_VAR_project_id="$PROJECT"
./scripts/test.sh
```

Releases come from conventional commits on `main`. Merging the release pull request tags `vX.Y.Z` and creates the GitHub Release. Terraform Cloud publishes that tag as the private registry version.
