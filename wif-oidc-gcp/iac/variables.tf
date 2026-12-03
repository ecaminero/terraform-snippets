variable "project_id" {
  type        = string
  description = "GCP project ID where the Workload Identity Federation is created."
  default = ""
}

variable "region" {
  type        = string
  description = "Default region for the GCP provider."
  default     = "us-central1"
}


variable "repositories_file" {
  type        = string
  description = "Path to the YAML file containing 'github_owner' and the list of 'repositories' (in 'owner/repo' format)."
  default     = "repositories.yaml"
}


variable "enable_apis" {
  type        = bool
  description = "Automatically enable the necessary APIs in the project."
  default     = true
}
