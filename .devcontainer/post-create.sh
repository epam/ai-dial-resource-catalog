#!/usr/bin/env bash
# Developer containers only (default and podman/); the ci/ config has no post-create step.
# Every step is skipped when its variable is unset, so a partial ~/devcontainer.env still works.
set -euo pipefail

[ -n "${GIT_USER_NAME:-}" ] && git config --global user.name "$GIT_USER_NAME"
[ -n "${GIT_USER_EMAIL:-}" ] && git config --global user.email "$GIT_USER_EMAIL"

# The VS Code credential helper copied from the host config points at a missing
# /tmp script and crashes; the token setup below replaces it.
git config --global --unset-all credential.helper || true
export GIT_TERMINAL_PROMPT=0

# GitHub (optional): gh authenticates from GH_TOKEN; make git use it for github.com.
if [ -n "${GH_TOKEN:-}" ]; then
  gh auth setup-git
fi

# The image has no ssh client, so an SSH GitHub remote makes `git pull` fail. This
# container-global rule reads such a remote as HTTPS without rewriting the checkout's own
# `.git/config`, which the host shares.
git config --global url.https://github.com/.insteadOf git@github.com:

# Cache Terraform provider plugins in the persistent home volume so re-inits are fast.
mkdir -p "$HOME/.terraform.d/plugin-cache"
if [ ! -e "$HOME/.terraformrc" ]; then
  echo "plugin_cache_dir = \"$HOME/.terraform.d/plugin-cache\"" > "$HOME/.terraformrc"
fi
