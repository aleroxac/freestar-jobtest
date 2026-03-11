variable "project_id" {
  description = "GCP project ID where Cloud Run services will be created."
  type        = string
}

variable "services" {
  description = "Map of Cloud Run service configurations keyed by service name."
  type = map(object({
    region = string
    image  = string

    allow_public_access = optional(bool, false)

    min_instance_count = optional(number, 0)
    max_instance_count = optional(number, 10)

    cpu            = optional(string, "1")
    memory         = optional(string, "512Mi")
    container_port = optional(number, 8080)

    secret_dotenv = optional(object({
      secret_name = string
      mount_path  = string
      version     = optional(string, "latest")
      filename    = optional(string, ".env")
    }))

    vpc_connector_name   = optional(string, "")
    vpc_connector_egress = optional(string, "PRIVATE_RANGES_ONLY")

    service_account_email = optional(string, "")

    labels = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, v in var.services :
      contains(["ALL_TRAFFIC", "PRIVATE_RANGES_ONLY"], v.vpc_connector_egress)
    ])
    error_message = "vpc_connector_egress must be ALL_TRAFFIC or PRIVATE_RANGES_ONLY for every service."
  }
}
