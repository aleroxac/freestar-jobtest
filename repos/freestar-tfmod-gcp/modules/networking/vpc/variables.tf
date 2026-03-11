variable "host_project_id" {
  description = "The GCP project ID that hosts the VPC network."
  type        = string
}

variable "network" {
  description = "VPC network configuration."
  type = object({
    name         = string
    routing_mode = optional(string, "REGIONAL")
    description  = optional(string, "")
  })
}
