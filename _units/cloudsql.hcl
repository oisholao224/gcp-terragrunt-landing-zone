# Unit definition: Cloud SQL for PostgreSQL on private IP.
locals {
  v    = yamldecode(file(find_in_parent_folders("values.yaml")))
  repo = dirname(find_in_parent_folders("root.hcl"))
}

terraform {
  source = "${local.repo}/modules//cloudsql"
}

dependency "network" {
  config_path                             = "${get_terragrunt_dir()}/../network"
  mock_outputs                            = local.v.mock_outputs.network
  mock_outputs_allowed_terraform_commands = local.v.mock_outputs.allowed_commands
}

inputs = {
  instance_name       = local.v.cloudsql.instance_name
  database_version    = local.v.cloudsql.database_version
  tier                = local.v.cloudsql.tier
  edition             = local.v.cloudsql.edition
  availability_type   = local.v.cloudsql.availability_type
  disk_size_gb        = local.v.cloudsql.disk_size_gb
  disk_autoresize     = local.v.cloudsql.disk_autoresize
  database_flags      = local.v.cloudsql.database_flags
  databases           = local.v.cloudsql.databases
  backup              = local.v.cloudsql.backup
  maintenance_window  = local.v.cloudsql.maintenance_window
  deletion_protection = local.v.cloudsql.deletion_protection
  network_self_link   = dependency.network.outputs.network_self_link
  psa_connection_id   = dependency.network.outputs.psa_connection_id
}
