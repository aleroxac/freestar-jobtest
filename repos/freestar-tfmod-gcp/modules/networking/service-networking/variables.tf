variable "project_id" {
  description = "GCP project ID where the PSC consumer endpoints will be created."
  type        = string
}

variable "endpoints" {
  description = "Map of PSC consumer endpoint configurations keyed by an arbitrary identifier."
  type = map(object({
    name                   = string
    region                 = string
    network                = string
    subnetwork             = string
    service_attachment_uri = string
    allow_global_access    = optional(bool, false)
  }))
  default = {}
}
