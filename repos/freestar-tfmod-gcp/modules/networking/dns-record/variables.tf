variable "host_project_id" {
  description = "The GCP project ID where the DNS records will be created."
  type        = string
}

variable "zone_name" {
  description = "Name of the existing DNS managed zone to create records in."
  type        = string
}

variable "records" {
  description = "Map of DNS record set configurations keyed by an arbitrary identifier."
  type = map(object({
    name    = string
    type    = string
    ttl     = optional(number, 300)
    rrdatas = list(string)
  }))
  default = {}
}
