output "nat_names" {
  description = "Map of NAT key to Cloud NAT name."
  value       = { for k, n in google_compute_router_nat.this : k => n.name }
}
