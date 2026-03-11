output "router_names" {
  description = "Map of router key to Cloud Router name."
  value       = { for k, r in google_compute_router.this : k => r.name }
}

output "router_self_links" {
  description = "Map of router key to Cloud Router self_link."
  value       = { for k, r in google_compute_router.this : k => r.self_link }
}
