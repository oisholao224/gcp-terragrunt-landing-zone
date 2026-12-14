#!/usr/bin/env bash
# Fails if environment-specific values leak into HCL instead of values.yaml.
set -euo pipefail
cd "$(dirname "$0")/.."

patterns=(
  '[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}'   # IPs / CIDRs
  'us-[a-z]+[0-9]|europe-[a-z]+[0-9]|asia-[a-z]+[0-9]' # regions / zones
  '"(dev|test|uat|staging|prod)"'                     # env names as literals
)

fail=0
for p in "${patterns[@]}"; do
  if grep -rEn --include='*.hcl' "$p" root.hcl _units live; then
    echo "::error::Hardcoded value matching /$p/ found — move it to values.yaml"
    fail=1
  fi
done

[ "$fail" -eq 0 ] && echo "No hardcoded environment values in HCL."
exit "$fail"
