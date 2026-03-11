output "names" {
  description = "Map of address key to global address name."
  value       = { for k, a in google_compute_global_address.this : k => a.name }
}

output "addresses" {
  description = "Map of address key to the allocated IP address."
  value       = { for k, a in google_compute_global_address.this : k => a.address }
}

output "self_links" {
  description = "Map of address key to global address self_link."
  value       = { for k, a in google_compute_global_address.this : k => a.self_link }
}
