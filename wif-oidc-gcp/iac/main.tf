
# APIs required for WIF.
resource "google_project_service" "apis" {
  for_each = var.enable_apis ? toset([
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "sts.googleapis.com",
  ]) : toset([])

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

# Workload Identity Pool.
resource "google_iam_workload_identity_pool" "github" {
  project                   = var.project_id
  workload_identity_pool_id = local.pool_id
  display_name              = "GitHub Actions Pool"
  description               = "Identity pool for GitHub Actions via OIDC"

  depends_on = [google_project_service.apis]
}

# GitHub OIDC provider inside the pool.
resource "google_iam_workload_identity_pool_provider" "github" {
  project                            = var.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = local.provider_id
  display_name                       = "GitHub OIDC Provider"

  attribute_mapping = {
    "google.subject"       = "assertion.sub"
    "attribute.actor"      = "assertion.actor"
    "attribute.repository" = "assertion.repository"
    "attribute.ref"        = "assertion.ref"
  }

  # Restricts which OIDC tokens are accepted (mandatory since 2023).
  attribute_condition = local.attribute_condition

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

# Service account impersonated by the workflows.
resource "google_service_account" "github_actions" {
  project      = var.project_id
  account_id   = local.service_account_id
  display_name = "GitHub Actions Service Account"

  depends_on = [google_project_service.apis]
}

# Allows the listed repositories to impersonate the SA through the WIF pool.
resource "google_service_account_iam_member" "wif_binding" {
  for_each = toset(local.github_repositories)

  service_account_id = google_service_account.github_actions.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.repository/${each.value}"
}

# Project-level roles granted to the SA.
resource "google_project_iam_member" "sa_roles" {
  for_each = toset(local.project_roles)

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.github_actions.email}"
}
