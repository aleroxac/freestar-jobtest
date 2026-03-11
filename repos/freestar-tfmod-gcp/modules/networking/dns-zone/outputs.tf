output "zone_names" {
  description = "Map of zone key to DNS managed zone name. Pass to dns-record module via zone_name."
  value       = { for k, z in google_dns_managed_zone.this : k => z.name }
}

output "zone_ids" {
  description = "Map of zone key to DNS managed zone ID."
  value       = { for k, z in google_dns_managed_zone.this : k => z.id }
}

output "name_servers" {
  description = "Map of zone key to authoritative name server list. Relevant for public zones needing NS delegation."
  value       = { for k, z in google_dns_managed_zone.this : k => z.name_servers }
}
