variable "project_id" {
  description = "GCP project ID where the demo app resources will be created."
  type        = string
}

variable "env" {
  description = "Environment name used as a prefix for all resource names."
  type        = string
  default     = "dev"
}

variable "region" {
  description = "Primary GCP region for all resources."
  type        = string
  default     = "us-central1"
}

variable "app_name" {
  description = "Application name used for resource naming."
  type        = string
  default     = "demo-app"
}

variable "image_tag" {
  description = "Container image tag to deploy on Cloud Run."
  type        = string
  default     = "latest"
}

variable "app_env_config" {
  description = "Dotenv-formatted string (KEY=VALUE lines) stored as a Secret Manager secret and mounted as /app/.env in the container."
  type        = string
  sensitive   = true
  default     = ""
}

variable "shared_state_bucket" {
  description = "GCS bucket that holds the freestar-iac-shared Terraform state."
  type        = string
  default     = "freestar-terraform-state"
}
