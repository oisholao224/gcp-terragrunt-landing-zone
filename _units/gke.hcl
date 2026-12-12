# Unit definition: private GKE Standard cluster + node pools.
locals {
  v    = yamldecode(file(find_in_parent_folders("values.yaml")))
  repo = dirname(find_in_parent_folders("root.hcl"))
}

terraform {
  source = "${local.repo}/modules//gke"
}

dependency "network" {
  config_path                             = "${get_terragrunt_dir()}/../network"
  mock_outputs                            = local.v.mock_outputs.network
  mock_outputs_allowed_terraform_commands = local.v.mock_outputs.allowed_commands
}

inputs = {
  cluster_name               = local.v.gke.cluster_name
  location                   = local.v.gke.location
  release_channel            = local.v.gke.release_channel
  network_self_link          = dependency.network.outputs.network_self_link
  subnet_self_link           = dependency.network.outputs.subnets[local.v.gke.subnet].self_link
  pods_range_name            = local.v.gke.pods_range_name
  services_range_name        = local.v.gke.services_range_name
  master_ipv4_cidr_block     = local.v.gke.master_ipv4_cidr_block
  master_authorized_networks = local.v.gke.master_authorized_networks
  enable_private_endpoint    = local.v.gke.enable_private_endpoint
  deletion_protection        = local.v.gke.deletion_protection
  node_pools                 = local.v.gke.node_pools
}
