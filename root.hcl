# -----------------------------------------------------------------------------
# root.hcl — shared configuration inherited by every unit under live/<env>/.
#
# Single source of truth: each environment folder holds ONE values.yaml.
# Nothing environment-specific (project IDs, regions, names, CIDRs, buckets)
# is hardcoded in HCL — it is all read from that file.
# -----------------------------------------------------------------------------

locals {
  values_file = find_in_parent_folders("values.yaml")
  v           = yamldecode(file(local.values_file))
}

remote_state {
  backend = "gcs"

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = {
    project              = local.v.project_id
    location             = local.v.state.location
    bucket               = local.v.state.bucket
    prefix               = "${local.v.state.prefix}/${path_relative_to_include()}"
    skip_bucket_creation = true # bucket is created by bootstrap/
  }
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  # Modules declare required_providers in their own versions.tf.
  contents = <<-EOF
    terraform {
      required_version = "${local.v.versions.terraform}"
    }

    provider "google" {
      project        = "${local.v.project_id}"
      region         = "${local.v.region}"
      default_labels = ${jsonencode(local.v.labels)}
    }
  EOF
}

# Common inputs every module accepts.
inputs = {
  project_id  = local.v.project_id
  region      = local.v.region
  name_prefix = "${local.v.name_prefix}-${local.v.environment}"
}
