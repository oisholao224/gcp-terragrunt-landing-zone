# -----------------------------------------------------------------------------
# Bootstrap — run ONCE per environment, with local state, before live/<env>.
# Creates the remote-state bucket and enables required APIs. It reads the
# same values.yaml as the live stack, so there is still one source of truth.
#
#   tofu -chdir=bootstrap init
#   tofu -chdir=bootstrap apply -var values_file=../live/dev/values.yaml \
#        -state=state/dev.tfstate
# -----------------------------------------------------------------------------

terraform {
  required_version = ">= 1.6.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.10"
    }
  }
}

variable "values_file" {
  description = "Path to the environment's values.yaml."
  type        = string
}

variable "apis" {
  description = "Project services the landing zone depends on."
  type        = list(string)
  default = [
    "compute.googleapis.com",
    "container.googleapis.com",
    "sqladmin.googleapis.com",
    "servicenetworking.googleapis.com",
    "privilegedaccessmanager.googleapis.com",
    "artifactregistry.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "iam.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com",
  ]
}

locals {
  v = yamldecode(file(var.values_file))
}

provider "google" {
  project = local.v.project_id
  region  = local.v.region
}

resource "google_project_service" "this" {
  for_each           = toset(var.apis)
  project            = local.v.project_id
  service            = each.value
  disable_on_destroy = false
}

resource "google_storage_bucket" "state" {
  project                     = local.v.project_id
  name                        = local.v.state.bucket
  location                    = local.v.state.location
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false
  labels                      = local.v.labels

  versioning {
    enabled = true
  }

  lifecycle_rule {
    condition {
      num_newer_versions = 20
    }
    action {
      type = "Delete"
    }
  }
}

output "state_bucket" {
  value = google_storage_bucket.state.name
}
