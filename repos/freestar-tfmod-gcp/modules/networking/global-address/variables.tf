variable "project_id" {
  description = "The GCP project ID where the global addresses will be created."
  type        = string
}

variable "addresses" {
  description = "Map of global address configurations keyed by an arbitrary identifier."
  type = map(object({
    name          = string
    address_type  = optional(string, "EXTERNAL")
    purpose       = optional(string, null)
    prefix_length = optional(number, null)
    network       = optional(string, null)
    address       = optional(string, null)
  }))
  default = {}
}
