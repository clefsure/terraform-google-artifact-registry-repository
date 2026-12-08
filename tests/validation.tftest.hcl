run "invalid_format" {
  command = plan

  variables {
    repositories = [
      {
        name     = "invalid"
        location = "us-central1"
        format   = "HELM"
        mode     = "STANDARD_REPOSITORY"
      }
    ]
  }

  expect_failures = [
    var.repositories,
  ]
}

run "invalid_mode" {
  command = plan

  variables {
    repositories = [
      {
        name     = "invalid"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "MIRROR"
      }
    ]
  }

  expect_failures = [
    var.repositories,
  ]
}

run "remote_missing_config" {
  command = plan

  variables {
    repositories = [
      {
        name     = "invalid"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "REMOTE_REPOSITORY"
      }
    ]
  }

  expect_failures = [
    var.repositories,
  ]
}

run "remote_invalid_type" {
  command = plan

  variables {
    repositories = [
      {
        name     = "invalid"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "REMOTE_REPOSITORY"
        remote_repository_config = {
          type = "MAVEN"
        }
      }
    ]
  }

  expect_failures = [
    var.repositories,
  ]
}

run "remote_common_missing_repository" {
  command = plan

  variables {
    repositories = [
      {
        name     = "invalid"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "REMOTE_REPOSITORY"
        remote_repository_config = {
          type = "COMMON"
        }
      }
    ]
  }

  expect_failures = [
    var.repositories,
  ]
}

run "virtual_with_cleanup_policies" {
  command = plan

  variables {
    repositories = [
      {
        name     = "invalid"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "VIRTUAL_REPOSITORY"
        cleanup_policies = [
          {
            id     = "delete-untagged"
            action = "DELETE"
            condition = {
              tag_state = "UNTAGGED"
            }
          }
        ]
      }
    ]
  }

  expect_failures = [
    var.repositories,
  ]
}

run "cleanup_invalid_action" {
  command = plan

  variables {
    repositories = [
      {
        name     = "invalid"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "STANDARD_REPOSITORY"
        cleanup_policies = [
          {
            id     = "bad-action"
            action = "DESTROY"
            condition = {
              tag_state = "ANY"
            }
          }
        ]
      }
    ]
  }

  expect_failures = [
    var.repositories,
  ]
}

run "cleanup_condition_and_most_recent" {
  command = plan

  variables {
    repositories = [
      {
        name     = "invalid"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "STANDARD_REPOSITORY"
        cleanup_policies = [
          {
            id     = "both"
            action = "KEEP"
            condition = {
              tag_state = "ANY"
            }
            most_recent_versions = {
              keep_count = 1
            }
          }
        ]
      }
    ]
  }

  expect_failures = [
    var.repositories,
  ]
}

run "cleanup_most_recent_on_delete" {
  command = plan

  variables {
    repositories = [
      {
        name     = "invalid"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "STANDARD_REPOSITORY"
        cleanup_policies = [
          {
            id     = "keep-on-delete"
            action = "DELETE"
            most_recent_versions = {
              keep_count = 1
            }
          }
        ]
      }
    ]
  }

  expect_failures = [
    var.repositories,
  ]
}

run "cleanup_invalid_tag_state" {
  command = plan

  variables {
    repositories = [
      {
        name     = "invalid"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "STANDARD_REPOSITORY"
        cleanup_policies = [
          {
            id     = "bad-tag-state"
            action = "DELETE"
            condition = {
              tag_state = "NONE"
            }
          }
        ]
      }
    ]
  }

  expect_failures = [
    var.repositories,
  ]
}

run "cleanup_invalid_older_than" {
  command = plan

  variables {
    repositories = [
      {
        name     = "invalid"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "STANDARD_REPOSITORY"
        cleanup_policies = [
          {
            id     = "bad-older-than"
            action = "DELETE"
            condition = {
              older_than = "30 days"
            }
          }
        ]
      }
    ]
  }

  expect_failures = [
    var.repositories,
  ]
}

run "cleanup_invalid_newer_than" {
  command = plan

  variables {
    repositories = [
      {
        name     = "invalid"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "STANDARD_REPOSITORY"
        cleanup_policies = [
          {
            id     = "bad-newer-than"
            action = "DELETE"
            condition = {
              newer_than = "P30D"
            }
          }
        ]
      }
    ]
  }

  expect_failures = [
    var.repositories,
  ]
}

run "invalid_vulnerability_scanning" {
  command = plan

  variables {
    repositories = [
      {
        name     = "invalid"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "STANDARD_REPOSITORY"
        vulnerability_scanning_config = {
          enablement_config = "ENABLED"
        }
      }
    ]
  }

  expect_failures = [
    var.repositories,
  ]
}

run "invalid_platform_logs_logging_state" {
  command = plan

  variables {
    repositories = [
      {
        name     = "invalid"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "STANDARD_REPOSITORY"
        platform_logs_config = {
          logging_state = "ON"
        }
      }
    ]
  }

  expect_failures = [
    var.repositories,
  ]
}

run "invalid_platform_logs_severity" {
  command = plan

  variables {
    repositories = [
      {
        name     = "invalid"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "STANDARD_REPOSITORY"
        platform_logs_config = {
          severity_level = "TRACE"
        }
      }
    ]
  }

  expect_failures = [
    var.repositories,
  ]
}

run "invalid_read_only_member" {
  command = plan

  variables {
    repositories = [
      {
        name     = "invalid"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "STANDARD_REPOSITORY"
      }
    ]
    read_only_members = ["not-a-member"]
  }

  expect_failures = [
    var.read_only_members,
  ]
}

run "invalid_write_member" {
  command = plan

  variables {
    repositories = [
      {
        name     = "invalid"
        location = "us-central1"
        format   = "DOCKER"
        mode     = "STANDARD_REPOSITORY"
      }
    ]
    write_members = ["nobody"]
  }

  expect_failures = [
    var.write_members,
  ]
}
