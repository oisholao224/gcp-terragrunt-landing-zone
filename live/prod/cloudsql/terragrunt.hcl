# Thin unit wrapper — all configuration lives in ../values.yaml and _units/cloudsql.hcl.
include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "unit" {
  path = "${dirname(find_in_parent_folders("root.hcl"))}/_units/cloudsql.hcl"
}
