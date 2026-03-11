variable "host_project_id" {
  description = "The GCP project ID where firewall rules will be created."
  type        = string
}

variable "network_self_link" {
  description = "Self-link of the VPC network to apply the firewall rules to."
  type        = string
}

variable "rules" {
  description = "Map of firewall rule configurations. The map key is used as the firewall rule name."
  type = map(object({
    description        = optional(string, "")
    direction          = optional(string, "INGRESS")
    priority           = optional(number, 1000)
    source_ranges      = optional(list(string), [])
    destination_ranges = optional(list(string), [])
    source_tags        = optional(list(string), [])
    target_tags        = optional(list(string), [])
    allow = optional(list(object({
      protocol = string
      ports    = optional(list(string), [])
    })), [])
    deny = optional(list(object({
      protocol = string
      ports    = optional(list(string), [])
    })), [])
  }))
  default = {}
}
