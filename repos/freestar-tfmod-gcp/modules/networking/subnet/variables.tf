variable "host_project_id" {
  description = "The GCP project ID where the subnets reside (the Shared VPC host project)."
  type        = string
}

variable "network_self_link" {
  description = "Self-link of the VPC network to create the subnets in."
  type        = string
}

variable "subnets" {
  description = "Map of subnet configurations keyed by subnet name. The map key is used as the subnet name."
  type = map(object({
    region                = string
    cidr                  = string
    private_google_access = optional(bool, true)
    description           = optional(string, "")
    flow_logs             = optional(bool, false)
    secondary_ranges = optional(list(object({
      name = string
      cidr = string
    })), [])
  }))
  default = {}
}

variable "iam_bindings" {
  description = "Map of IAM bindings keyed by an arbitrary identifier. Each entry grants a service account roles/compute.networkUser on the specified subnet. The subnet_name must match a key in the subnets variable."
  type = map(object({
    service_account = string
    subnet_name     = string
  }))
  default = {}
}
