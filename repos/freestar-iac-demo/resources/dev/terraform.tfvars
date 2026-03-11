# TODO: replace with the actual GCP project ID for the dev application project
project_id = "freestar-dev-app"

env    = "dev"
region = "us-central1"

app_name  = "demo-app"
image_tag = "latest"

shared_state_bucket = "freestar-terraform-state"

# app_env_config is sensitive — supply it via an environment variable or a
# secret backend rather than committing the value here:
#
#   export TF_VAR_app_env_config='{"DB_HOST":"...","API_KEY":"..."}'
#
# app_env_config = ""
