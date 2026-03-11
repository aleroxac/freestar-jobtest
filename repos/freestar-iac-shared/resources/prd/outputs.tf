output "vpc_id" {
  description = "The ID of the prd VPC network."
  value       = module.vpc.network_id
}

output "vpc_self_link" {
  description = "The self_link of the prd VPC network."
  value       = module.vpc.network_self_link
}

output "shared_vpc_host_project_id" {
  description = "The project ID configured as the Shared VPC host."
  value       = module.shared_vpc.host_project_id
}

output "subnet_self_links" {
  description = "Map of subnet name to self_link for all prd subnets."
  value       = module.subnets.subnet_self_links
}

output "wif_pool_name" {
  description = "Full resource name of the Workload Identity Pool."
  value       = module.wif.pool_name
}

output "wif_provider_name" {
  description = "Full resource name of the Workload Identity Pool Provider."
  value       = module.wif.provider_name
}

output "dns_zone_names" {
  description = "Map of zone key to Cloud DNS managed zone name."
  value       = module.dns_zone.zone_names
}

output "dns_name_servers" {
  description = "Map of zone key to authoritative name server list. Configure these at your domain registrar."
  value       = module.dns_zone.name_servers
}

# When psc_endpoints module is enabled, expose the endpoint IPs so that
# downstream stacks (e.g., application IAC repos) can build DNS records or
# pass connection strings to their services:
#
# output "psc_endpoint_ips" {
#   description = "Map of endpoint key to the private IP of each PSC consumer endpoint."
#   value       = module.psc_endpoints.endpoint_ips
# }
