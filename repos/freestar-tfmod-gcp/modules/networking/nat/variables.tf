variable "host_project_id" {
  description = "The GCP project ID where Cloud NATs will be created."
  type        = string
}

variable "nats" {
  description = "Map of Cloud NAT configurations keyed by an arbitrary identifier."
  type = map(object({
    name                               = string
    router_name                        = string
    router_region                      = string
    nat_ip_allocate_option             = optional(string, "AUTO_ONLY")
    source_subnetwork_ip_ranges_to_nat = optional(string, "ALL_SUBNETWORKS_ALL_IP_RANGES")
    log_config_enable                  = optional(bool, true)
    log_config_filter                  = optional(string, "ERRORS_ONLY")
  }))
  default = {}
}
