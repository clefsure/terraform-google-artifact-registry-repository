################################################################################
#
# artifact-registry-test-setup
#   Supplies a unique repository suffix and the caller IAM member to module
#   integration tests.
#
# outputs.tf
#   Repository suffix and the caller IAM member used by integration tests.
#
################################################################################

output "suffix" {
  description = "Hex suffix that keeps repository ids unique across test runs."
  value       = random_id.suffix.hex
}

output "member" {
  description = "IAM member string for the identity running the test."
  value       = local.member
  depends_on  = [terraform_data.caller]
}
