variable "project_id" {
  description = "Publisher project that owns the source datasets."
  type        = string
}

variable "region" {
  description = "Unused; kept for a uniform module interface."
  type        = string
}

variable "name_prefix" {
  description = "Prefix applied to exchange IDs."
  type        = string
}

variable "location" {
  description = "BigQuery location of the exchange and shared datasets (e.g. US)."
  type        = string
}

variable "exchange" {
  description = "Private data exchange settings."
  type = object({
    id           = string
    display_name = string
    description  = string
    contact      = string
  })
}

variable "listings" {
  description = "Listing ID => shared dataset and the principals allowed to subscribe."
  type = map(object({
    display_name = string
    description  = string
    dataset_id   = string
    subscribers  = list(string)
  }))
}
