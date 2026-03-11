terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }

  backend "gcs" {
    bucket = "freestar-terraform-state" # TODO: replace with your actual GCS bucket
    prefix = "freestar-iac-shared/prd"
  }
}

provider "google" {
  project = var.project_id
  region  = var.regions.primary
}
