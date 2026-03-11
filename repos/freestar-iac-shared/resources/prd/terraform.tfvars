# TODO: Replace with the actual GCP project ID for the prd host project
project_id = "freestar-prd-host"

env = "prd"

regions = {
  primary   = "us-central1"
  secondary = "us-east1"
}

cidr_blocks = {
  private_subnet_1 = "10.20.0.0/24"
  private_subnet_2 = "10.20.1.0/24"
  public_subnet_1  = "10.20.2.0/24"
  public_subnet_2  = "10.20.3.0/24"
  vpc_connector    = "10.20.4.0/28"
}

# Attach service projects that will use this Shared VPC.
# Example:
# service_projects = {
#   prd-app = { project_id = "freestar-prd-app" }
# }
service_projects = {}

# GitHub repositories allowed to authenticate via WIF.
# Format: "org/repo"
github_repositories = [
  "freestar/freestar-app",
]

# Service accounts that GitHub Actions can impersonate.
# Example:
# wif_service_account_emails = [
#   "deployer@freestar-prd-host.iam.gserviceaccount.com",
# ]
wif_service_account_emails = []

# Apex domain for production. After applying, delegate the
# name servers shown in the outputs to your domain registrar.
dns_zone_name = "freestar.io."
