locals {
  # Repository configuration read from a YAML file.
  repos_config = yamldecode(file(var.repositories_file))

  github_owner        = local.repos_config.github_owner
  github_repositories = local.repos_config.repositories
  project_roles = [
    "roles/artifactregistry.writer",
    "roles/run.developer",
    "roles/cloudbuild.builds.editor",
    "roles/run.admin",
    "roles/iam.serviceAccountUser",
    "roles/storage.admin",
    "roles/logging.viewer"
  ]
  service_account_id = "wif-github-actions-sa"
  provider_id = "github-provider"
  pool_id = "github-actions-pool"

  # Attribute condition: only the listed repositories can authenticate.
  # Builds a CEL expression such as:
  #   assertion.repository in ['owner/repo1','owner/repo2']
  repos_cel           = join(", ", [for r in local.github_repositories : "'${r}'"])
  attribute_condition = "assertion.repository_owner == '${local.github_owner}' && assertion.repository in [${local.repos_cel}]"
}
