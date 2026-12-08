################################################################################
#
# artifact-registry-repository
#   Creates Google Artifact Registry repositories and grants read-only access
#   to the members of each repository.
#
# main.tf
#   Repository resources and read-only IAM member bindings.
#
################################################################################

resource "google_artifact_registry_repository" "this" {
  for_each = { for r in var.repositories : "${r.location}/${r.name}" => r }

  format        = each.value.format
  repository_id = each.value.name
  location      = each.value.location
  description   = each.value.description
  labels        = each.value.labels
  project       = var.project_id

  dynamic "docker_config" {
    for_each = each.value.format == "DOCKER" && each.value.docker_config != null ? [1] : []
    content {
      immutable_tags = each.value.docker_config.immutable_tags
    }
  }

  mode = each.value.mode

  dynamic "virtual_repository_config" {
    for_each = each.value.mode == "VIRTUAL_REPOSITORY" && each.value.virtual_repository_config != null ? [1] : []

    content {
      dynamic "upstream_policies" {
        for_each = toset(each.value.virtual_repository_config.upstream_policies)

        content {
          id         = upstream_policies.value.id
          priority   = upstream_policies.value.priority
          repository = upstream_policies.value.repository
        }
      }
    }
  }

  dynamic "remote_repository_config" {
    for_each = each.value.mode == "REMOTE_REPOSITORY" && each.value.remote_repository_config != null ? [1] : []

    content {
      description = each.value.remote_repository_config.description

      dynamic "docker_repository" {
        for_each = each.value.remote_repository_config.type == "DOCKER" ? [1] : []

        content {
          public_repository = "DOCKER_HUB"
        }
      }

      dynamic "common_repository" {
        for_each = each.value.remote_repository_config.type == "COMMON" && each.value.remote_repository_config.common_repository != null ? [1] : []

        content {
          uri = each.value.remote_repository_config.common_repository.uri
        }
      }

      dynamic "npm_repository" {
        for_each = each.value.remote_repository_config.type == "NPM" ? [1] : []

        content {
          public_repository = "NPMJS"
        }
      }

      dynamic "upstream_credentials" {
        for_each = each.value.remote_repository_config.upstream_credentials != null ? [each.value.remote_repository_config.upstream_credentials] : []

        content {
          username_password_credentials {
            username                = upstream_credentials.value.username_password_credentials.username
            password_secret_version = upstream_credentials.value.username_password_credentials.password_secret_version
          }
        }
      }
    }
  }

  dynamic "cleanup_policies" {
    for_each = {
      for policy in coalesce(each.value.cleanup_policies, []) : policy.id => policy
    }

    content {
      id     = cleanup_policies.value.id
      action = cleanup_policies.value.action

      dynamic "condition" {
        for_each = cleanup_policies.value.condition != null ? [cleanup_policies.value.condition] : []

        content {
          tag_state             = cleanup_policies.value.condition.tag_state
          tag_prefixes          = cleanup_policies.value.condition.tag_prefixes
          version_name_prefixes = cleanup_policies.value.condition.version_name_prefixes
          package_name_prefixes = cleanup_policies.value.condition.package_name_prefixes
          older_than            = cleanup_policies.value.condition.older_than
          newer_than            = cleanup_policies.value.condition.newer_than
        }
      }

      dynamic "most_recent_versions" {
        for_each = cleanup_policies.value.most_recent_versions != null ? [cleanup_policies.value.most_recent_versions] : []

        content {
          package_name_prefixes = most_recent_versions.value.package_name_prefixes
          keep_count            = most_recent_versions.value.keep_count
        }
      }
    }
  }

  dynamic "vulnerability_scanning_config" {
    for_each = each.value.vulnerability_scanning_config != null ? [each.value.vulnerability_scanning_config] : []

    content {
      enablement_config = vulnerability_scanning_config.value.enablement_config
    }
  }

  dynamic "platform_logs_config" {
    for_each = each.value.platform_logs_config != null ? [each.value.platform_logs_config] : []

    content {
      logging_state  = platform_logs_config.value.logging_state
      severity_level = platform_logs_config.value.severity_level
    }
  }
}

resource "google_artifact_registry_repository_iam_member" "read_only" {
  for_each = {
    for pair in setproduct(var.repositories, var.read_only_members) :
    "${pair[0].location}/${pair[0].name}/${pair[1]}" => {
      repository = "${pair[0].location}/${pair[0].name}"
      member     = pair[1]
    }
  }

  project    = google_artifact_registry_repository.this[each.value.repository].project
  location   = google_artifact_registry_repository.this[each.value.repository].location
  repository = google_artifact_registry_repository.this[each.value.repository].name
  role       = "roles/artifactregistry.reader"
  member     = each.value.member
}

resource "google_artifact_registry_repository_iam_member" "write" {
  for_each = {
    for pair in setproduct(var.repositories, var.write_members) :
    "${pair[0].location}/${pair[0].name}/${pair[1]}" => {
      repository = "${pair[0].location}/${pair[0].name}"
      member     = pair[1]
    }
  }

  project    = google_artifact_registry_repository.this[each.value.repository].project
  location   = google_artifact_registry_repository.this[each.value.repository].location
  repository = google_artifact_registry_repository.this[each.value.repository].name
  role       = "roles/artifactregistry.writer"
  member     = each.value.member
}