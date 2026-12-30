#!/bin/bash
# Run before every push (Claude and people): the pipeline's offline checks that can run without a database or GitHub, in the
# order of job 1, so a push does not fail a step that was checkable here. Not covered here (only the pipeline can run them):
# the APEXlang validate (1.5, sqlcl), PMD (1.6) and every database / browser job. The code lint (1.1) runs here when pip can
# install shellcheck and actionlint (a throw-away virtual environment).
# Usage: bash repos/common/deployment/checks/prepush.sh [base ref, default origin/main]   (from the repository root)
set -uo pipefail
base=${1:-origin/main}
root=$(git rev-parse --show-toplevel); cd "$root" || exit 1
rc=0
step() { local name=$1; shift; if "$@" > /tmp/prepush.out 2>&1; then echo "PASS $name"; else echo "FAIL $name"; sed 's/^/    /' /tmp/prepush.out | tail -15; rc=1; fi; }
for app in common kyc; do
  [ -f "repos/$app/build.sh" ] || continue
  changed=$(git diff --name-only "$base" HEAD -- "repos/$app" | head -1)
  [ -n "$changed" ] || [ "$app" = common ] || continue
  step "$app build (1.4)" bash "repos/$app/build.sh"
  step "$app source map (1.1a)" env APP_DIR="repos/$app" python3 repos/common/deployment/checks/source_map.py --check
  step "$app test data (1.6a)" env APP_DIR="repos/$app" python3 repos/common/deployment/checks/test_data.py .
done
step "PR checks - static rules and docs (1.2, 1.3)" python3 repos/common/deployment/checks/pr_checks.py --base "$base"
# every changed page, shared component and workflow file must parse
for f in $(git diff --name-only "$base" HEAD | grep -E '\.apx$'); do
  [ -f "$f" ] && step "parse $f" python3 repos/common/tests/apxparse.py "$f"
done
for f in $(git diff --name-only "$base" HEAD | grep -E '^\.github/(workflows|actions)/.*\.ya?ml$'); do
  [ -f "$f" ] && step "yaml $f" python3 -c "import sys,yaml;yaml.safe_load(open(sys.argv[1]))" "$f"
done
for f in $(git diff --name-only "$base" HEAD | grep -E '^repos/common/deployment/.*\.sh$'); do
  [ -f "$f" ] && step "bash syntax $f" bash -n "$f"
done
# a workflow, action or pipeline script changed: the pipeline's own lint (1.1: actionlint + shellcheck, the same finding level)
if git diff --name-only "$base" HEAD | grep -qE '^repos/common/deployment/|^\.github/'; then
  if ! command -v actionlint > /dev/null || ! command -v shellcheck > /dev/null; then
    venv=${TMPDIR:-/tmp}/prepush-lint-venv
    # the pipeline's own pinned versions (requirements-lint.txt), so a finding here is a finding there
    [ -x "$venv/bin/actionlint" ] || { python3 -m venv "$venv" && "$venv/bin/pip" install -q --require-hashes -r repos/common/deployment/requirements-lint.txt; } > /dev/null 2>&1
    export PATH="$venv/bin:$PATH"
  fi
  if command -v actionlint > /dev/null && command -v shellcheck > /dev/null; then
    step "pipeline lint (1.1)" bash repos/common/deployment/checks/run.sh lint
  else
    echo "SKIP pipeline lint (1.1): shellcheck / actionlint could not be installed here"
  fi
fi
# a pipeline script changed: the dry run of the database jobs
if git diff --name-only "$base" HEAD | grep -qE '^repos/common/deployment/(db|checks|release)/|^\.github/'; then
  step "dry run of the database jobs (1.1)" bash repos/common/deployment/checks/dryrun.sh
fi
git diff --quiet || { echo "WARN uncommitted changes (a build may have regenerated files): commit them"; rc=1; }
[ "$rc" -eq 0 ] && echo "ALL offline checks passed" || echo "SOME offline checks failed"
exit "$rc"
