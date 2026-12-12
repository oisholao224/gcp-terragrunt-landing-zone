output "entitlement_ids" {
  description = "Entitlement ID => full resource name."
  value       = { for k, e in google_privileged_access_manager_entitlement.this : k => e.id }
}
