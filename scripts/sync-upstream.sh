#!/usr/bin/env bash
# Merge mattpocock/skills main into this fork's main and push.
# The scheduled workflow runs this; run it by hand when that job fails
# (for example when upstream changed a workflow file, which the workflow's
# own token is not allowed to push).
set -euo pipefail

git remote get-url upstream >/dev/null 2>&1 ||
  git remote add upstream https://github.com/mattpocock/skills.git
git fetch upstream main
git checkout main
git pull --ff-only origin main

if git merge-base --is-ancestor upstream/main HEAD; then
  echo "Already up to date with upstream."
  exit 0
fi

git -c user.name="${GIT_AUTHOR_NAME:-$(git config user.name)}" \
    -c user.email="${GIT_AUTHOR_EMAIL:-$(git config user.email)}" \
    merge --no-edit upstream/main
git push origin main
