variable "project_id" {
  description = "GCP project."
  type        = string
}

variable "region" {
  description = "Region for the instance."
  type        = string
}

variable "name_prefix" {
  description = "Prefix applied to every resource name."
  type        = string
}

variable "instance_name" {
  description = "Short instance name; final name is <name_prefix>-<instance_name>."
  type        = string
}

variable "database_version" {
  description = "e.g. POSTGRES_16."
  type        = string
}

variable "tier" {
  description = "Machine tier, e.g. db-custom-2-7680. Right-size with the cloudsql-rightsizer tool."
  type        = string
}

variable "edition" {
  description = "ENTERPRISE or ENTERPRISE_PLUS."
  type        = string
}

variable "availability_type" {
  description = "ZONAL or REGIONAL (HA)."
  type        = string
}

variable "disk_size_gb" {
  description = "Initial disk size."
  type        = number
}

variable "disk_autoresize" {
  description = "Allow storage auto-grow."
  type        = bool
}

variable "database_flags" {
  description = "Postgres flags as name => value."
  type        = map(string)
}

variable "databases" {
  description = "Databases to create."
  type        = list(string)
}

variable "backup" {
  description = "Backup and PITR settings."
  type = object({
    enabled                        = bool
    start_time                     = string
    point_in_time_recovery_enabled = bool
    retained_backups               = number
    transaction_log_retention_days = number
  })
}

variable "maintenance_window" {
  description = "Maintenance window (day 1=Mon..7=Sun, hour UTC)."
  type = object({
    day          = number
    hour         = number
    update_track = string
  })
}

variable "deletion_protection" {
  description = "Protect against destroy (both Terraform and API)."
  type        = bool
}

variable "network_self_link" {
  description = "VPC self link for private IP."
  type        = string
}

variable "psa_connection_id" {
  description = "Private Service Access connection ID; forces ordering after PSA exists."
  type        = string
}
