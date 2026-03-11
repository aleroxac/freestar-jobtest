variable "project_id" {
  description = "The GCP project ID where the Workload Identity Pool will be created."
  type        = string
}

variable "pool_id" {
  description = "The ID of the Workload Identity Pool (e.g., 'github-pool')."
  type        = string
}

variable "pool_display_name" {
  description = "Human-readable display name for the Workload Identity Pool."
  type        = string
  default     = ""
}

variable "pool_description" {
  description = "Description of the Workload Identity Pool."
  type        = string
  default     = ""
}

variable "provider_id" {
  description = "The ID of the Workload Identity Pool Provider (e.g., 'github-provider')."
  type        = string
}

variable "provider_display_name" {
  description = "Human-readable display name for the Workload Identity Pool Provider."
  type        = string
  default     = ""
}

variable "github_repositories" {
  description = "List of GitHub repositories (in 'org/repo' format) allowed to authenticate via this pool."
  type        = list(string)
}

variable "service_account_emails" {
  description = "List of service account emails that GitHub Actions workflows can impersonate."
  type        = list(string)
}
