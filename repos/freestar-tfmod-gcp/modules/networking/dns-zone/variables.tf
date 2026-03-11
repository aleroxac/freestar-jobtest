variable "host_project_id" {
  description = "The GCP project ID where DNS managed zones will be created."
  type        = string
}

variable "zones" {
  description = "Map of DNS managed zone configurations keyed by zone name. The map key is used as the zone resource name."
  type = map(object({
    dns_name                   = string
    description                = optional(string, "")
    visibility                 = optional(string, "private")
    private_network_self_links = optional(list(string), [])
  }))
  default = {}
}
