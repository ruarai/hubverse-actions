#!/usr/bin/env bash
set -euo pipefail

# Prepare a GitLab validation job: install the job's own tools, make the merge
# request's base commit available to git diff, and install R packages along
# with the system libraries they need.
#
# We don't add tzdata-legacy (unlike the GitHub validate-config/action.yaml),
# instead requiring that any hubs switching to GitLab will deprecate the legacy
# timezone strings
#
# Usage: gitlab/setup.sh <pak-spec>...
# install-deps.R also reads EXTRA_PACKAGES and EXTRA_REPOSITORIES.

# jq and curl are used by mr-comment.sh.
if ! command -v jq >/dev/null || ! command -v curl >/dev/null; then
  if command -v apt-get >/dev/null; then
    apt-get update -qq
    apt-get install -y -qq --no-install-recommends jq curl
  fi
fi

if [ -n "${CI_MERGE_REQUEST_DIFF_BASE_SHA:-}" ] &&
  ! git cat-file -e "${CI_MERGE_REQUEST_DIFF_BASE_SHA}^{commit}" 2>/dev/null; then
  git fetch --no-tags origin "${CI_MERGE_REQUEST_DIFF_BASE_SHA}"
fi

Rscript "$(dirname "$0")/install-deps.R" "$@"
