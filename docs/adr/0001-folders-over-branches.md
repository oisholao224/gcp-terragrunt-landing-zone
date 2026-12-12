# ADR-0001: Folder-per-environment on `main` instead of branch-per-environment

**Status:** Accepted

## Context
The original bootstrap repo kept one long-lived Git branch per environment (`dev`, `test`, `uat`, `prod`). In practice:

- Fixes landed on one branch and silently never reached the others.
- Promotion meant cherry-picks and merge conflicts in generated files.
- Reviewers couldn't see "what is different between UAT and prod" without diffing branches.
- CI had to be duplicated or branch-aware.

## Decision
All environments live on `main` as sibling folders under `live/`. The only per-environment artifact is `live/<env>/values.yaml`.

## Consequences
- `diff live/uat/values.yaml live/prod/values.yaml` *is* the promotion review.
- Module changes reach every environment through one PR, and are rolled out env-by-env with `terragrunt run-all apply` in each folder.
- Access control moves from branch protection to CODEOWNERS on `live/prod/**`.
- Migration path used: freeze branches, copy each branch's config into its folder, normalise into values.yaml, `terraform state` remains untouched because the GCS prefix is preserved.
