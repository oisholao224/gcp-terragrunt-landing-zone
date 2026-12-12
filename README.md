# GCP Terragrunt Landing Zone

[![ci](https://github.com/oisholao224/gcp-terragrunt-landing-zone/actions/workflows/ci.yml/badge.svg)](https://github.com/oisholao224/gcp-terragrunt-landing-zone/actions/workflows/ci.yml)
![Terraform](https://img.shields.io/badge/Terraform%20%2F%20OpenTofu-1.6%2B-7B42BC)
![Terragrunt](https://img.shields.io/badge/Terragrunt-0.69-1f6feb)
![GCP](https://img.shields.io/badge/Google%20Cloud-4285F4)

A production-style, multi-environment Google Cloud foundation: private VPC, private GKE, Cloud SQL for PostgreSQL on private IP, and just-in-time admin access through **Privileged Access Manager (PAM)**. It is built with Terragrunt, and **each environment is configured by exactly one `values.yaml`**.

> This is a clean-room reference implementation of patterns I've built and operated for multi-tenant transportation platforms on GCP. All names, project IDs, and CIDRs here are fictional.

---

## Why this design

| Problem I kept hitting | What this repo does |
|---|---|
| Environment drift from **branch-per-environment** repos (dev fixes never reaching prod, merge hell) | **Folder-per-environment on `main`**: `live/dev`, `live/prod`. Promotion is a diff between two YAML files. See [ADR-0001](docs/adr/0001-folders-over-branches.md). |
| Values scattered across dozens of `terragrunt.hcl` files | **One `values.yaml` per env**: unit files are 8-line wrappers. Adding an environment means copying one folder and editing one file. See [ADR-0002](docs/adr/0002-single-values-yaml.md). |
| Hardcoded IDs creeping into HCL | `scripts/check-no-hardcoding.sh` runs in CI and fails the build if an IP, region, or env literal appears in HCL. Even `mock_outputs` come from YAML. |
| Standing `Owner` / `container.admin` grants | **PAM entitlements**: time-boxed elevation, justification required, and approval-gated in prod. Every grant is audit-logged. |
| Partners need data, but copies and exports leak | `modules/analytics-hub`: a private BigQuery sharing exchange with **restricted export** and per-listing subscriber IAM. |
| Chicken-and-egg state bucket | `bootstrap/` creates the state bucket and enables APIs from the **same** `values.yaml`. |

## Architecture

```mermaid
flowchart LR
  subgraph proj["GCP project (per env)"]
    subgraph vpc["VPC (custom mode)"]
      sn1["subnet: gke-nodes<br/>+ pods / services ranges"]
      sn2["subnet: workloads"]
      nat["Cloud Router + NAT"]
      psa["Private Service Access"]
    end
    gke["Private GKE<br/>Workload Identity, Shielded nodes,<br/>Binary Authorization"]
    sql["Cloud SQL Postgres<br/>private IP, SSL-only, PITR"]
    pam["PAM entitlements<br/>JIT admin, approvals"]
  end
  sn1 --> gke
  psa --> sql
  gke -. egress .-> nat
  eng(("Engineer")) -- "request + justification" --> pam
  pam -- "time-boxed role" --> gke
  pam -- "time-boxed role" --> sql
```

## Layout

```
.
├── root.hcl                 # remote state + provider, generated from values.yaml
├── _units/                  # one definition per component (source, deps, inputs)
│   ├── network.hcl  gke.hcl  cloudsql.hcl  pam.hcl
├── live/
│   ├── dev/
│   │   ├── values.yaml      # ← the ONLY file that defines dev
│   │   └── network/ gke/ cloudsql/ pam/   (thin terragrunt.hcl wrappers)
│   └── prod/
│       ├── values.yaml      # ← the ONLY file that defines prod
│       └── ...
├── modules/                 # reusable Terraform modules
│   ├── network/  gke/  cloudsql/  pam/  analytics-hub/
├── bootstrap/               # state bucket + API enablement (local state, run once)
├── scripts/check-no-hardcoding.sh
└── docs/adr/
```

## Usage

```bash
# 0. Prereqs: gcloud auth application-default login, terraform or tofu, terragrunt

# 1. Bootstrap once per environment
tofu -chdir=bootstrap init
tofu -chdir=bootstrap apply -var values_file=../live/dev/values.yaml -state=state/dev.tfstate

# 2. Plan / apply the whole environment in dependency order
cd live/dev
terragrunt run-all plan
terragrunt run-all apply

# 3. Request just-in-time admin (example)
gcloud pam grants create \
  --entitlement=gke-admin-jit --requested-duration=3600s \
  --justification="INC-1234 node pool drain" \
  --location=global --project=acme-platform-dev
```

### Adding an environment

```bash
cp -r live/dev live/uat
$EDITOR live/uat/values.yaml   # project_id, CIDRs, sizes, PAM approvers
```

No HCL changes are needed.

## Security defaults

- Private GKE nodes, Workload Identity, Shielded VMs, Binary Authorization, and a least-privilege node SA (never the default compute SA)
- Cloud SQL with no public IP, `ENCRYPTED_ONLY` SSL, IAM database auth, and Query Insights; PITR in prod
- State bucket with versioning, public access prevention, and uniform bucket-level access
- Checkov scan in CI

## What's verified

CI runs `fmt`, `hclfmt`, `validate` on every module, and renders every unit with Terragrunt to catch YAML-to-HCL wiring errors. The modules were also planned offline against the rendered dev and prod inputs (dev: 19 resources, prod: 21).

---
Author: **OpeYemi Ishola**, Cloud / DevSecOps engineer · [Portfolio](https://oisholao224.github.io)
