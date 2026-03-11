variable "project_id" {
  description = "The GCP project ID where the VPC Access Connectors will be created. For Shared VPC this is the service project."
  type        = string
}

variable "connectors" {
  description = "Map of Serverless VPC Access Connector configurations keyed by an arbitrary identifier."
  type = map(object({
    name          = string
    region        = string
    machine_type  = optional(string, "e2-micro")
    min_instances = optional(number, 2)
    max_instances = optional(number, 3)
    # Subnet-based (recommended for Shared VPC). subnet_project_id defaults to project_id.
    subnet_name       = optional(string, null)
    subnet_project_id = optional(string, null)
    # Network + CIDR-based (used when not referencing a Shared VPC subnet).
    network_name  = optional(string, null)
    ip_cidr_range = optional(string, null)
  }))
  default = {}
}
