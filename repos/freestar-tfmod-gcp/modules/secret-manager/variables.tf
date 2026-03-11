variable "project_id" {
  description = "The GCP project ID where secrets will be created."
  type        = string
}

variable "secrets" {
  description = "Map of secret configurations keyed by secret ID. The map key is used as the Secret Manager secret_id."
  sensitive   = true
  type = map(object({
    secret_data           = string
    labels                = optional(map(string), {})
    replication           = optional(string, "automatic")
    replication_locations = optional(list(string), [])
    iam_members = optional(list(object({
      role   = string
      member = string
    })), [])
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, s in var.secrets :
      contains(["automatic", "user_managed"], s.replication)
    ])
    error_message = "replication must be either \"automatic\" or \"user_managed\"."
  }

  validation {
    condition = alltrue([
      for k, s in var.secrets :
      s.replication != "user_managed" || length(s.replication_locations) > 0
    ])
    error_message = "replication_locations must have at least one entry when replication is \"user_managed\"."
  }
}
