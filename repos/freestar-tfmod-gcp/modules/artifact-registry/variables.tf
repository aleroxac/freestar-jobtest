variable "project_id" {
  description = "The GCP project ID where Artifact Registry repositories will be created."
  type        = string
}

variable "repositories" {
  description = "Map of Artifact Registry repository configurations keyed by repository ID. The map key is used as the repository_id."
  type = map(object({
    location    = string
    format      = optional(string, "DOCKER")
    description = optional(string, "")
    labels      = optional(map(string), {})
    mode        = optional(string, "STANDARD_REPOSITORY")
    iam_members = optional(list(object({
      role   = string
      member = string
    })), [])
  }))
  default = {}
}
