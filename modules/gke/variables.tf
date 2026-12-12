variable "project_id" {
  description = "GCP project that hosts the cluster."
  type        = string
}

variable "region" {
  description = "Default region (unused when location is zonal, kept for a uniform interface)."
  type        = string
}

variable "name_prefix" {
  description = "Prefix applied to every resource name."
  type        = string
}

variable "cluster_name" {
  description = "Short cluster name; final name is <name_prefix>-<cluster_name>."
  type        = string
}

variable "location" {
  description = "Region (regional cluster) or zone (zonal cluster)."
  type        = string
}

variable "release_channel" {
  description = "RAPID, REGULAR or STABLE."
  type        = string
}

variable "network_self_link" {
  description = "VPC self link."
  type        = string
}

variable "subnet_self_link" {
  description = "Subnet self link the nodes live in."
  type        = string
}

variable "pods_range_name" {
  description = "Secondary range name for pods."
  type        = string
}

variable "services_range_name" {
  description = "Secondary range name for services."
  type        = string
}

variable "master_ipv4_cidr_block" {
  description = "/28 for the control-plane peering."
  type        = string
}

variable "master_authorized_networks" {
  description = "CIDRs allowed to reach the control plane."
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
}

variable "enable_private_endpoint" {
  description = "When true the control plane has no public endpoint."
  type        = bool
}

variable "deletion_protection" {
  description = "Protect the cluster from terraform destroy."
  type        = bool
}

variable "node_pools" {
  description = "Node pool name => settings."
  type = map(object({
    machine_type   = string
    min_node_count = number
    max_node_count = number
    disk_size_gb   = number
    disk_type      = optional(string, "pd-balanced")
    spot           = optional(bool, false)
    labels         = optional(map(string), {})
    taints = optional(list(object({
      key    = string
      value  = string
      effect = string
    })), [])
  }))
}
