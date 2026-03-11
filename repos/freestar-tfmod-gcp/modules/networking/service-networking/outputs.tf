output "endpoint_ips" {
  description = "Map of endpoint key to the private IP address of the PSC consumer endpoint."
  value       = { for k, a in google_compute_address.this : k => a.address }
}

output "endpoint_self_links" {
  description = "Map of endpoint key to the PSC consumer forwarding rule self_link."
  value       = { for k, r in google_compute_forwarding_rule.this : k => r.self_link }
}
