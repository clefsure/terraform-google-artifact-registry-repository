################################################################################
#
# artifact-registry-repository
#   Creates Google Artifact Registry repositories and grants read-only access
#   to the members of each repository.
#
# outputs.tf
#   Identifiers of the repositories created by this module.
#
################################################################################

output "repository_ids" {
  description = "Artifact Registry repository ids, keyed by location and name."
  value = {
    for key, repository in google_artifact_registry_repository.this : key => repository.id
  }
}
