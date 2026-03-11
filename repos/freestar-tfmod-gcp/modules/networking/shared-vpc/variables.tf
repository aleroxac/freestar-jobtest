variable "host_project_id" {
  description = "The GCP project ID to enable as the Shared VPC host project."
  type        = string
}

variable "service_projects" {
  description = "Map of service project configurations to attach to the Shared VPC host. Key is an arbitrary identifier."
  type = map(object({
    project_id = string
  }))
  default = {}
}
