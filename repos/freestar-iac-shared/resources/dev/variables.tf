variable "project_id" {
  description = "The GCP project ID for the dev Shared VPC host project."
  type        = string
}

variable "env" {
  description = "Environment name used as a prefix for resource names."
  type        = string
  default     = "dev"
}

variable "regions" {
  description = "Primary and secondary GCP regions for this environment."
  type = object({
    primary   = string
    secondary = string
  })
  default = {
    primary   = "us-central1"
    secondary = "us-east1"
  }
}

variable "cidr_blocks" {
  description = "CIDR blocks for all subnets. PSC consumer endpoints consume single IPs from existing subnets and do not require a dedicated range."
  type = object({
    private_subnet_1 = string
    private_subnet_2 = string
    public_subnet_1  = string
    public_subnet_2  = string
  })
  default = {
    private_subnet_1 = "10.10.0.0/24"
    private_subnet_2 = "10.10.1.0/24"
    public_subnet_1  = "10.10.2.0/24"
    public_subnet_2  = "10.10.3.0/24"
  }
}

variable "service_projects" {
  description = "Map of GCP service projects to attach to the Shared VPC host project."
  type = map(object({
    project_id = string
  }))
  default = {}
}

variable "github_repositories" {
  description = "GitHub repositories (in 'org/repo' format) allowed to authenticate via Workload Identity Federation."
  type        = list(string)
  default     = ["freestar/freestar-app"]
}

variable "wif_service_account_emails" {
  description = "Service account emails that GitHub Actions workflows can impersonate via WIF."
  type        = list(string)
  default     = []
}

variable "dns_zone_name" {
  description = "The DNS name for the managed zone (must end with a dot)."
  type        = string
  default     = "dev.freestar.io."
}
