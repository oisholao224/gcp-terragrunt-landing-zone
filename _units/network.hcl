# Unit definition: VPC, subnets, Cloud NAT, Private Service Access.
locals {
  v    = yamldecode(file(find_in_parent_folders("values.yaml")))
  repo = dirname(find_in_parent_folders("root.hcl"))
}

terraform {
  source = "${local.repo}/modules//network"
}

inputs = {
  network_name           = local.v.network.name
  routing_mode           = local.v.network.routing_mode
  subnets                = local.v.network.subnets
  enable_cloud_nat       = local.v.network.cloud_nat.enabled
  nat_log_filter         = local.v.network.cloud_nat.log_filter
  private_service_access = local.v.network.private_service_access
}
