output "network_id" {
  description = "VPC resource ID."
  value       = google_compute_network.this.id
}

output "network_name" {
  description = "VPC name."
  value       = google_compute_network.this.name
}

output "network_self_link" {
  description = "VPC self link."
  value       = google_compute_network.this.self_link
}

output "subnets" {
  description = "Subnet key => id, self_link, region, cidr."
  value = {
    for k, s in google_compute_subnetwork.this : k => {
      id        = s.id
      self_link = s.self_link
      region    = s.region
      cidr      = s.ip_cidr_range
    }
  }
}

output "psa_connection_id" {
  description = "Private Service Access connection ID (empty when disabled)."
  value       = try(google_service_networking_connection.psa[0].id, "")
}
