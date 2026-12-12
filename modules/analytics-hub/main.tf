# Private data sharing with BigQuery sharing (Analytics Hub): consumers subscribe to
# a read-only linked dataset in their own project, so nothing is copied, nothing is
# exported, and access can be revoked centrally.

resource "google_bigquery_analytics_hub_data_exchange" "this" {
  project          = var.project_id
  location         = var.location
  data_exchange_id = replace("${var.name_prefix}_${var.exchange.id}", "-", "_")
  display_name     = var.exchange.display_name
  description      = var.exchange.description
  primary_contact  = var.exchange.contact
}

resource "google_bigquery_analytics_hub_listing" "this" {
  for_each         = var.listings
  project          = var.project_id
  location         = var.location
  data_exchange_id = google_bigquery_analytics_hub_data_exchange.this.data_exchange_id
  listing_id       = each.key
  display_name     = each.value.display_name
  description      = each.value.description

  bigquery_dataset {
    dataset = "projects/${var.project_id}/datasets/${each.value.dataset_id}"
  }

  restricted_export_config {
    enabled               = true # subscribers cannot copy or export the data out
    restrict_query_result = true
  }
}

# Subscription rights are granted per listing, never on the whole exchange.
resource "google_bigquery_analytics_hub_listing_iam_member" "subscriber" {
  for_each = merge([
    for l, cfg in var.listings : { for m in cfg.subscribers : "${l}|${m}" => { listing = l, member = m } }
  ]...)
  project          = var.project_id
  location         = var.location
  data_exchange_id = google_bigquery_analytics_hub_data_exchange.this.data_exchange_id
  listing_id       = google_bigquery_analytics_hub_listing.this[each.value.listing].listing_id
  role             = "roles/analyticshub.subscriber"
  member           = each.value.member
}
