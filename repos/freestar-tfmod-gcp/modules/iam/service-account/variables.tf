variable "project_id" {
  description = "The GCP project ID where service accounts will be created and IAM bindings applied."
  type        = string
}

variable "service_accounts" {
  description = "Map of service account configurations keyed by account_id. The map key is used as the account_id."
  type = map(object({
    display_name = optional(string, "")
    description  = optional(string, "")
    roles        = optional(list(string), [])
  }))
  default = {}
}

variable "custom_roles" {
  description = "Map of custom IAM role configurations keyed by role_id. Use service_account_keys to bind the role to service accounts defined in the same module call."
  type = map(object({
    title                = string
    description          = optional(string, "")
    permissions          = list(string)
    service_account_keys = optional(list(string), [])
  }))
  default = {}
}
