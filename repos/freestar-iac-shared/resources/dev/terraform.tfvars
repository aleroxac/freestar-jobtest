# TODO: Replace with the actual GCP project ID for the dev host project
project_id = "freestar-dev-host"

env = "dev"

regions = {
  primary   = "us-central1"
  secondary = "us-east1"
}

cidr_blocks = {
  private_subnet_1 = "10.10.0.0/24"
  private_subnet_2 = "10.10.1.0/24"
  public_subnet_1  = "10.10.2.0/24"
  public_subnet_2  = "10.10.3.0/24"
  vpc_connector    = "10.10.4.0/28"
}

# Attach service projects that will use this Shared VPC.
# Example:
# service_projects = {
#   dev-app = { project_id = "freestar-dev-app" }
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
#   "deployer@freestar-dev-host.iam.gserviceaccount.com",
# ]
wif_service_account_emails = []

dns_zone_name = "dev.freestar.io."
