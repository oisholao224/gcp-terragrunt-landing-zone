output "exchange_id" {
  value = google_bigquery_analytics_hub_data_exchange.this.id
}

output "listing_ids" {
  value = { for k, l in google_bigquery_analytics_hub_listing.this : k => l.id }
}
