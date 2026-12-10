#!/usr/bin/env bash
set -euo pipefail

# Prepare a GitLab validation job: install the job's own tools, make the merge
# request's base commit available to git diff, and install R packages along
# with the system libraries they need.
#
# Usage: gitlab/setup.sh <pak-spec>...
# install-deps.R also reads EXTRA_PACKAGES and EXTRA_REPOSITORIES.

# jq and curl are used by mr-comment.sh. tzdata-legacy provides legacy timezone
# names (e.g. US/Eastern) that some hubs' admin.json use for the submission
# window check.
if ! command -v jq >/dev/null || ! command -v curl >/dev/null || [ ! -f /usr/share/zoneinfo/US/Eastern ]; then
  if command -v apt-get >/dev/null; then
    apt-get update -qq
    pkgs="jq curl"
    if apt-cache show tzdata-legacy >/dev/null 2>&1; then pkgs="$pkgs tzdata-legacy"; fi
    apt-get install -y -qq --no-install-recommends $pkgs
  fi
fi

if [ -n "${CI_MERGE_REQUEST_DIFF_BASE_SHA:-}" ] &&
  ! git cat-file -e "${CI_MERGE_REQUEST_DIFF_BASE_SHA}^{commit}" 2>/dev/null; then
  git fetch --no-tags origin "${CI_MERGE_REQUEST_DIFF_BASE_SHA}"
fi

Rscript "$(dirname "$0")/install-deps.R" "$@"
