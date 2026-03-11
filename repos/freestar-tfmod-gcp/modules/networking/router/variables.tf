variable "host_project_id" {
  description = "The GCP project ID where Cloud Routers will be created."
  type        = string
}

variable "network_self_link" {
  description = "Self-link of the VPC network to attach the Cloud Routers to."
  type        = string
}

variable "cloud_routers" {
  description = "Map of Cloud Router configurations keyed by an arbitrary identifier."
  type = map(object({
    name   = string
    region = string
    asn    = optional(number, 64514)
  }))
  default = {}
}
