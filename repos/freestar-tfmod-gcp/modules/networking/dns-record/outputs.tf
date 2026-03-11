output "record_ids" {
  description = "Map of record key to DNS record set ID."
  value       = { for k, r in google_dns_record_set.this : k => r.id }
}
