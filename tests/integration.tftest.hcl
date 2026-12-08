run "setup" {
  command = apply

  module {
    source = "./tests/setup"
  }
}

run "standard_docker" {
  command   = apply
  state_key = "standard_docker"

  variables {
    read_only_members = [run.setup.member]
    write_members     = [run.setup.member]
    repositories = [
      {
        name        = "tftest-${run.setup.suffix}-docker"
        location    = "us-central1"
        description = "Integration Docker repository"
        format      = "DOCKER"
        labels = {
          purpose = "tftest"
        }
        docker_config = {
          immutable_tags = true
        }
        mode = "STANDARD_REPOSITORY"
        cleanup_policies = [
          {
            id     = "delete-untagged"
            action = "DELETE"
            condition = {
              tag_state  = "UNTAGGED"
              older_than = "30d"
            }
          },
          {
            id     = "keep-recent"
            action = "KEEP"
            most_recent_versions = {
              keep_count = 5
            }
          }
        ]
        vulnerability_scanning_config = {
          enablement_config = "INHERITED"
        }
        platform_logs_config = {
          logging_state  = "ENABLED"
          severity_level = "WARNING"
        }
      }
    ]
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-docker"].format == "DOCKER"
    error_message = "Docker repository format was not DOCKER."
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-docker"].repository_id == "tftest-${run.setup.suffix}-docker"
    error_message = "Docker repository id did not match the requested name."
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-docker"].location == "us-central1"
    error_message = "Docker repository location was not us-central1."
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-docker"].mode == "STANDARD_REPOSITORY"
    error_message = "Docker repository mode was not STANDARD_REPOSITORY."
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-docker"].description == "Integration Docker repository"
    error_message = "Docker repository description did not match."
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-docker"].labels["purpose"] == "tftest"
    error_message = "Docker repository purpose label was not tftest."
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-docker"].docker_config[0].immutable_tags == true
    error_message = "Docker repository did not enable immutable tags."
  }

  assert {
    condition = length([
      for policy in google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-docker"].cleanup_policies : policy
      if policy.id == "delete-untagged" && policy.action == "DELETE" && policy.condition[0].tag_state == "UNTAGGED" && contains(["30d", "2592000s"], policy.condition[0].older_than)
    ]) == 1
    error_message = "Delete cleanup policy did not match the untagged 30d condition."
  }

  assert {
    condition = length([
      for policy in google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-docker"].cleanup_policies : policy
      if policy.id == "keep-recent" && policy.action == "KEEP" && policy.most_recent_versions[0].keep_count == 5
    ]) == 1
    error_message = "Keep cleanup policy did not retain the five most recent versions."
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-docker"].vulnerability_scanning_config[0].enablement_config == "INHERITED"
    error_message = "Vulnerability scanning was not INHERITED."
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-docker"].platform_logs_config[0].logging_state == "ENABLED"
    error_message = "Platform logs were not ENABLED."
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-docker"].platform_logs_config[0].severity_level == "WARNING"
    error_message = "Platform log severity was not WARNING."
  }

  assert {
    condition     = google_artifact_registry_repository_iam_member.read_only["us-central1/tftest-${run.setup.suffix}-docker/${run.setup.member}"].role == "roles/artifactregistry.reader"
    error_message = "Read-only IAM member was not granted roles/artifactregistry.reader."
  }

  assert {
    condition     = google_artifact_registry_repository_iam_member.read_only["us-central1/tftest-${run.setup.suffix}-docker/${run.setup.member}"].member == run.setup.member
    error_message = "Read-only IAM member did not match the caller."
  }

  assert {
    condition     = google_artifact_registry_repository_iam_member.write["us-central1/tftest-${run.setup.suffix}-docker/${run.setup.member}"].role == "roles/artifactregistry.writer"
    error_message = "Write IAM member was not granted roles/artifactregistry.writer."
  }

  assert {
    condition     = google_artifact_registry_repository_iam_member.write["us-central1/tftest-${run.setup.suffix}-docker/${run.setup.member}"].member == run.setup.member
    error_message = "Write IAM member did not match the caller."
  }
}

run "standard_docker_idempotent" {
  command   = plan
  state_key = "standard_docker"

  variables {
    read_only_members = [run.setup.member]
    write_members     = [run.setup.member]
    repositories = [
      {
        name        = "tftest-${run.setup.suffix}-docker"
        location    = "us-central1"
        description = "Integration Docker repository"
        format      = "DOCKER"
        labels = {
          purpose = "tftest"
        }
        docker_config = {
          immutable_tags = true
        }
        mode = "STANDARD_REPOSITORY"
        cleanup_policies = [
          {
            id     = "delete-untagged"
            action = "DELETE"
            condition = {
              tag_state  = "UNTAGGED"
              older_than = "30d"
            }
          },
          {
            id     = "keep-recent"
            action = "KEEP"
            most_recent_versions = {
              keep_count = 5
            }
          }
        ]
        vulnerability_scanning_config = {
          enablement_config = "INHERITED"
        }
        platform_logs_config = {
          logging_state  = "ENABLED"
          severity_level = "WARNING"
        }
      }
    ]
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-docker"].format == "DOCKER"
    error_message = "Second plan changed the Docker repository format."
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-docker"].docker_config[0].immutable_tags == true
    error_message = "Second plan changed Docker immutable tags."
  }

  assert {
    condition = length([
      for policy in google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-docker"].cleanup_policies : policy
      if policy.id == "delete-untagged" && policy.action == "DELETE"
      ]) == 1 && length([
      for policy in google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-docker"].cleanup_policies : policy
      if policy.id == "keep-recent" && policy.action == "KEEP" && policy.most_recent_versions[0].keep_count == 5
    ]) == 1
    error_message = "Second plan changed Docker cleanup policies."
  }

  assert {
    condition     = google_artifact_registry_repository_iam_member.read_only["us-central1/tftest-${run.setup.suffix}-docker/${run.setup.member}"].member == run.setup.member
    error_message = "Second plan changed the read-only IAM member."
  }

  assert {
    condition     = google_artifact_registry_repository_iam_member.write["us-central1/tftest-${run.setup.suffix}-docker/${run.setup.member}"].member == run.setup.member
    error_message = "Second plan changed the write IAM member."
  }
}

run "standard_npm" {
  command   = apply
  state_key = "standard_npm"

  variables {
    repositories = [
      {
        name     = "tftest-${run.setup.suffix}-npm"
        location = "us-central1"
        format   = "NPM"
        mode     = "STANDARD_REPOSITORY"
      }
    ]
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-npm"].format == "NPM"
    error_message = "npm repository format was not NPM."
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-npm"].repository_id == "tftest-${run.setup.suffix}-npm"
    error_message = "npm repository id did not match the requested name."
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-npm"].mode == "STANDARD_REPOSITORY"
    error_message = "npm repository mode was not STANDARD_REPOSITORY."
  }

  assert {
    condition     = try(length(google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-npm"].docker_config), 0) == 0 && try(length(google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-npm"].cleanup_policies), 0) == 0 && try(length(google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-npm"].virtual_repository_config), 0) == 0 && try(length(google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-npm"].remote_repository_config), 0) == 0
    error_message = "npm repository included optional blocks that were not requested."
  }
}

run "virtual_docker" {
  command   = apply
  state_key = "virtual_docker"

  variables {
    repositories = [
      {
        name     = "tftest-${run.setup.suffix}-virtual"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "VIRTUAL_REPOSITORY"
        virtual_repository_config = {
          upstream_policies = [
            {
              id         = "upstream"
              priority   = 10
              repository = run.standard_docker.repository_ids["us-central1/tftest-${run.setup.suffix}-docker"]
            }
          ]
        }
      }
    ]
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-virtual"].format == "DOCKER"
    error_message = "Virtual repository format was not DOCKER."
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-virtual"].mode == "VIRTUAL_REPOSITORY"
    error_message = "Virtual repository mode was not VIRTUAL_REPOSITORY."
  }

  assert {
    condition = length([
      for policy in google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-virtual"].virtual_repository_config[0].upstream_policies : policy
      if policy.id == "upstream" && policy.priority == 10 && policy.repository == run.standard_docker.repository_ids["us-central1/tftest-${run.setup.suffix}-docker"]
    ]) == 1
    error_message = "Virtual repository upstream did not point at the standard Docker repository."
  }
}

run "remote_docker" {
  command   = apply
  state_key = "remote_docker"

  variables {
    repositories = [
      {
        name     = "tftest-${run.setup.suffix}-remote-docker"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "REMOTE_REPOSITORY"
        remote_repository_config = {
          type = "DOCKER"
        }
      }
    ]
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-remote-docker"].mode == "REMOTE_REPOSITORY"
    error_message = "Remote Docker repository mode was not REMOTE_REPOSITORY."
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-remote-docker"].remote_repository_config[0].docker_repository[0].public_repository == "DOCKER_HUB"
    error_message = "Remote Docker repository did not use DOCKER_HUB."
  }
}

run "remote_npm" {
  command   = apply
  state_key = "remote_npm"

  variables {
    repositories = [
      {
        name     = "tftest-${run.setup.suffix}-remote-npm"
        location = "us-central1"
        format   = "NPM"
        mode     = "REMOTE_REPOSITORY"
        remote_repository_config = {
          type = "NPM"
        }
      }
    ]
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-remote-npm"].format == "NPM"
    error_message = "Remote npm repository format was not NPM."
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-remote-npm"].remote_repository_config[0].npm_repository[0].public_repository == "NPMJS"
    error_message = "Remote npm repository did not use NPMJS."
  }
}

run "remote_common" {
  command   = apply
  state_key = "remote_common"

  variables {
    repositories = [
      {
        name     = "tftest-${run.setup.suffix}-remote-common"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "REMOTE_REPOSITORY"
        remote_repository_config = {
          type = "COMMON"
          common_repository = {
            uri = "https://registry-1.docker.io"
          }
        }
      }
    ]
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-remote-common"].mode == "REMOTE_REPOSITORY"
    error_message = "Common remote repository mode was not REMOTE_REPOSITORY."
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-${run.setup.suffix}-remote-common"].remote_repository_config[0].common_repository[0].uri == "https://registry-1.docker.io"
    error_message = "Common remote repository URI did not match."
  }
}

run "remote_upstream_credentials" {
  command   = plan
  state_key = "remote_credentials"

  variables {
    repositories = [
      {
        name     = "tftest-credentials"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "REMOTE_REPOSITORY"
        remote_repository_config = {
          description = "Private Docker Hub proxy"
          type        = "DOCKER"
          upstream_credentials = {
            username_password_credentials = {
              username                = "ci-user"
              password_secret_version = "projects/example/secrets/docker/versions/1"
            }
          }
        }
      }
    ]
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-credentials"].remote_repository_config[0].upstream_credentials[0].username_password_credentials[0].username == "ci-user"
    error_message = "Upstream credential username was not passed through."
  }

  assert {
    condition     = google_artifact_registry_repository.this["us-central1/tftest-credentials"].remote_repository_config[0].upstream_credentials[0].username_password_credentials[0].password_secret_version == "projects/example/secrets/docker/versions/1"
    error_message = "Upstream credential secret version was not passed through."
  }
}
