# ADR-0002: One values.yaml per environment, nothing hardcoded in HCL

**Status:** Accepted

## Context
Values were spread across root locals, per-unit `inputs`, and `mock_outputs`. Adding an environment meant touching 20+ files, and copy-paste errors (wrong project ID in one unit) caused cross-environment incidents.

## Decision
- `root.hcl` and every `_units/*.hcl` read `find_in_parent_folders("values.yaml")`.
- Unit wrappers in `live/<env>/<unit>/terragrunt.hcl` contain only two `include` blocks.
- `mock_outputs` (used when planning before dependencies exist) are defined in values.yaml too, so even placeholder IDs are environment-correct.
- CI enforces the rule with `scripts/check-no-hardcoding.sh`.

## Consequences
- A new environment requires copying a folder and editing one file.
- The YAML schema is implicit; type safety comes from the strongly-typed module variables (with `validation` blocks), which fail at plan time.
