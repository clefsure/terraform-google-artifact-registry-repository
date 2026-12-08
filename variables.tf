################################################################################
#
# artifact-registry-repository
#   Creates Google Artifact Registry repositories and grants read-only access
#   to the members of each repository.
#
# variables.tf
#   Input variables and validation rules for repositories and IAM members.
#
################################################################################

variable "project_id" {
  description = "The ID of the project to create the artifact registry repository in"
  type        = string
}

variable "repositories" {
  description = "The list of artifact registry repositories to manage"
  type = list(object({
    name        = string
    location    = string
    description = optional(string)
    format      = string # DOCKER or NPM
    labels      = optional(map(string))
    docker_config = optional(object({
      immutable_tags = bool
    }))
    mode = string
    virtual_repository_config = optional(object({
      upstream_policies = list(object({
        id         = string
        priority   = number
        repository = string
      }))
    }))
    remote_repository_config = optional(object({
      description = optional(string)
      type        = string # DOCKER, NPM, COMMON
      common_repository = optional(object({
        uri = string
      }))
      upstream_credentials = optional(object({
        username_password_credentials = object({
          username                = string
          password_secret_version = string
        })
      }))
    }))
    cleanup_policies = optional(list(object({
      id     = string
      action = string # KEEP or DELETE
      condition = optional(object({
        tag_state             = optional(string) # TAGGED, UNTAGGED, or ANY
        tag_prefixes          = optional(list(string))
        version_name_prefixes = optional(list(string))
        package_name_prefixes = optional(list(string))
        older_than            = optional(string)
        newer_than            = optional(string)
      }))
      most_recent_versions = optional(object({
        package_name_prefixes = optional(list(string))
        keep_count            = optional(number)
      }))
    })))
    vulnerability_scanning_config = optional(object({
      enablement_config = optional(string) # INHERITED or DISABLED
    }))
    platform_logs_config = optional(object({
      logging_state  = optional(string) # ENABLED or DISABLED
      severity_level = optional(string) # DEBUG, INFO, NOTICE, WARNING, ERROR, CRITICAL, ALERT, or EMERGENCY
    }))
  }))

  validation {
    condition = alltrue([
      for r in var.repositories : contains(["DOCKER", "NPM"], r.format)
    ])
    error_message = "Every repository format must be one of the following: DOCKER or NPM."
  }

  validation {
    condition = alltrue([
      for r in var.repositories : contains(["STANDARD_REPOSITORY", "VIRTUAL_REPOSITORY", "REMOTE_REPOSITORY"], r.mode)
    ])
    error_message = "Every repository mode must be one of the following: STANDARD_REPOSITORY, VIRTUAL_REPOSITORY, or REMOTE_REPOSITORY."
  }

  validation {
    condition = alltrue([
      for r in var.repositories : r.remote_repository_config != null
      if r.mode == "REMOTE_REPOSITORY"
    ])
    error_message = "Every repository with mode set to REMOTE_REPOSITORY must have a remote_repository_config object."
  }

  validation {
    condition = alltrue([
      for r in var.repositories : contains(["DOCKER", "NPM", "COMMON"], r.remote_repository_config.type)
      if r.mode == "REMOTE_REPOSITORY" && r.remote_repository_config != null
    ])
    error_message = "Every repository with mode set to REMOTE_REPOSITORY must have a type in the remote_repository_config object set to DOCKER, NPM, or COMMON."
  }

  validation {
    condition = alltrue([
      for r in var.repositories : r.remote_repository_config.common_repository != null
      if r.mode == "REMOTE_REPOSITORY" && r.remote_repository_config != null && r.remote_repository_config.type == "COMMON"
    ])
    error_message = "Every repository with mode set to REMOTE_REPOSITORY and remote_repository_config.type set to COMMON must have a remote_repository_config.common_repository object."
  }

  validation {
    condition = alltrue([
      for r in var.repositories : length(coalesce(r.cleanup_policies, [])) == 0
      if r.mode == "VIRTUAL_REPOSITORY"
    ])
    error_message = "No repository with mode set to VIRTUAL_REPOSITORY can have a cleanup_policies object."
  }

  validation {
    condition = alltrue([
      for r in var.repositories : alltrue([
        for cp in coalesce(r.cleanup_policies, []) : contains(["KEEP", "DELETE"], cp.action)
      ])
    ])
    error_message = "Every cleanup policy action must be set to KEEP or DELETE."
  }

  validation {
    condition = alltrue([
      for r in var.repositories : alltrue([
        for cp in coalesce(r.cleanup_policies, []) : (cp.condition != null && cp.most_recent_versions == null) || (cp.condition == null && cp.action == "KEEP" && cp.most_recent_versions != null)
      ])
    ])
    error_message = "Every cleanup policy must have either a condition object or a most_recent_versions object, but not both."
  }

  validation {
    condition = alltrue([
      for r in var.repositories : alltrue([
        for cp in coalesce(r.cleanup_policies, []) : cp.condition == null || cp.condition.tag_state == null || contains(["TAGGED", "UNTAGGED", "ANY"], cp.condition.tag_state)
      ])
    ])
    error_message = "Every cleanup policy condition tag_state, if set, must be TAGGED, UNTAGGED, or ANY."
  }

  validation {
    condition = alltrue([
      for r in var.repositories : alltrue([
        for cp in coalesce(r.cleanup_policies, []) : cp.condition == null || cp.condition.older_than == null || can(regex("^[0-9]+[shhd]$", cp.condition.older_than))
      ])
    ])
    error_message = "Every cleanup policy condition older_than, if set, must be a valid duration string in the format of <integer>[shhd]."
  }

  validation {
    condition = alltrue([
      for r in var.repositories : alltrue([
        for cp in coalesce(r.cleanup_policies, []) : cp.condition == null || cp.condition.newer_than == null || can(regex("^[0-9]+[shhd]$", cp.condition.newer_than))
      ])
    ])
    error_message = "Every cleanup policy condition newer_than, if set, must be a valid duration string in the format of <integer>[shhd]."
  }

  validation {
    condition = alltrue([
      for r in var.repositories : r.vulnerability_scanning_config.enablement_config == null || contains(["INHERITED", "DISABLED"], r.vulnerability_scanning_config.enablement_config)
      if r.vulnerability_scanning_config != null
    ])
    error_message = "Every vulnerability scanning config enablement config, if set, must be INHERITED or DISABLED."
  }

  validation {
    condition = alltrue([
      for r in var.repositories : r.platform_logs_config.logging_state == null || contains(["ENABLED", "DISABLED"], r.platform_logs_config.logging_state)
      if r.platform_logs_config != null
    ])
    error_message = "Every platform logs config logging state, if set, must be ENABLED or DISABLED."
  }

  validation {
    condition = alltrue([
      for r in var.repositories : r.platform_logs_config.severity_level == null || contains(["DEBUG", "INFO", "NOTICE", "WARNING", "ERROR", "CRITICAL", "ALERT", "EMERGENCY"], r.platform_logs_config.severity_level)
      if r.platform_logs_config != null
    ])
    error_message = "Every platform logs config severity level, if set, must be DEBUG, INFO, NOTICE, WARNING, ERROR, CRITICAL, ALERT, or EMERGENCY."
  }
}

variable "read_only_members" {
  description = "The list of read-only members to add to the artifact registry repository"
  type        = list(string)
  default     = []

  validation {
    condition = alltrue([
      for m in var.read_only_members : contains(["allUsers", "allAuthenticatedUsers"], m) || can(regex("^user:", m)) || can(regex("^serviceAccount:", m)) || can(regex("^group:", m)) || can(regex("^domain:", m)) || can(regex("^projectOwner:", m)) || can(regex("^projectEditor:", m)) || can(regex("^projectViewer:", m)) || can(regex("^projectEditor:", m)) || can(regex("^principal(Set)?:", m))
    ])
    error_message = "Every read-only member must be a valid IAM member."
  }
}

variable "write_members" {
  description = "The list of write members to add to the artifact registry repository"
  type        = list(string)
  default     = []

  validation {
    condition = alltrue([
      for m in var.write_members : contains(["allUsers", "allAuthenticatedUsers"], m) || can(regex("^user:", m)) || can(regex("^serviceAccount:", m)) || can(regex("^group:", m)) || can(regex("^domain:", m)) || can(regex("^projectOwner:", m)) || can(regex("^projectEditor:", m)) || can(regex("^projectViewer:", m)) || can(regex("^projectEditor:", m)) || can(regex("^principal(Set)?:", m))
    ])
    error_message = "Every write member must be a valid IAM member."
  }
}
