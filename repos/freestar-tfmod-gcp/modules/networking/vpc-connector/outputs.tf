output "connector_ids" {
  description = "Map of connector key to VPC Access Connector ID."
  value       = { for k, c in google_vpc_access_connector.this : k => c.id }
}

output "connector_self_links" {
  description = "Map of connector key to VPC Access Connector self_link. Pass this to Cloud Run's vpc_access.connector field."
  value       = { for k, c in google_vpc_access_connector.this : k => c.self_link }
}

output "connector_states" {
  description = "Map of connector key to current connector state."
  value       = { for k, c in google_vpc_access_connector.this : k => c.state }
}
