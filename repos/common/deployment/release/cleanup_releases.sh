#!/bin/bash
# Deletes old GitHub Releases, draft and published (Maintenance workflow, task cleanup-releases - I-410, #414).
# The pipeline makes one draft release per merged PR (<app>-<N>); this keeps the list short.
#   - the newest KEEP releases of each application (by number, draft or published) are never deleted
#   - APP all|COMMON|KYC, STATE draft|published|both, DAYS (0 = any age) narrow what is listed
#   - DRY_RUN=true (the default of the workflow) only lists; a deleted release (and its assets) cannot be restored
#   - a published release is deleted only with CONFIRM_PUBLISHED=true
#   - the tag is kept unless DELETE_TAGS=true
#   - nothing is deleted while the pipeline or the after-merge workflow is running (a release may be being built)
# Env: GH_TOKEN, REPO, APP, STATE, KEEP, DAYS, DELETE_TAGS, CONFIRM_PUBLISHED, DRY_RUN; run from anywhere.
set -euo pipefail
repo=${REPO:?REPO}; app=${APP:-all}; state=${STATE:-draft}; keep=${KEEP:-1}; days=${DAYS:-0}
delete_tags=${DELETE_TAGS:-false}; confirm=${CONFIRM_PUBLISHED:-false}; dry=${DRY_RUN:-true}
summary=${GITHUB_STEP_SUMMARY:-/dev/null}
[[ $keep =~ ^[0-9]+$ ]] || { echo "::error::keep must be a whole number"; exit 1; }
[[ $days =~ ^[0-9]+$ ]] || { echo "::error::older_than_days must be a whole number"; exit 1; }
case $app in all|COMMON|KYC) ;; *) echo "::error::application must be all, COMMON or KYC"; exit 1 ;; esac
case $state in draft|published|both) ;; *) echo "::error::status must be draft, published or both"; exit 1 ;; esac

cutoff=""
if [ "$days" -gt 0 ]; then cutoff=$(date -u -d "-$days days" +%Y-%m-%dT%H:%M:%SZ); fi

all=$(mktemp); list=$(mktemp)
gh api --paginate "repos/$repo/releases?per_page=100" | jq -s 'add // []' > "$all"
jq -r --arg app "$app" --arg state "$state" --argjson keep "$keep" --arg cutoff "$cutoff" '
  [ .[] | select(.tag_name | test("^[a-z]+-[0-9]+$"))
    | { id: .id, tag: .tag_name, name: (.name // .tag_name), draft: .draft,
        date: (.published_at // .created_at),
        app: (.tag_name | split("-")[0] | ascii_upcase), n: (.tag_name | split("-")[1] | tonumber) } ]
  | group_by(.app)
  | map(sort_by(-.n) | to_entries | map(.value + { rank: .key }))
  | add // []
  | map(select(.rank >= $keep))
  | map(select($app == "all" or .app == $app))
  | map(select($state == "both" or ($state == "draft" and .draft) or ($state == "published" and (.draft | not))))
  | map(select($cutoff == "" or .date < $cutoff))
  | .[] | [.id, .tag, .name, (if .draft then "draft" else "published" end), .date] | @tsv' "$all" > "$list"

total=$(wc -l < "$list")
{
  echo "### Releases: application \`$app\`, status \`$state\`, keep the newest $keep per application, older than $days day(s)"
  echo; echo "$total release(s) match."
  if [ "$total" -gt 0 ]; then
    echo; echo "| Release | Tag | Status | Date |"; echo "|---|---|---|---|"
    while IFS=$'\t' read -r _ tag name st date; do echo "| $name | $tag | $st | $date |"; done < "$list"
  fi
} >> "$summary"

if [ "$dry" = true ]; then
  echo "Dry run - nothing deleted. Matching releases (id, tag, name, status, date):"
  cat "$list"
  echo; echo "Dry run: nothing deleted (run again without dry run to delete them)." >> "$summary"
  exit 0
fi

# a release may be being built: wait for the pipeline and the after-merge workflow
for wf in pipeline.yml after-merge.yml; do
  for st in queued in_progress; do
    n=$(gh api "repos/$repo/actions/workflows/$wf/runs?status=$st&per_page=1" -q .total_count)
    if [ "$n" -gt 0 ]; then
      echo "::error::$wf has $n run(s) $st - a release may be being built; nothing deleted. Run again when it has finished."
      echo "Nothing deleted: $wf is running." >> "$summary"
      exit 1
    fi
  done
done

deleted=0; skipped=0; failed=0
while IFS=$'\t' read -r id tag name st _; do
  if [ "$st" = published ] && [ "$confirm" != true ]; then
    skipped=$((skipped + 1)); echo "skipped published release $name ($tag): tick \"yes, delete published releases\""
    continue
  fi
  if gh api -X DELETE "repos/$repo/releases/$id" > /dev/null 2>&1; then
    deleted=$((deleted + 1)); echo "deleted $st release $name ($tag)"
    if [ "$delete_tags" = true ]; then
      gh api -X DELETE "repos/$repo/git/refs/tags/$tag" > /dev/null 2>&1 || echo "::warning::tag $tag could not be deleted"
    fi
  else
    failed=$((failed + 1)); echo "::warning::could not delete release $name ($tag)"
  fi
done < "$list"
echo "deleted $deleted release(s), $skipped skipped, $failed could not be deleted"
echo "Deleted $deleted release(s); $skipped skipped (published, not confirmed); $failed could not be deleted." >> "$summary"
