output "subnets" {
  description = "Map of subnet name to subnet attributes (id, self_link, name, region, cidr)."
  value = {
    for k, s in google_compute_subnetwork.this : k => {
      id        = s.id
      self_link = s.self_link
      name      = s.name
      region    = s.region
      cidr      = s.ip_cidr_range
    }
  }
}

output "subnet_self_links" {
  description = "Map of subnet name to self_link. Useful for Cloud Run VPC connector config."
  value       = { for k, s in google_compute_subnetwork.this : k => s.self_link }
}

output "iam_binding_ids" {
  description = "Map of binding key to IAM member resource ID."
  value       = { for k, b in google_compute_subnetwork_iam_member.this : k => b.id }
}
