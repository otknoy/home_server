#!/usr/bin/env bash

set -euo pipefail

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

update_yaml() {
  local url=$1 destination=$2 staging
  staging=$(mktemp "${destination}.tmp.XXXXXX")
  if ! curl -fsSL "$url" -o "$staging" || [[ ! -s "$staging" ]]; then
    rm -f -- "$staging"
    return 1
  fi
  chmod 644 -- "$staging"
  mv -- "$staging" "$destination"
}

# Update these tags deliberately.
# renovate: datasource=github-tags depName=argoproj/argo-cd versioning=semver
ARGOCD_TAG=v3.6.3

update_yaml "https://raw.githubusercontent.com/argoproj/argo-cd/$ARGOCD_TAG/manifests/install.yaml" \
  "$script_dir/bootstrap/argocd/upstream/install.yaml"

find "$script_dir/bootstrap/argocd/upstream" \
  -type f \( -name '*.yaml' -o -name '*.yml' \) -print0 |
  xargs -0 yamlfmt
