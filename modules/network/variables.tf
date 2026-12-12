variable "project_id" {
  description = "GCP project that hosts the network."
  type        = string
}

variable "region" {
  description = "Default region for regional resources (router, NAT)."
  type        = string
}

variable "name_prefix" {
  description = "Prefix applied to every resource name, e.g. acme-dev."
  type        = string
}

variable "network_name" {
  description = "Short VPC name; the final name is <name_prefix>-<network_name>."
  type        = string
}

variable "routing_mode" {
  description = "REGIONAL or GLOBAL."
  type        = string
  validation {
    condition     = contains(["REGIONAL", "GLOBAL"], var.routing_mode)
    error_message = "routing_mode must be REGIONAL or GLOBAL."
  }
}

variable "subnets" {
  description = "Map of subnet key => settings. Secondary ranges are keyed by range name."
  type = map(object({
    region           = string
    cidr             = string
    flow_logs        = optional(bool, true)
    secondary_ranges = optional(map(string), {})
  }))
}

variable "enable_cloud_nat" {
  description = "Create a Cloud Router + Cloud NAT for private egress."
  type        = bool
}

variable "nat_log_filter" {
  description = "Cloud NAT log filter: ERRORS_ONLY, TRANSLATIONS_ONLY or ALL."
  type        = string
}

variable "private_service_access" {
  description = "Private Service Access range used by managed services such as Cloud SQL."
  type = object({
    enabled       = bool
    address       = string
    prefix_length = number
  })
}
