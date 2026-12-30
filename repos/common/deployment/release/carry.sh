#!/bin/bash
# Pipeline step 9.2a - the release PR carries its own generated files (main accepts pull requests only, so nothing is
# pushed to main by itself; I-084):
#   - the training documents of step 9.1b (TRAINING_DOCS, when set) and
#   - SOURCE-MAP.json in step with the files (checks/source_map.py), then the application's build: db/deploy (install / upgrade
#     scripts, dependency map) and docs/components/*/technical.md
# When something differs, one commit is pushed to the PR branch with a person's token (GH_TOKEN). With SKIP_CI=1 its
# message carries "[skip ci]": no second run starts, and the pipeline records its own check on that commit and merges
# it (workflow step 9.2a / 9.2b: nothing but generated files changed, and the tested commit is its parent). Without
# SKIP_CI the pipeline runs again on it (the version fingerprint is the same, so that run reuses the deployed
# database and merges). A head that is already such a commit is not carried again (no loop).
# Usage: carry.sh <pr branch> <tested head sha> <out file>   (env GH_TOKEN, GH_REPO, SKIP_CI; run from the repository root)
# Writes "carried" or "nothing" to <out file> (and the new head's sha to <out file>.sha when carried); exit 1 when the push fails.
set -euo pipefail
branch=${1:?pr branch}; sha=${2:?head sha}; out=${3:?out file}
root=$(pwd); wt=$(mktemp -d)
auth="AUTHORIZATION: basic $(printf 'x-access-token:%s' "${GH_TOKEN:?GH_TOKEN is not set}" | base64 -w0)"
mark="Pipeline: generated files"
git -c http.extraheader="$auth" fetch -q origin "$branch"
if [ "$(git rev-parse FETCH_HEAD)" != "$sha" ]; then
  echo "::error::the PR branch moved since the tested commit ${sha:0:7} - nothing carried, not merged"; exit 1
fi
if git log -1 --format=%s "$sha" | grep -qF "$mark"; then echo nothing > "$out"; echo "the head is the carried commit"; exit 0; fi
# a full tree even when job 9 has a sparse checkout (a PR that does not touch COMMON)
git -c core.sparseCheckout=false worktree add -q --detach "$wt" "$sha"
cd "$wt"
# the application of the run (APP_DIR = repos/<app>, default repos/common; I-106); another application is built after COMMON
app_rel=${APP_DIR:-repos/common}
APP_DIR=$app_rel python3 repos/common/deployment/checks/source_map.py
bash repos/common/build.sh > /dev/null
[ "$app_rel" = repos/common ] || bash "$app_rel/build.sh" > /dev/null
# the training documents of step 9.1b (made from the browser test's pictures) replace the committed ones; the videos are never in git
if [ -n "${TRAINING_DOCS:-}" ] && [ -d "$TRAINING_DOCS" ] && [ "$app_rel" = repos/common ]; then
  cp -r "$TRAINING_DOCS"/. "$app_rel/docs/components/"
fi
git add -A "$app_rel/SOURCE-MAP.json" "$app_rel/db/deploy" "$app_rel/docs/components"
if git diff --cached --quiet; then
  echo nothing > "$out"; echo "the generated files are up to date"
else
  git diff --cached --stat | tail -1
  git -c user.name="github-actions[bot]" -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
      commit -q -m "$mark (step 9.2a, tested ${sha:0:7})${SKIP_CI:+ [skip ci]}"
  git -c http.extraheader="$auth" push -q origin "HEAD:refs/heads/$branch"
  git rev-parse HEAD > "$out.sha"
  echo carried > "$out"; echo "carried to $branch: $(git log -1 --format=%h)"
fi
cd "$root"; git worktree remove --force "$wt"
