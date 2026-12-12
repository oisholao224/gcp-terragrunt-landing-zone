# Unit definition: Privileged Access Manager just-in-time entitlements.
locals {
  v    = yamldecode(file(find_in_parent_folders("values.yaml")))
  repo = dirname(find_in_parent_folders("root.hcl"))
}

terraform {
  source = "${local.repo}/modules//pam"
}

inputs = {
  entitlements = local.v.pam.entitlements
}
