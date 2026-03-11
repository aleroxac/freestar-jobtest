output "rule_ids" {
  description = "Map of rule name to firewall rule ID."
  value       = { for k, r in google_compute_firewall.this : k => r.id }
}

output "rule_self_links" {
  description = "Map of rule name to firewall rule self_link."
  value       = { for k, r in google_compute_firewall.this : k => r.self_link }
}
