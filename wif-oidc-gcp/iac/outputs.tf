output "workload_identity_provider" {
  description = "Value for 'workload_identity_provider' in the google-github-actions/auth action."
  value       = google_iam_workload_identity_pool_provider.github.name
}

output "service_account_email" {
  description = "Service account email to use as 'service_account' in the auth action."
  value       = google_service_account.github_actions.email
}

output "workload_identity_pool_name" {
  description = "Full resource name of the Workload Identity Pool."
  value       = google_iam_workload_identity_pool.github.name
}
