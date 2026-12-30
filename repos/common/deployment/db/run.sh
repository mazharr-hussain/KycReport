#!/bin/bash
# COMMON pipeline - the database jobs on the validation ADB (environment "Oracle_Dev_DB"). One call per pipeline job:
#   run.sh setup               3   DB setup: 3.1 start the DB (placeholder), 3.2 bootstrap only when needed,
#                                  3.3 drop earlier pipelines' backup schemas (I-076), 3.4 APEX-SERT installed only
#                                  when missing or its pinned commit changed - full validation only (I-075)
#   run.sh quick               4   Quick check (deploy=patch: only code objects changed): 4.Q1 mark the record,
#                                  4.Q2 run the changed code objects alone, 4.Q3 import the app (when it changed),
#                                  4.Q4 online validation, 4.Q5 record, 4.Q6-4.Q8 the tests of what changed; the
#                                  full deploy (jobs 5-8) follows in the same run - a quick check never merges
#   run.sh fresh               5   Deploy fresh app: 5.1 remove the app and its own DB objects (I-077), 5.2 deploy this version, 5.2b load
#                                  this version's test data (db/admin/test-data.json), 5.3 online validation,
#                                  5.4 dependency check (report), 5.5 record the fresh install's structure
#   run.sh upgrade <base-ref>  6   Upgrade app: 6.1 remove (= 5.1), 6.2 build and 6.2a deploy the last release, 6.3 load the last
#                                  release's test data (from git), 6.4 snapshot to a file (I-076), 6.5 upgrade,
#                                  6.6 nothing lost + keys checked, 6.7 load this version's test data again (insert +
#                                  update: the delta), 6.8 same structure as the fresh install, 6.9 online validation,
#                                  6.10 record the version
#   No test data is kept in the database between runs: it lives in git and is loaded by each run.
# Jobs 4 (quick check), 5 (application only), 6 (deploy=upgrade), 7, 8 and 9 first check that the database still holds what
# job 3 found (version guard): a job re-run after another run changed the database stops instead of testing the wrong
# version.
#   run.sh test                7   DB tests and security: 7.2 DB tests (any FAIL or error stops the pipeline),
#                                  7.4 APEX-SERT, 7.5 DBSAT - 7.4-7.5 in the full validation only (I-075)
#   run.sh ui                  8   Browser test: 8.0 version guard, 8.1 test users, 8.2 their passwords, 8.3 every page (video, screenshots, trace), 8.3a page errors logged meanwhile;
#                                  (8.4 OWASP ZAP runs as a workflow step, full validation only)
#   run.sh finalize <dir>      9   9.1 APEXlang export of the tested application into <dir>/app,
#                                  9.3a readable YAML export (<dir>/apex-docs), 9.3b SchemaSpy (<dir>/db-docs)
# This version's application must already be built in $APP_DIR/dist/app (APP_DIR = repos/<app>, default repos/common; pipeline job 1).
# Env: SQL, WALLET, VAL_DB_SERVICE, ADMIN_PW (pipeline user password per job, 3.2, 8.1), XXCUS_PW (3.2 only), LOG_DIR,
#      BASE (pull request base commit, to see whether bootstrap.sql / the SERT pin changed), REPORT_DIR (reports and
#      recordings, uploaded by the workflow), APP_URL (ORDS base URL, lib/app-url.sh), DBSAT_ZIP_URL / DBSAT_ZIP_SHA256
#      (optional: the user's DBSAT download).
# A failing step stops the job (lib/step.sh); the error-handling job reports it on the pull request.
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../../../.." && pwd)
# the application the job deploys: APP_DIR (repos/<app>, set by the workflow from the app parameter, I-106); COMMON when unset
APP_REL=${APP_DIR:-repos/common}
# shellcheck source=SCRIPTDIR/../app.env
. "$ROOT/$APP_REL/deployment/app.env"
# the pipeline's record of what the database holds (XXCI_* tables) is one per application (I-106): COMMON keeps the
# names it has always had; another application's tables are xxci_<app>_deployed, xxci_<app>_passed ... (db/deployed.sql)
XT=xxci
[ "$APP_CODE" = COMMON ] || XT=xxci_$(printf '%s' "$APP_CODE" | tr '[:upper:]' '[:lower:]')
# shellcheck source=SCRIPTDIR/../tools.env
. "$HERE/../tools.env"
# shellcheck source=SCRIPTDIR/../lib/step.sh
. "$HERE/../lib/step.sh"
export CI_USER
REPORT_DIR=${REPORT_DIR:-$LOG_DIR/../reports}
mkdir -p "$REPORT_DIR"
TOOLS=${RUNNER_TEMP:-/tmp}/pipeline-tools
mkdir -p "$TOOLS"
THIS=$ROOT/$APP_REL
LAST=${RUNNER_TEMP:-/tmp}/common-last

S() { bash "$HERE/../lib/sql.sh" "$@"; }

# ---- the version record: what the validation database holds (db/deployed.sql, db/decide.py) -----------------------
# Small statements are generated here; every value put in them is checked first (safe): fingerprints, commit ids and
# repository paths only.
safe() { local v; for v in "$@"; do [[ $v =~ ^[A-Za-z0-9_./:-]*$ ]] || { echo "unsafe value: $v" >&2; return 1; }; done; }
ci_exec() {   # ci_exec <login> <statement line>...
  local login=$1 f rc; shift
  f=$(mktemp --suffix .sql); printf '%s\n' "$@" > "$f"; S "$login" "$f" check; rc=$?; rm -f "$f"; return "$rc"
}
read_record() {   # the record into LOG_DIR/record.txt (DEPLOYED / CODE / PASSED / FAILED lines)
  S CI "$HERE/deployed.sql" check mode=get t="$XT" app_code="$APP_CODE" > "$LOG_DIR/record.txt" || { cat "$LOG_DIR/record.txt"; return 1; }
}
decide() {   # 3.2a: reuse | app | patch | data | retest | upgrade | full (LOG_DIR/deploy, patch-files, ...)
  read_record || return 1
  # retest: only the test data (and the pipeline's own files) changed since the commit the database last passed with
  local head changed
  head=$(awk '$1 == "DEPLOYED" && $6 == "FULL" {print $7}' "$LOG_DIR/record.txt")
  DATA_ONLY=0
  if [ -n "$head" ] && [ "$head" != - ] && safe "$head"; then
    if git -C "$ROOT" cat-file -e "$head^{commit}" 2>/dev/null; then
      changed=$(git -C "$ROOT" diff --name-only "$head" HEAD 2>/dev/null) || changed=""
    else   # a shallow checkout without credentials: GitHub's compare (job 3 has GH_TOKEN, contents: read)
      changed=$(gh api "repos/${GITHUB_REPOSITORY:-}/compare/$head...$(git -C "$ROOT" rev-parse HEAD)" --paginate \
                  --jq '.files[].filename' 2>/dev/null) || changed=""
    fi
    if echo "$changed" | grep -qx "$APP_REL/db/admin/test-data.json" \
       && ! echo "$changed" | grep -vE "^($APP_REL/db/admin/test-data\.json|repos/common/deployment/.*|\.github/.*|repos/ISSUES\.md|$APP_REL/docs/.*)\$" | grep -q .; then
      DATA_ONLY=1; echo "since ${head:0:7} (the version the database passed with): only the test data and pipeline files changed"
    fi
  fi
  DATA_ONLY=$DATA_ONLY python3 "$HERE/decide.py" "$LOG_DIR/record.txt" "$THIS/db/deploy/code-manifest.txt" "$LOG_DIR"
}
key_of() { basename "$1" | sed -E 's/^[0-9]+-//'; }   # install/0050-package-spec-x.pks -> package-spec-x.pks
mark_dirty() {   # before a deploy changes the database: the record no longer claims a version it may not hold
  local what=$1 f keys=""
  case $what in
    all)  ci_exec CI "merge into ${XT}_deployed t using (select '$APP_CODE' app_code from dual) s on (t.app_code = s.app_code)" \
            " when matched then update set fingerprint = '-', db_fingerprint = '-', struct_fingerprint = '-', app_fingerprint = '-', verified = 'DIRTY'" \
            " when not matched then insert (app_code, fingerprint, verified) values ('$APP_CODE', '-', 'DIRTY');" \
            "delete from ${XT}_deployed_code;" "delete from ${XT}_passed;" "commit;"
          # COMMON's fresh install also removes what the other applications registered in COMMON (roles, entities, tools ...):
          # their records no longer describe the database, so they are marked DIRTY and the next run of each deploys it in full
          if [ "$APP_CODE" = COMMON ]; then
            ci_exec CI "begin" \
              "  for t in (select table_name from user_tables where table_name like 'XXCI\_%\_DEPLOYED' escape '\' and table_name <> 'XXCI_DEPLOYED') loop" \
              "    execute immediate 'update ' || t.table_name || ' set fingerprint = ''-'', db_fingerprint = ''-'', struct_fingerprint = ''-'', app_fingerprint = ''-'', verified = ''DIRTY''';" \
              "  end loop;" \
              "  commit;" \
              "end;" "/"
          fi ;;
    keep-fresh)   # 6.0b: the fresh install's pass (job 5) stays - a restart from job 6 may skip job 5
          ci_exec CI "update ${XT}_deployed set fingerprint = '-', db_fingerprint = '-', struct_fingerprint = '-', app_fingerprint = '-', verified = 'DIRTY' where app_code = '$APP_CODE';" \
            "delete from ${XT}_deployed_code;" "delete from ${XT}_passed where check_name <> 'fresh';" "commit;" ;;
    app)  ci_exec CI "update ${XT}_deployed set fingerprint = '-', app_fingerprint = '-' where app_code = '$APP_CODE';" \
            "delete from ${XT}_passed where check_name in ('ui', 'sert');" "commit;" ;;
    code) while read -r f; do [ -n "$f" ] || continue; safe "$f" || return 1; keys="$keys,'$(key_of "$f")'"; done < "$LOG_DIR/patch-files"
          ci_exec CI "update ${XT}_deployed set fingerprint = '-', db_fingerprint = '-' where app_code = '$APP_CODE';" \
            "update ${XT}_deployed_code set code_hash = 'APPLYING' where code_key in ('-'$keys);" \
            "delete from ${XT}_passed where check_name <> 'fresh';" "commit;" ;;
  esac
}
record_deployed() {  # 5.6 / 6.10 (FULL) and 4.Q5 (PATCH): this version passed its deploy
  local verified=$1 k h f lines=()
  safe "${FINGERPRINT:?FINGERPRINT is not set}" "${DB_FINGERPRINT:?DB_FINGERPRINT is not set}" \
       "${STRUCT_FINGERPRINT:?STRUCT_FINGERPRINT is not set}" "${APP_FINGERPRINT:?APP_FINGERPRINT is not set}" || return 1
  lines+=("merge into ${XT}_deployed t using (select '$APP_CODE' app_code from dual) s on (t.app_code = s.app_code)"
          " when matched then update set fingerprint = '$FINGERPRINT', db_fingerprint = '$DB_FINGERPRINT', struct_fingerprint = '$STRUCT_FINGERPRINT',"
          "   app_fingerprint = '$APP_FINGERPRINT', verified = '$verified', deployed_on = systimestamp"
          " when not matched then insert (app_code, fingerprint, db_fingerprint, struct_fingerprint, app_fingerprint, verified)"
          "   values ('$APP_CODE', '$FINGERPRINT', '$DB_FINGERPRINT', '$STRUCT_FINGERPRINT', '$APP_FINGERPRINT', '$verified');"
          "delete from ${XT}_deployed_code;")
  while read -r k h f; do
    [ -n "$k" ] || continue; safe "$k" "$h" || return 1
    lines+=("insert into ${XT}_deployed_code (code_key, code_hash) values ('$k', '$h');")
  done < "$THIS/db/deploy/code-manifest.txt"
  lines+=("commit;" "prompt DEPLOYED $FINGERPRINT $verified")
  ci_exec CI "${lines[@]}"
}
record_tests() {   # 7.2a: the head commit tested and the test files that failed (run again next time)
  # 4.Q8 (only=failed): the failed files only - the quick check runs a subset, so it never counts as this commit tested
  local f lines=()
  safe "${HEAD_SHA:-}" || return 1
  [ "${1:-}" = failed ] || lines+=("update ${XT}_deployed set tested_head = '${HEAD_SHA:--}' where app_code = '$APP_CODE';")
  lines+=("delete from ${XT}_failed_tests;")
  while read -r f; do
    [ -n "$f" ] || continue; safe "$f" || return 1
    lines+=("insert into ${XT}_failed_tests (test_file) values ('$f');")
  done < <(cat "$LOG_DIR/failed-tests" 2>/dev/null)
  lines+=("commit;")
  ci_exec CI "${lines[@]}"
  echo "recorded: ${1:+the failed files only (not as tested), }head ${HEAD_SHA:--}, $(grep -c . "$LOG_DIR/failed-tests" 2>/dev/null || echo 0) failed test file(s)"
}
passed_key() {   # what a passed check is valid for: ui -> version + the pages tested; sert / dbsat -> version
  case $1 in
    ui) echo "$FINGERPRINT:$(printf '%s' "${PAGES:-ALL}" | sha256sum | cut -c1-8)" ;;
    *)  echo "$FINGERPRINT" ;;
  esac
}
passed_before() {   # passed_before <check> <login>: the check passed for this version on an earlier run (reuse only)
  local check=$1 login=$2 owner="" k
  [ "${DEPLOY:-full}" = reuse ] && [ -n "${FINGERPRINT:-}" ] || return 1
  [ "$login" = ADMIN ] && owner="$CI_USER."
  k=$(passed_key "$check"); safe "$k" || return 1
  ci_exec "$login" "set heading off feedback off pagesize 0" \
    "select 'PASSED-BEFORE' from ${owner}${XT}_passed where check_name = '$check' and fingerprint = '$k';" 2>/dev/null \
    | grep -q '^PASSED-BEFORE'
}
record_passed() {   # record_passed <check> <login>
  local check=$1 login=$2 owner="" k
  [ "$login" = ADMIN ] && owner="$CI_USER."
  k=$(passed_key "$check"); safe "$k" || return 1
  ci_exec "$login" "merge into ${owner}${XT}_passed t using (select '$check' check_name from dual) s on (t.check_name = s.check_name)" \
    " when matched then update set fingerprint = '$k', passed_on = systimestamp" \
    " when not matched then insert (check_name, fingerprint) values ('$check', '$k');" "commit;"
}

# ---- 3 DB setup ------------------------------------------------------------------------------------------------------
start_db() {   # 3.1 placeholder: the OCI start call comes with job 2 (OCI setup); the validation ADB must be up
  echo "3.1 placeholder - the validation database is expected to be running"
}
bootstrap() {  # 3.2 only when the environment is missing or bootstrap.sql changed in this pull request
  local out reason=""
  if [ -n "${BASE:-}" ] && ! git -C "$ROOT" diff --quiet "$BASE" HEAD -- repos/common/deployment/db/bootstrap.sql; then
    reason="bootstrap.sql changed in this pull request"
  elif ! out=$(S CI "$HERE/needs-bootstrap.sql" check app_schema="$APP_SCHEMA" workspace="$WORKSPACE"); then
    reason="the pipeline user cannot sign in or check the environment"
  elif echo "$out" | grep -q '^BOOTSTRAP NEEDED'; then
    reason=$(echo "$out" | grep '^BOOTSTRAP NEEDED' | tr '\n' ' ')
  fi
  if [ -z "$reason" ]; then
    echo "environment complete - bootstrap not needed"
    return 0
  fi
  echo "bootstrap: $reason"
  S ADMIN "$HERE/bootstrap.sql" check ci_user="$CI_USER" ci_pw="$CI_PW" xxcus_pw="${XXCUS_PW:?XXCUS_PW is not set}"
}
low_service() { echo "$VAL_DB_SERVICE" | sed -E 's/_(high|medium|tp|tpurgent)$/_low/'; }
sert_install() {   # 3.4 APEX-SERT: only when it is not installed (no SERT_CORE.EVAL_PKG) or its pin changed in this PR
  local f n dir=$TOOLS/apex-sert rc
  f=$(mktemp --suffix .sql)
  echo "select 'SERT_EVAL ' || count(*) from dba_objects where owner = 'SERT_CORE' and object_name = 'EVAL_PKG' and object_type = 'PACKAGE BODY' and status = 'VALID';" > "$f"
  n=$(S ADMIN "$f" check | grep -o 'SERT_EVAL [0-9]*' | cut -d' ' -f2); rm -f "$f"
  if [ "${n:-0}" -gt 0 ] && { [ -z "${BASE:-}" ] || git -C "$ROOT" diff --quiet "$BASE" HEAD -- repos/common/deployment/tools.env; }; then
    echo "APEX-SERT is installed - nothing to do"; sert_valid; return
  fi
  rm -rf "$dir"; git init -q "$dir" && git -C "$dir" fetch -q --depth 1 "$SERT_REPO" "$SERT_COMMIT" &&
    git -C "$dir" checkout -q FETCH_HEAD || return 1
  # SERT installs only as its installer schema ACDC (Liquibase precondition "RunningAs ACDC"), created by its own
  # script as ADMIN; ACDC gets a random password for this install and is locked again afterwards (SERT install guide)
  ACDC_PW="Ac$(openssl rand -hex 10)Z9"; echo "::add-mask::$ACDC_PW"; export ACDC_PW
  f=$(mktemp --suffix .sql)
  # the script's own password argument is a throw-away value; the real one is set next (never written to a file)
  printf '@%s/product/sert/pre-install/acdc/create_acdc_schema.sql ACDC "Tmp%sZ9" DATA\n' "$dir" "$(openssl rand -hex 10)" > "$f"
  S ADMIN "$f" check; rc=$?; rm -f "$f"; [ "$rc" -eq 0 ] || return 1
  S ADMIN "$HERE/ci-password.sql" check ci_user=ACDC ci_pw="$ACDC_PW" || return 1
  # Liquibase on the LOW service (the HIGH service runs in parallel: ORA-12838 - SERT install guide)
  # its Liquibase changesets create some objects before the ones they use (SCHEDULE_JOB_NT before SCHEDULE_JOB_OT,
  # EXCEPTIONS_API): "compilation errors" here are expected - sert_valid recompiles and decides
  (cd "$dir" && VAL_DB_SERVICE=$(low_service) S ACDC install.sql check); rc=$?
  f=$(mktemp --suffix .sql); echo "alter user acdc account lock;" > "$f"; S ADMIN "$f" check; rm -f "$f"
  [ "$rc" -eq 0 ] || echo "install.sql reported errors - recompiling SERT_CORE to see whether any remain"
  sert_valid
}
sert_valid() {   # 3.4: SERT_CORE recompiled; passes only when EVAL_PKG is valid and no SERT_CORE object is invalid
  local f out n
  f=$(mktemp --suffix .sql)
  cat > "$f" <<'SQL'
exec dbms_utility.compile_schema(schema => 'SERT_CORE', compile_all => false)
select 'SERT_INVALID ' || object_type || ' ' || object_name from dba_objects where owner = 'SERT_CORE' and status <> 'VALID' order by 1;
select 'SERT_EVAL ' || count(*) from dba_objects where owner = 'SERT_CORE' and object_name = 'EVAL_PKG' and object_type = 'PACKAGE BODY' and status = 'VALID';
SQL
  out=$(S ADMIN "$f" check) || { rm -f "$f"; printf '%s\n' "$out"; echo "::error::recompiling SERT_CORE failed"; return 1; }
  rm -f "$f"
  n=$(printf '%s\n' "$out" | grep -o 'SERT_EVAL [0-9]*' | cut -d' ' -f2)
  if printf '%s\n' "$out" | grep -q '^SERT_INVALID '; then
    echo "::error::APEX-SERT objects still invalid after recompiling:"; printf '%s\n' "$out" | grep '^SERT_INVALID '; return 1
  fi
  [ "${n:-0}" -gt 0 ] || { echo "::error::APEX-SERT is not installed (SERT_CORE.EVAL_PKG missing or invalid)"; return 1; }
  echo "APEX-SERT installed and valid"
}
drop_old_backups() {   # 3.3: the backup schemas of earlier pipelines are dropped once - the upgrade test no longer
  # copies data into a schema (I-076); the test data lives in git. Only names ending in _BKP (backup-schema.sql refuses others)
  S CI "$HERE/backup-schema.sql" check bkp_schema=XXFUSION_BASE_BKP ci_user="$CI_USER" drop_only=Y &&
  S CI "$HERE/backup-schema.sql" check bkp_schema=XXFUSION_BKP ci_user="$CI_USER" drop_only=Y
}

# ---- shared by 5 and 6 -----------------------------------------------------------------------------------------------
snapshot() {   # 6.4 (before) / 6.6 (after): the application's tables, their row counts and rows by key - into a file
  local out=$1 dirs=("${@:2}") d name items=() sql=$LOG_DIR/snapshot.sql
  for d in "${dirs[@]}"; do python3 "$HERE/app_objects.py" "$d/db/deploy"; done | awk '$1 == "TABLE" {print $2}' | sort -u > "$LOG_DIR/app-tables.txt"
  while read -r name; do
    [[ $name =~ ^[A-Z][A-Z0-9_\$#]*$ ]] || { echo "bad table name: $name"; return 1; }
    items+=("    $([ ${#items[@]} -gt 0 ] && echo ,)'$name'")
  done < "$LOG_DIR/app-tables.txt"
  [ ${#items[@]} -gt 0 ] || { echo "no application tables listed"; return 1; }
  { echo "set define off verify off feedback off serveroutput on size unlimited linesize 32767 trimspool on"
    echo "declare"
    echo "  type t_list is table of varchar2(128);"
    echo "  l_list t_list := t_list("; printf '%s\n' "${items[@]}"; echo "  );"
    cat "$HERE/snapshot.sql"; } > "$sql"
  S "$APP_SCHEMA" "$sql" check | grep -E $'^(T|R)\t' > "$out"
  [ "${PIPESTATUS[0]}" -eq 0 ] || { echo "the snapshot could not be read"; return 1; }
  echo "snapshot: $(grep -c $'^T\t' "$out") table(s), $(grep -c $'^R\t' "$out") keyed row(s)"
}
snapshot_before() {   # 6.4: the snapshot before the upgrade, kept in the database too - a run that resumes after the
  # upgrade (deploy=upgraded, 6.0a) compares with it in 6.6 (I-076: no backup schema; I-078)
  snapshot "$LOG_DIR/snapshot-before.txt" "$LAST/$APP_REL" "$THIS" || return 1
  LINES=("set define off")
  lines_sql "${XT}_upgrade_snapshot" "$LOG_DIR/snapshot-before.txt"
  LINES+=("commit;")
  run_lines
}
snapshot_restore() {   # 6.6 in a resumed run: the snapshot before the upgrade, from the database (6.4 of the earlier run)
  local out
  [ -s "$LOG_DIR/snapshot-before.txt" ] && return 0
  out=$(ci_exec CI "set heading off feedback off pagesize 0 linesize 4000 trimspool on" \
    "select 'SNAP ' || line from ${XT}_upgrade_snapshot order by line_no;") || { echo "$out"; return 1; }
  echo "$out" | sed -n 's/^SNAP //p' | sed 's/[[:space:]]*$//' > "$LOG_DIR/snapshot-before.txt"
  [ -s "$LOG_DIR/snapshot-before.txt" ] || { echo "FAIL no snapshot before the upgrade is kept (6.4) - the upgrade test runs in full next time"; return 1; }
  echo "the snapshot before the upgrade read from the database (6.4 of the earlier run)"
}
remove_app() { # 5.1 / 6.1: the APEX application and the application's own database objects (never the schema)
  S CI "$HERE/remove-app.sql" check app_id="$APP_ID" && remove_objects
}
record_objects() {   # before a deploy (5.2 / 6.2a / 6.5): the objects its scripts create, so a later remove finds them
  local dir=$1 kind name lines=()
  while read -r kind name; do
    [[ $kind =~ ^[A-Z_]+$ && $name =~ ^[A-Z][A-Z0-9_\$#]*$ ]] || { echo "bad object line: $kind $name"; return 1; }
    lines+=("merge into ${XT}_app_objects t using (select '$kind' obj_type, '$name' obj_name from dual) s"
            " on (t.obj_type = s.obj_type and t.obj_name = s.obj_name) when not matched then insert (obj_type, obj_name) values (s.obj_type, s.obj_name);")
  done < <(python3 "$HERE/app_objects.py" "$dir/db/deploy")
  [ ${#lines[@]} -gt 0 ] || { echo "no objects found in $dir/db/deploy"; return 1; }
  ci_exec CI "${lines[@]}" "commit;" > /dev/null
}
remove_objects() {   # 5.1 / 6.1 (part 2), as the application schema: this version's objects and every one recorded
  # for an earlier deploy (I-077: a schema can hold more than one application - other objects are left as they are)
  local f out kind name items=()
  f=$LOG_DIR/app-objects.txt
  python3 "$HERE/app_objects.py" "$THIS/db/deploy" > "$f" || return 1
  out=$(ci_exec CI "set heading off feedback off pagesize 0 linesize 400" \
    "select 'APPOBJ ' || obj_type || ' ' || obj_name from ${XT}_app_objects;") || { echo "$out"; return 1; }
  echo "$out" | sed -n 's/^APPOBJ //p' | awk 'NF == 2 {print $1, $2}' >> "$f"
  sort -u -o "$f" "$f"
  while read -r kind name; do
    [[ $kind =~ ^[A-Z_]+$ && $name =~ ^[A-Z][A-Z0-9_\$#]*$ ]] || { echo "bad object line: $kind $name"; return 1; }
    items+=("    $([ ${#items[@]} -gt 0 ] && echo ,)'$kind $name'")
  done < "$f"
  [ ${#items[@]} -gt 0 ] || { echo "no application objects listed"; return 1; }
  echo "removing the application's objects only: $(wc -l < "$f") listed (other objects of $APP_SCHEMA are kept)"
  local sql=$LOG_DIR/remove-objects.sql
  { echo "set define off verify off feedback off serveroutput on"
    echo "declare"
    echo "  type t_list is table of varchar2(200);"
    echo "  l_list t_list := t_list("; printf '%s\n' "${items[@]}"; echo "  );"
    cat "$HERE/remove-objects.sql"; } > "$sql"
  S "$APP_SCHEMA" "$sql" check || return 1
  ci_exec CI "delete from ${XT}_app_objects;" "commit;" > /dev/null   # gone now: the next deploy records its own
}
test_user_names() {  # every test user: db/admin/test-users.sql and the users the tests make
  cat "$THIS/db/admin/test-users.sql" "$THIS"/tests/*.sql "$THIS"/tests/setup/*.sql "$THIS"/features/*/tests/*.sql 2>/dev/null \
    | grep -oE "(usr|create_local_user)\('[A-Z][A-Z0-9_]*'" | sed -E "s/.*\('//; s/'//" | sort -u | tr '\n' ' '
}
remove_test_accounts() {  # 5.1 (full fresh install): the test users' APEX accounts, which outlive the cleared schema
  local users
  users=$(test_user_names)
  echo "test users: $users"
  S ADMIN "$HERE/remove-test-accounts.sql" check workspace="$WORKSPACE" users="$users"
}
remove_apex_app() {  # 5.1 (application only): the APEX application; the schema, its objects and data stay
  S CI "$HERE/remove-app.sql" check app_id="$APP_ID"
}
deploy() {     # 5.2 / 6.2a / 6.5: deploy <project dir> install|upgrade|app - DB scripts (not for app), then APEXlang validate + import
  local dir=$1 mode=$2 f out rc
  if [ "$mode" != app ]; then
    record_objects "$dir" || return 1   # first: a deploy that stops half way is still removed in full next time
    S "$APP_SCHEMA" "$dir/db/deploy/$mode/run-all.sql" check || return 1
  fi
  f=$(mktemp --suffix .sql)
  # validate and import in the same SQLcl session (APEXlang runtime gate)
  printf 'apex validate -input %s\napex import -input %s\n' "$dir/dist/app" "$dir/dist/app" > "$f"
  out=$(S "$APP_SCHEMA" "$f"); rc=$?; rm -f "$f"; echo "$out"
  [ "$rc" -eq 0 ] && echo "$out" | grep -q "Validation successful" && echo "$out" | grep -q "Import successful" || return 1
  # the pipeline runs the database scripts before the import (App Builder runs them after it): script 21b found no
  # application to read the APEX ID from on a fresh install - set it now, as 21b does (the deploy before a test job
  # that follows a fresh install alone left COMMON without its APEX ID: "Application not found", I-097 run 109)
  ci_exec "$APP_SCHEMA" "begin" "    xxfnd_util_pkg.set_install_mode(true);" \
    "    for a in (select application_code from xxfnd_applications) loop xxfnd_application_pkg.set_apex_id(a.application_code); end loop;" \
    "    xxfnd_util_pkg.set_install_mode(false);" "    commit;" \
    "exception when others then xxfnd_util_pkg.set_install_mode(false); raise;" "end;" "/"
}
validate_online() {  # 5.3 / 6.9
  local pages
  pages=$(find "$THIS/dist/app/pages" -name '*.apx' | wc -l)
  S "$APP_SCHEMA" "$HERE/validate-online.sql" check app_id="$APP_ID" expected_pages="$pages"
}

dependency_check() {  # 5.4 the deployed schema's dependencies vs the generated map (report, never fails the run)
  S "$APP_SCHEMA" "$HERE/dependencies.sql" check out="$REPORT_DIR/dependencies-live.csv" &&
  python3 "$HERE/compare_dependencies.py" "$THIS/db/deploy/dependencies.json" "$REPORT_DIR/dependencies-live.csv" \
    "$REPORT_DIR/dependency-check.md"
}

# ---- 3 --------------------------------------------------------------------------------------------------------------
prerequisites() {   # 3.5 (I-106): what the application stands on - REQUIRES in its app.env (KYC: COMMON)
  local req=${REQUIRES:-} r lower f rc req_id req_schema
  if [ -z "$req" ]; then echo "info: $APP_CODE has no prerequisites (REQUIRES is empty in its app.env)"; return 0; fi
  for r in $req; do
    lower=$(printf '%s' "$r" | tr '[:upper:]' '[:lower:]')
    [ -f "$ROOT/repos/$lower/deployment/app.env" ] || { echo "FAIL prerequisite $r: repos/$lower/deployment/app.env not found"; return 1; }
    # the required application's id and schema, read in a subshell so they do not replace this application's
    # shellcheck disable=SC1090   # the required application's settings file
    read -r req_id req_schema < <( . "$ROOT/repos/$lower/deployment/app.env"; echo "$APP_ID $APP_SCHEMA" )
    safe "$req_id" "$req_schema" "$APP_CODE" "$r" || return 1
    f=$(mktemp --suffix .sql)
    cat > "$f" <<SQL
declare
    l_n pls_integer;
begin
    select count(*) into l_n from apex_applications where application_id = $req_id;
    if l_n = 0 then
        raise_application_error(-20001, 'FAIL prerequisite: $r (application $req_id) is not installed - deploy $r first');
    end if;
    -- $APP_CODE must be registered in $r: its tables and packages need the grants on the $r objects
    if $req_schema.xxfnd_onboard_pkg.is_onboarded('$APP_CODE') <> 'Y' then
        $req_schema.xxfnd_onboard_pkg.onboard_self(p_schema => user, p_application_code => '$APP_CODE');
        commit;
        dbms_output.put_line('registered $APP_CODE in $r (XXFND_ONBOARD_PKG.ONBOARD_SELF)');
    end if;
    dbms_output.put_line('prerequisite ok: $r (application $req_id) is installed and $APP_CODE is registered in it');
end;
/
SQL
    S "$APP_SCHEMA" "$f" check; rc=$?; rm -f "$f"
    [ "$rc" -eq 0 ] || return "$rc"
  done
}

# ---- 5 only ----------------------------------------------------------------------------------------------------------
build_last() {  # the last release = the pull request's base commit, built the same way
  rm -rf "$LAST"; git -C "$ROOT" worktree prune
  git -C "$ROOT" worktree add -q "$LAST" "$1" && bash "$LAST/repos/common/build.sh" > /dev/null \
    && { [ "$APP_REL" = repos/common ] || bash "$LAST/$APP_REL/build.sh" > /dev/null; }
}
load_data() {   # 5.2b / 6.7 (this version, strict), 6.3 (the last release's own file, strict): insert + update
  local dir=$1 mode=$2 f rc
  # I-106 (app parameter): an application without a test data file has nothing to load
  [ -f "$dir/db/admin/test-data.json" ] || { echo "info: $dir has no db/admin/test-data.json - no test data to load"; return 0; }
  # I-076: test data only in the dev database (the pipeline's validation DB) - never in test or a later environment
  [ "${DB_TARGET:-}" = dev ] || { echo "FAIL test data loads only into the dev database (DB_TARGET=dev), not '${DB_TARGET:-unset}'"; return 1; }
  f=$(mktemp --suffix .sql)
  python3 "$HERE/load_data.py" "$dir/db/admin/test-data.json" "$mode" "$f" || { rm -f "$f"; return 1; }
  S "$APP_SCHEMA" "$f" check; rc=$?; rm -f "$f"; return "$rc"
}
load_last_data() {   # 6.3: the last release's test data, from git (the release installed in 6.2a)
  if [ -f "$LAST/$APP_REL/db/admin/test-data.json" ]; then
    load_data "$LAST/$APP_REL" strict
  else   # the first upgrade after the data file came: this version's file on the old structure
    echo "info: the last release has no test data file yet - this version's file is loaded on the old structure (tables and columns the old release does not have are left out, INFO lines)"
    load_data "$THIS" tolerant
  fi
}
schema_summary() {   # the structure lines (schema-summary.sql) into <file>
  S "$APP_SCHEMA" "$HERE/schema-summary.sql" check | sed -n 's/^SCHEMA //p' | sed 's/[[:space:]]*$//' > "$1"
  [ -s "$1" ] || { echo "no structure read from $APP_SCHEMA"; return 1; }
}
record_install() {   # 5.2a: the install of this version (no data yet) - a data-only fix reloads the data on it (deploy=data)
  safe "${INSTALL_FINGERPRINT:?INSTALL_FINGERPRINT is not set}" || return 1
  ci_exec CI "merge into ${XT}_passed t using (select 'install' check_name from dual) s on (t.check_name = s.check_name)" \
    " when matched then update set fingerprint = '$INSTALL_FINGERPRINT', passed_on = systimestamp" \
    " when not matched then insert (check_name, fingerprint) values ('install', '$INSTALL_FINGERPRINT');" "commit;" > /dev/null || return 1
  echo "install recorded for $INSTALL_FINGERPRINT (test data not loaded yet)"
}
forget_install() {   # 5.2c: the test data is in - the install record no longer allows a data-only reload; instead
  # 'loaded' records this version installed with its data, so a later failure in job 5 resumes at 5.3 (deploy=loaded)
  # or at the step that failed (I-078: the steps kept by an earlier deploy no longer count)
  safe "${FINGERPRINT:?FINGERPRINT is not set}" || return 1
  ci_exec CI "delete from ${XT}_passed where check_name = 'install' or check_name like 'step:5.%';" \
    "merge into ${XT}_passed t using (select 'loaded' check_name from dual) s on (t.check_name = s.check_name)" \
    " when matched then update set fingerprint = '$FINGERPRINT', passed_on = systimestamp" \
    " when not matched then insert (check_name, fingerprint) values ('loaded', '$FINGERPRINT');" "commit;" > /dev/null
}
record_upgraded() {   # 6.5a: 6.1-6.5 passed for this version - a later failure in job 6 resumes at 6.6 or the failed step
  record_passed upgraded CI &&
  ci_exec CI "delete from ${XT}_passed where check_name like 'step:6.%';" "commit;" > /dev/null
}
# ---- resume at the failed step (I-078) -------------------------------------------------------------------------------
# The steps after a job's checkpoint (5.2c loaded, 6.5a upgraded) are resumable: when the job then fails, the ones that
# passed are kept as "step:<name>" for this version, and the next run (deploy=loaded / upgraded, a pipeline-only fix)
# starts at the first one not kept - RESUME_AT from db/decide.py. The database state they left is still there (the
# loaded / upgraded guard checks it holds this version).
resume_skip() {   # resume_skip <name>: true when step <name> comes before RESUME_AT in the same job
  [ -n "${RESUME_AT:-}" ] && [ "${1%%.*}" = "${RESUME_AT%%.*}" ] && [ "$1" != "$RESUME_AT" ] || return 1
  [ "$(printf '%s\n' "$1" "$RESUME_AT" | sort -V | head -1)" = "$1" ]
}
rstep() {   # rstep <name> <command...>: a resumable step
  if resume_skip "$1"; then
    step "$1" echo "info: passed for this version on an earlier run - the job resumes at $RESUME_AT (I-078)"
  else
    step "$@"
  fi
  echo "$1" >> "$LOG_DIR/resume-passed"
}
keep_resume_steps() {   # EXIT trap of jobs 5 and 6: a failed job keeps its passed resumable steps for the next run
  local rc=$? name lines=()
  if [ "$rc" -ne 0 ] && [ -s "$LOG_DIR/resume-passed" ] && safe "${FINGERPRINT:-}"; then
    while read -r name; do
      [[ $name =~ ^[56]\.[0-9]+[a-z]?-[a-z-]+$ ]] || continue
      lines+=("merge into ${XT}_passed t using (select 'step:$name' check_name from dual) s on (t.check_name = s.check_name)"
              " when matched then update set fingerprint = '$FINGERPRINT', passed_on = systimestamp"
              " when not matched then insert (check_name, fingerprint) values ('step:$name', '$FINGERPRINT');")
    done < "$LOG_DIR/resume-passed"
    if [ ${#lines[@]} -gt 0 ] && ci_exec CI "${lines[@]}" "commit;" > /dev/null; then
      echo "kept for the next run (resume at the failed step): $(tr '\n' ' ' < "$LOG_DIR/resume-passed")"
    fi
  fi
  exit "$rc"
}
upgraded_guard() {   # 6.0a (deploy=upgraded): the database still holds this version upgraded from the last release
  local out
  safe "${FINGERPRINT:?FINGERPRINT is not set}" || return 1
  out=$(ci_exec CI "set heading off feedback off pagesize 0" \
    "select 'UPGRADED-OF ' || fingerprint from ${XT}_passed where check_name = 'upgraded';") || { echo "$out"; return 1; }
  [ "$(echo "$out" | sed -n 's/^UPGRADED-OF *//p' | awk 'NR == 1 {print $1}')" = "$FINGERPRINT" ] \
    || { echo "$out" | grep -v '^ *$' | head -5; echo "FAIL the database no longer holds this version upgraded ($FINGERPRINT) - start the run again (job 3 decides)"; return 1; }
  echo "the database holds this version upgraded from the last release ($FINGERPRINT) - job 6 resumes at 6.6"
}
loaded_guard() {   # 5.0a (deploy=loaded): the database still holds this version installed with its test data
  local out
  safe "${FINGERPRINT:?FINGERPRINT is not set}" || return 1
  out=$(ci_exec CI "set heading off feedback off pagesize 0" \
    "select 'LOADED-OF ' || fingerprint from ${XT}_passed where check_name = 'loaded';") || { echo "$out"; return 1; }
  [ "$(echo "$out" | sed -n 's/^LOADED-OF *//p' | awk 'NR == 1 {print $1}')" = "$FINGERPRINT" ] \
    || { echo "$out" | grep -v '^ *$' | head -5; echo "FAIL the database no longer holds this version with its test data ($FINGERPRINT) - start the run again (job 3 decides a full deploy)"; return 1; }
  echo "the database holds this version with its test data ($FINGERPRINT) - job 5 resumes at 5.3"
}
install_guard() {   # 5.0a (deploy=data): the database still holds the install job 3 found
  local out
  safe "${INSTALL_FINGERPRINT:?INSTALL_FINGERPRINT is not set}" || return 1
  out=$(ci_exec CI "set heading off feedback off pagesize 0" \
    "select 'INSTALL-OF ' || fingerprint from ${XT}_passed where check_name = 'install';") || { echo "$out"; return 1; }
  # SQLcl pads a line with blanks: the value is read as a word (like guard), not as the whole line
  [ "$(echo "$out" | sed -n 's/^INSTALL-OF *//p' | awk 'NR == 1 {print $1}')" = "$INSTALL_FINGERPRINT" ] \
    || { echo "$out" | grep -v '^ *$' | head -5; echo "FAIL the database no longer holds the install of this version ($INSTALL_FINGERPRINT) - start the run again (job 3 decides a full deploy)"; return 1; }
  echo "the database holds the install of this version ($INSTALL_FINGERPRINT) - test data only"
}
lines_sql() {   # lines_sql <table> <file>: statements (into the array LINES) that replace <table>'s lines with <file>
  # PL/SQL blocks of 200 lines, not one INSERT statement per line: 854s -> seconds (run 40); a loop, not FORALL
  # (the line number is computed from the index: PLS-00430 in FORALL, run 7)
  local table=$1 file=$2 n=0 line q="'" block=() start=1
  LINES+=("delete from $table;")
  flush() {
    [ ${#block[@]} -gt 0 ] || return 0
    LINES+=("declare" "  type t_lines is table of varchar2(4000);" "  l t_lines := t_lines(" "${block[@]}"
            "  );" "begin" "  for i in 1 .. l.count loop insert into $table (line_no, line) values ($start - 1 + i, l(i)); end loop;"
            "end;" "/")
    start=$((n + 1)); block=()
  }
  while IFS= read -r line; do
    n=$((n + 1))
    block+=("    $([ ${#block[@]} -gt 0 ] && echo ,)'${line//$q/$q$q}'")
    [ ${#block[@]} -lt 200 ] || flush
  done < "$file"
  flush
}
run_lines() {   # runs LINES as the pipeline user; on a failure the SQLcl answer is shown (run 6 failed with no message)
  local out
  if ! out=$(ci_exec CI "${LINES[@]}"); then
    printf '%s\n' "$out" | grep -E 'ORA-|PLS-|SP2-|ERROR|Error' | head -20 | grep . || printf '%s\n' "$out" | tail -20
    return 1
  fi
}
record_fresh() {   # 5.5: the fresh install's structure (compared with the upgraded database in 6.8) and its pass
  local f
  safe "${FINGERPRINT:?FINGERPRINT is not set}" || return 1
  f=$LOG_DIR/fresh-schema.txt
  schema_summary "$f" || return 1
  LINES=("set define off")
  lines_sql "${XT}_fresh_schema" "$f"
  LINES+=("merge into ${XT}_passed t using (select 'fresh' check_name from dual) s on (t.check_name = s.check_name)"
          " when matched then update set fingerprint = '$FINGERPRINT', passed_on = systimestamp"
          " when not matched then insert (check_name, fingerprint) values ('fresh', '$FINGERPRINT');" "commit;")
  run_lines || return 1
  echo "fresh install recorded for $FINGERPRINT: $(grep -vc '^R ' "$f") structure line(s), $(grep -c '^R ' "$f") table row count(s)"
}
same_as_fresh() {   # 6.8: the upgraded database has the structure of the fresh install of this version
  local up=$LOG_DIR/upgraded-schema.txt fresh=$LOG_DIR/fresh-schema.txt out only_up only_fresh
  safe "${FINGERPRINT:?FINGERPRINT is not set}" || return 1
  out=$(ci_exec CI "set heading off feedback off pagesize 0 linesize 4000 trimspool on" \
    "select 'FRESH-OF ' || fingerprint from ${XT}_passed where check_name = 'fresh';" \
    "select 'FRESH ' || line from ${XT}_fresh_schema order by line_no;") || { echo "$out"; return 1; }
  if [ "$(echo "$out" | sed -n 's/^FRESH-OF *//p' | awk 'NR == 1 {print $1}')" != "$FINGERPRINT" ]; then
    echo "FAIL no fresh install of this version ($FINGERPRINT) is recorded - job 5 must pass first"; return 1
  fi
  echo "$out" | sed -n 's/^FRESH //p' | sed 's/[[:space:]]*$//' > "$fresh"
  schema_summary "$up" || return 1
  only_up=$(grep -v '^R ' "$up" | sort | comm -23 - <(grep -v '^R ' "$fresh" | sort))
  only_fresh=$(grep -v '^R ' "$fresh" | sort | comm -23 - <(grep -v '^R ' "$up" | sort))
  # row counts: for information (the upgraded database holds the last release's data and this version's)
  join <(grep '^R ' "$fresh" | cut -c3- | sort) <(grep '^R ' "$up" | cut -c3- | sort) \
    | awk '$2 != $3 {print "info: rows in " $1 ": fresh install " $2 ", upgraded " $3}' | head -50
  if [ -n "$only_up$only_fresh" ]; then
    [ -z "$only_up" ] || echo "$only_up" | head -100 | sed 's/^/FAIL only after the upgrade: /'
    [ -z "$only_fresh" ] || echo "$only_fresh" | head -100 | sed 's/^/FAIL only in the fresh install: /'
    echo "the upgraded database differs from the fresh install of this version: $(echo "$only_up" | grep -c .) line(s) only after the upgrade, $(echo "$only_fresh" | grep -c .) only in the fresh install"
    return 1
  fi
  echo "the upgraded database has the fresh install's structure: $(grep -vc '^R ' "$up") line(s) compared"
}
guard() {   # guard version|app|patch|upgrade <login>: the database still holds what job 3 found
  local what=$1 login=$2 owner="" out dep fp db struct verified fresh ok=1
  [ "$login" = ADMIN ] && owner="$CI_USER."
  out=$(ci_exec "$login" "set heading off feedback off pagesize 0" \
    "select 'GUARD ' || fingerprint || ' ' || nvl(db_fingerprint, '-') || ' ' || nvl(struct_fingerprint, '-') || ' ' || nvl(verified, 'FULL') from ${owner}${XT}_deployed where app_code = '$APP_CODE';" \
    "select 'GUARD-FRESH ' || fingerprint from ${owner}${XT}_passed where check_name = 'fresh';") || { echo "$out"; return 1; }
  dep=$(echo "$out" | grep -m1 '^GUARD ' || true)
  read -r _ fp db struct verified <<< "${dep:-GUARD - - - DIRTY}"
  fresh=$(echo "$out" | sed -n 's/^GUARD-FRESH *//p' | awk 'NR == 1 {print $1}')   # SQLcl pads lines: read a word
  case $what in
    version) [ "$fp" = "${FINGERPRINT:-}" ] && [ "$verified" = FULL ] || ok=0 ;;
    app)     [ "$db" = "${DB_FINGERPRINT:-}" ] && [ "$verified" = FULL ] || ok=0 ;;
    patch)   [ "$struct" = "${STRUCT_FINGERPRINT:-}" ] && [ "$verified" != DIRTY ] || ok=0 ;;
    upgrade) [ "$fresh" = "${FINGERPRINT:-}" ] || ok=0 ;;
    retest)  [ "$verified" = FULL ] || ok=0 ;;
  esac
  if [ "$ok" = 1 ]; then echo "the database holds what job 3 found ($what: ${fp:0:16} $verified)"; return 0; fi
  echo "FAIL the database no longer holds what job 3 found for this run ($what check: version ${fp:0:16}, $verified, fresh install of ${fresh:--}) - another run changed it in between: re-run all jobs (from job 1)"
  return 1
}
test_prerequisites() {   # 7.0c (retest): what the tests rely on, for the step log - information only
  ci_exec "$APP_SCHEMA" "set heading off feedback off pagesize 0 linesize 400" \
    "select 'INFO workspace administrator: ' || user_name from apex_workspace_apex_users where workspace_name = '$WORKSPACE' and is_admin = 'Yes';" \
    "select 'INFO ' || role_code || ' holder: ' || user_name || ' (' || active_flag || ')' from xxfnd_user_roles_v where role_code in ('COMMON_ADMIN', 'SUPER_ADMIN');" \
    "select 'INFO roles: ' || count(*) || ', users: ' || (select count(*) from xxfnd_users) || ', applications: ' || (select listagg(application_code, ',') within group (order by application_code) from xxfnd_applications) from xxfnd_roles;" \
    || true
}
compare() {     # 6.6: nothing lost (the snapshots before and after the upgrade - no backup schema, I-076), keys checked
  # keys the fresh install of this version also leaves ENABLED NOT VALIDATED (5.5) are that way by design (the install
  # script says "enable novalidate"): INFO, not FAIL - 6.8 still checks the upgrade leaves them in the same state
  local out ok
  out=$(ci_exec CI "set heading off feedback off pagesize 0 linesize 4000 trimspool on" \
    "select 'NV ' || line from ${XT}_fresh_schema where line like 'K % ENABLED NOT VALIDATED';") || { echo "$out"; return 1; }
  ok=$(echo "$out" | awk '$1 == "NV" && $2 == "K" {printf "%s%s.%s", (n++ ? "," : ""), $3, $4}')
  safe "${ok//,/}" || return 1
  snapshot_restore || return 1
  snapshot "$LOG_DIR/snapshot-after.txt" "$THIS" || return 1
  python3 "$HERE/snapshot_compare.py" "$LOG_DIR/snapshot-before.txt" "$LOG_DIR/snapshot-after.txt" || return 1
  S "$APP_SCHEMA" "$HERE/keys-checked.sql" check novalidate_ok="$ok"
}

# ---- 6 ---------------------------------------------------------------------------------------------------------------
test_users() {  # as ADMIN: creating APEX accounts outside an APEX session needs APEX instance rights (script header)
  # an application whose DB tests need the users too (KYC: tests/setup/01_kyc_test_users.sql, job 7) makes them in job 7 while
  # job 8 runs in parallel: both take one database lock (held until the session ends), so only one creates them at a time
  local f rc
  f=$(mktemp --suffix .sql)
  cat > "$f" <<SQL
declare
    l_handle varchar2(128);
    l_result integer;
begin
    dbms_lock.allocate_unique('XXCI_TEST_USERS', l_handle);
    l_result := dbms_lock.request(l_handle, dbms_lock.x_mode, 900, false);
    if l_result not in (0, 4) then
        raise_application_error(-20001, 'the lock of the test users could not be taken (' || l_result || ')');
    end if;
exception
    when others then   -- no lock (e.g. no execute on DBMS_LOCK): the users are made anyway, as before
        dbms_output.put_line('info: no lock for the test users: ' || substr(sqlerrm, 1, 200));
end;
/
@"$THIS/db/admin/test-users.sql"
SQL
  S ADMIN "$f" check; rc=$?; rm -f "$f"; return "$rc"
}
db_tests() {    # the DB tests; a FAIL line or an ORA- / PLS- error fails the step
  # order: tests/setup/*.sql (the test fixtures) first, then the feature tests, then tests/*.sql - each in name order.
  # DB_TESTS (job 1, checks/affected.py): ALL, or the tests a pull request affects (the fixtures always run).
  # A file runs as the application schema, or as the schema named in a "-- Schema: <NAME>" line in its first 10 lines.
  # I: consecutive files of one schema run in ONE SQLcl session (one start-up and sign-in, not one per file); between
  # files the session is reset (rollback, no APEX session, package state cleared). A file that ends the session itself
  # (exit / quit) runs in its own session.
  local t schema rel wrapper="" group="" n=0
  : > "$LOG_DIR/tests-expected"
  flush() {   # the open session's files; the next file starts a new session (also after a file run on its own)
    if [ -n "$wrapper" ]; then S "$group" "$wrapper"; rm -f "$wrapper"; fi
    wrapper=""; group=""
  }
  for t in "$THIS"/tests/setup/*.sql "$THIS"/features/*/tests/*.sql "$THIS"/tests/*.sql; do
    [ -f "$t" ] || continue
    rel=${t#"$ROOT"/}
    case $rel in
      "$APP_REL"/tests/setup/*) ;;
      *) if [ "${DB_TESTS:-ALL}" != ALL ] && ! printf ' %s ' "$DB_TESTS" | grep -qF " $rel "; then continue; fi ;;
    esac
    n=$((n + 1)); echo "$rel" >> "$LOG_DIR/tests-expected"
    schema=$(sed -n '1,10s/^-- Schema: *\([A-Z][A-Z0-9_]*\).*/\1/p' "$t" | head -1); schema=${schema:-$APP_SCHEMA}
    # a file that ends the session (exit / quit) or runs other scripts (@ / @@ - their settings would carry over)
    # runs in its own session
    if grep -qiE '^[[:space:]]*(exit|quit\b|@)' "$t"; then
      flush; echo "== $rel (as $schema)"; S "$schema" "$t"; continue
    fi
    if [ -z "$wrapper" ] || [ "$schema" != "$group" ]; then flush; group=$schema; wrapper=$(mktemp --suffix .sql); fi
    cat >> "$wrapper" <<SQL
prompt == $rel (as $schema)
@"$t"
rollback;
begin apex_session.delete_session; exception when others then null; end;
/
exec dbms_session.reset_package
set define on serveroutput on size unlimited
SQL
  done > "$LOG_DIR/tests-detail.log" 2>&1
  flush >> "$LOG_DIR/tests-detail.log" 2>&1
  awk '/^== /{f=$2} /^(FAIL|ORA-|PLS-)/{print f ": " $0}' "$LOG_DIR/tests-detail.log" | head -200   # L4
  # the test files that failed, and those that never ran (a session ended early): run again by the next run (Q2)
  awk '/^== /{f=$2} /^(FAIL|ORA-|PLS-)/{print f}' "$LOG_DIR/tests-detail.log" | sort -u > "$LOG_DIR/failed-tests"
  grep -oE '^== [^ ]+' "$LOG_DIR/tests-detail.log" | cut -c4- | sort -u > "$LOG_DIR/tests-ran"
  local missing
  missing=$(sort -u "$LOG_DIR/tests-expected" | comm -23 - "$LOG_DIR/tests-ran")
  if [ -n "$missing" ]; then printf '%s\n' "$missing" >> "$LOG_DIR/failed-tests"; sort -u -o "$LOG_DIR/failed-tests" "$LOG_DIR/failed-tests"; fi
  local pass fail err
  pass=$(grep -c '^PASS' "$LOG_DIR/tests-detail.log")
  fail=$(grep -c '^FAIL' "$LOG_DIR/tests-detail.log")
  err=$(grep -cE '^(ORA|PLS)-' "$LOG_DIR/tests-detail.log")
  if [ -s "$LOG_DIR/failed-tests" ]; then   # the whole output of the fixtures and of the first failing files: the FAIL / ORA- lines alone do not show the cause
    local bad
    { grep -F '/tests/setup/' "$LOG_DIR/tests-ran"; head -6 "$LOG_DIR/failed-tests"; } | sort -u | while read -r bad; do
      echo "---- output of $bad"
      awk -v f="$bad" '/^== /{show = ($2 == f)} show' "$LOG_DIR/tests-detail.log" | head -60
    done
  fi
  if [ "${DB_TESTS:-ALL}" = ALL ]; then echo "$n test file(s): all"; else echo "$n test file(s): the fixtures and the tests this pull request affects"; fi
  echo "PASS: $pass  FAIL: $fail  errors: $err" | tee "$LOG_DIR/tests-summary"
  # every file that should run must have run: a file that ends its session early would otherwise pass unseen
  if [ -n "$missing" ]; then
    echo "FAIL test files expected: $n, ran: $(grep -c . "$LOG_DIR/tests-ran") - did not run: $(echo "$missing" | tr '\n' ' ')"
    return 1
  fi
  [ "$fail" -eq 0 ] && [ "$err" -eq 0 ]
}

select_tests() {   # 7.1 / 4.Q6: which DB tests run (LOG_DIR/db-tests; the fixtures always run)
  # full (a fresh install and upgrade test ran): the tests of the pull request (DB_TESTS, job 1 - ALL in the full run).
  # delta (reuse / app: the database held a fully verified version): only what changed since the head commit last
  #   tested, and the test files that failed then (Q2) - everything else passed against the same code.
  # quick (job 4 quick check): the tests of the changed code objects and of every object that calls them (the live
  #   database's dependencies), the delta, and the files that failed last time - never ALL (the full deploy follows).
  local kind=$1 prev delta="" sel="" names
  if [ "$kind" = full ]; then
    echo "${DB_TESTS:-ALL}" > "$LOG_DIR/db-tests"; echo "the tests of this pull request: ${DB_TESTS:-ALL}"; return 0
  fi
  read_record || return 1
  if [ "$kind" = failed ]; then   # retest: the files that failed last time only
    sel=$(awk '$1 == "FAILED" {print $2}' "$LOG_DIR/record.txt" | while read -r f; do [ -f "$ROOT/$f" ] && echo "$f"; done | sort -u | tr '\n' ' ')
    echo "${sel:-NONE}" > "$LOG_DIR/db-tests"; echo "the test files that failed last time: ${sel:-none}"; return 0
  fi
  prev=$(awk '$1 == "DEPLOYED" {print $7}' "$LOG_DIR/record.txt")
  if [ -n "$prev" ] && [ "$prev" != - ] && git -C "$ROOT" cat-file -e "$prev^{commit}" 2>/dev/null; then
    delta=$(cd "$ROOT" && python3 "$HERE/../checks/affected.py" "$prev" | sed -n 's/^db_tests=//p')
    echo "changed since the last tested commit ${prev:0:7}: $delta"
  else
    delta=ALL; echo "no tested commit recorded (or not in this checkout) - the tests of this pull request"
  fi
  if [ "$kind" = quick ]; then
    names=$(tr '\n' ' ' < "$LOG_DIR/changed-objects")
    if [ -n "${names// /}" ]; then
      callers "$names" > "$LOG_DIR/callers" || return 1
      echo "changed code objects: $names; their callers: $(tr '\n' ' ' < "$LOG_DIR/callers")"
      sel=$(cd "$ROOT" && python3 "$HERE/../checks/affected.py" --objects "$names $(tr '\n' ' ' < "$LOG_DIR/callers")" | sed -n 's/^db_tests=//p')
    fi
    [ "$delta" = ALL ] && delta=""   # the full deploy runs everything after the quick check
  elif [ "$delta" = ALL ]; then
    echo "${DB_TESTS:-ALL}" > "$LOG_DIR/db-tests"; echo "the tests of this pull request: ${DB_TESTS:-ALL}"; return 0
  fi
  sel=$({ tr ' ' '\n' <<< "$sel $delta"; awk '$1 == "FAILED" {print $2}' "$LOG_DIR/record.txt"; } | grep -vE '^(NONE)?$' \
        | while read -r f; do [ -f "$ROOT/$f" ] && echo "$f"; done | sort -u | tr '\n' ' ')
  echo "${sel:-NONE}" > "$LOG_DIR/db-tests"
  echo "DB tests this run (with the fixtures): ${sel:-none besides the fixtures}"
}
callers() {   # the objects that use the given ones (all levels), from the live database
  local n list=""
  for n in $1; do safe "$n" || return 1; list="$list,'$n'"; done
  ci_exec "$APP_SCHEMA" "set heading off feedback off pagesize 0" \
    "select distinct 'DEP ' || name from user_dependencies start with referenced_owner = user and referenced_name in ('-'$list)" \
    " connect by nocycle prior name = referenced_name and referenced_owner = user;" | sed -n 's/^DEP //p' | sort -u
}
apply_code() {   # 4.Q2 the changed code objects alone, in install order, in one session (each file: one CREATE OR REPLACE)
  local f w n=0
  w=$(mktemp --suffix .sql); echo "set define off" > "$w"
  while read -r f; do
    [ -n "$f" ] || continue; safe "$f" || return 1
    printf 'prompt == %s\n@"%s"\n' "$f" "$THIS/db/deploy/$f" >> "$w"; n=$((n + 1))
  done < "$LOG_DIR/patch-files"
  if [ "$n" -eq 0 ]; then rm -f "$w"; echo "no code object changed since the deployed version"; return 0; fi
  S "$APP_SCHEMA" "$w" check; local rc=$?; rm -f "$w"
  [ "$rc" -eq 0 ] && echo "$n code object file(s) applied"
}

test_passwords() {  # 8.2 (H1): this run's random password for every test user
  S ADMIN "$HERE/test-passwords.sql" check workspace="$WORKSPACE" users="$(test_user_names)" pw="$UI_PW"
}
kyc_tables() {   # 6k.0: the pipeline's record tables of KYC (xxci_kyc_*): remove_app / record_objects need them
  S CI "$HERE/deployed.sql" check mode=get t="$XT" app_code="$APP_CODE" > "$LOG_DIR/record.txt" || { cat "$LOG_DIR/record.txt"; return 1; }
}
kyc_grants() {   # 6k.0a: COMMON's grants to the registered applications and the onboarding entry to the workspace schemas
  # the COMMON install (5.2) runs before its application exists, so GRANT_ONBOARDING found no workspace and granted nothing
  local schema
  schema=$(sed -n 's/^APP_SCHEMA=\([A-Za-z0-9_]*\).*/\1/p' "$ROOT/repos/common/deployment/app.env")
  # the application's schema ($APP_SCHEMA: KYC's) must hold EXECUTE on the onboarding package: GRANT_ONBOARDING gives it when it finds
  # COMMON's workspace; when it did not (the 6k run of 30 Dec: PLS-00201 in 6k.1), it is granted here, and the result is printed
  ci_exec "$schema" "set serveroutput on" "declare" "    l_n pls_integer;" "begin" \
    "    xxfnd_share_pkg.grant_to_applications;" "    xxfnd_share_pkg.grant_onboarding;" \
    "    select count(*) into l_n from user_tab_privs_made where table_name = 'XXFND_ONBOARD_PKG' and grantee = '$APP_SCHEMA' and privilege = 'EXECUTE';" \
    "    if l_n = 0 then" \
    "        execute immediate 'grant execute on xxfnd_onboard_pkg to $APP_SCHEMA';" \
    "        dbms_output.put_line('GRANT_ONBOARDING did not reach $APP_SCHEMA: EXECUTE on XXFND_ONBOARD_PKG granted directly');" \
    "    else" \
    "        dbms_output.put_line('$APP_SCHEMA holds EXECUTE on XXFND_ONBOARD_PKG');" \
    "    end if;" "end;" "/"
}
kyc_present() {   # 6k.1a: is KYC's APEX application on the database? (yes: re-register it; no: install it)
  local out
  rm -f "$LOG_DIR/kyc-missing"
  out=$(ci_exec "$APP_SCHEMA" "set heading off feedback off pagesize 0" \
    "select 'KYC-APP ' || count(*) from apex_applications where application_id = $APP_ID;") || { echo "$out"; return 1; }
  if grep -q '^KYC-APP [1-9]' <<< "$out"; then echo "KYC is on this database: it is re-registered in COMMON, not reinstalled"; return 0; fi
  echo "info: KYC is not on this database: it is installed"
  : > "$LOG_DIR/kyc-missing"
}
kyc_reregister() {   # 6k.2: after COMMON was removed and installed again, KYC's setup in COMMON is registered again by KYC's own idempotent
  # upgrade scripts (tables and data of KYC stay; a re-run changes nothing), then the APEX id of every registered application.
  # When COMMON was rebuilt, rows of KYC point at COMMON rows that are gone (30 Dec: ORA-02298 on XXCMP_REQUESTS_FK_DEPT): then KYC is
  # installed again from scratch (remove, install, test data) - the same result, only slower.
  if kyc_register; then return 0; fi
  echo "info: KYC could not be registered over this COMMON (its rows point at COMMON rows that are gone) - KYC is installed again"
  remove_app && remove_test_accounts && deploy "$THIS" install && load_data "$THIS" strict
}
kyc_register() {
  record_objects "$THIS" || return 1
  S "$APP_SCHEMA" "$THIS/db/deploy/upgrade/run-all.sql" check || return 1
  ci_exec "$APP_SCHEMA" "begin" "    xxfnd_util_pkg.set_install_mode(true);" \
    "    for a in (select application_code from xxfnd_applications) loop xxfnd_application_pkg.set_apex_id(a.application_code); end loop;" \
    "    xxfnd_util_pkg.set_install_mode(false);" "    commit;" \
    "exception when others then xxfnd_util_pkg.set_install_mode(false); raise;" "end;" "/"
}
kyc_installed() {   # I-423: KYC is tested after a COMMON PR only when the database holds it (registered in COMMON); else a notice
  local out schema
  schema=$(sed -n 's/^APP_SCHEMA=\([A-Za-z0-9_]*\).*/\1/p' "$ROOT/repos/common/deployment/app.env")
  rm -f "$LOG_DIR/kyc-absent"
  out=$(ci_exec ADMIN "set heading off feedback off pagesize 0" \
    "select 'KYC-REG ' || count(*) from $schema.xxfnd_applications where application_code = '$APP_CODE';") || { echo "$out"; return 1; }
  if grep -q '^KYC-REG [1-9]' <<< "$out"; then echo "KYC is installed on this database: it is tested"; return 0; fi
  echo "info: KYC is not installed on this database - its tests are skipped (a COMMON PR installs it in job 6k first; this means that job did not run)"
  : > "$LOG_DIR/kyc-absent"
}
ui_smoke() {    # 8.3 every page (on a pull request: its pages, PAGES from job 1) as each test user (Playwright: video, screenshots, trace)
  UI_PASSWORD=$UI_PW python3 "$HERE/../ui/smoke_ui.py" --base "${APP_URL:?APP_URL is not set}" --app-id "$APP_ID" \
    --app-path "$APP_PATH" --pages "$THIS/dist/app/pages" --users "$UI_USERS" --skip "$UI_SKIP_PAGES" \
    --only "$( [ "${PAGES:-ALL}" = ALL ] || echo "$PAGES")" --out "$REPORT_DIR/ui"   # PAGES: a PR's pages (K)
}
page_errors_mark() {   # before 8.3: the last error id, so 8.3a lists only the errors the browser test caused
  ci_exec ADMIN "set heading off feedback off pagesize 0" \
    "select 'MARK ' || nvl(max(error_id), 0) from $APP_SCHEMA.xxfnd_error_log;" | awk '$1 == "MARK" {print $2}' > "$LOG_DIR/error-mark"
}
page_errors() {   # 8.3a (I-067): the errors the application logged while the browser test opened its pages - a page can
  # log an error without showing an ORA- code on screen; listed as notices (page, user, message), never a failure
  # (release 126, I-067: "Dialog page ... cannot be rendered" is left out - the test opens every page by its URL, and
  # APEX logs that for a dialog page opened outside a dialog; it is the test's doing, not the page's)
  local m out; m=$(cat "$LOG_DIR/error-mark" 2>/dev/null); [[ $m =~ ^[0-9]+$ ]] || m=0
  out=$(ci_exec ADMIN "set heading off feedback off pagesize 0 linesize 700 trimspool on" \
    "select 'info: page ' || page_id || ' (' || user_name || '): ' || substr(replace(replace(error_message, chr(10), ' '), chr(13)), 1, 400) || ' [error ' || error_id || ']' from $APP_SCHEMA.xxfnd_error_log where error_id > $m and application_id = $APP_ID and error_message not like '%Dialog page % cannot be rendered successfully%' order by error_id fetch first 50 rows only;") || { echo "$out"; return 0; }
  out=$(grep '^info: page ' <<< "$out" || true)
  if [ -n "$out" ]; then echo "$out"; else echo "no page error logged during the browser test"; fi
}
sert_eval() {   # 7.4 APEX-SERT evaluation (report; findings are listed, the step fails only when SERT cannot run)
  local out
  out=$(S ADMIN "$HERE/sert-eval.sql" check app_id="$APP_ID" workspace="$WORKSPACE" out="$REPORT_DIR/apex-sert-findings.csv") || { echo "$out"; return 1; }
  if echo "$out" | grep -q '^SERT-SKIP'; then   # no rules for this APEX version, and none to carry forward: a notice, not a failure
    echo "info: $(echo "$out" | sed -n 's/^SERT-SKIP //p')" | tee "$REPORT_DIR/apex-sert-summary.txt"
    return 0
  fi
  # the rules of an older APEX version were carried forward (SERT's own upgrade path): said once, in the notices
  echo "$out" | sed -n 's/^SERT-NOTE /info: /p'
  if ! echo "$out" | grep -q '^SERT EVALUATION COMPLETED'; then   # the evaluation did not complete: show everything SERT said (the cause), then fail
    echo "FAIL APEX-SERT did not complete the evaluation of application $APP_ID - its output:"; echo "$out"
    return 1
  fi
  echo "$out" | grep '^SERT ' | tee "$REPORT_DIR/apex-sert-summary.txt"
}
dbsat() {       # 7.5 Oracle DBSAT (collect + report) - needs the user's DBSAT download (repository variables)
  if [ -z "${DBSAT_ZIP_URL:-}" ] || [ -z "${DBSAT_ZIP_SHA256:-}" ]; then
    echo "info: DBSAT skipped - set the repository variables DBSAT_ZIP_URL and DBSAT_ZIP_SHA256 (issue #209)"
    return 0
  fi
  local ic=$TOOLS/instantclient wdir=$TOOLS/wallet d=$TOOLS/dbsat
  rm -rf "$ic" "$wdir" "$d"; mkdir -p "$ic" "$wdir" "$d"
  bash "$HERE/../lib/fetch.sh" "$IC_BASIC_URL" "$IC_BASIC_SHA256" "$ic/basic.zip" &&
  bash "$HERE/../lib/fetch.sh" "$IC_SQLPLUS_URL" "$IC_SQLPLUS_SHA256" "$ic/sqlplus.zip" &&
  bash "$HERE/../lib/fetch.sh" "$DBSAT_ZIP_URL" "$DBSAT_ZIP_SHA256" "$d/dbsat.zip" || return 1
  (cd "$ic" && unzip -qo basic.zip && unzip -qo sqlplus.zip) && (cd "$d" && unzip -qo dbsat.zip) && unzip -qo "${WALLET:?}" -d "$wdir" || return 1
  sed -i "s#?/network/admin#$wdir#" "$wdir/sqlnet.ora"
  local home dbsat_dir; home=$(dirname "$(find "$ic" -name sqlplus -type f | head -1)")
  # the DBSAT launcher may sit in a folder of the zip, or in a zip inside it (Oracle's download): found, not assumed
  if ! find "$d" -type f -name dbsat | grep -q .; then
    find "$d" -type f -name '*.zip' ! -path "$d/dbsat.zip" -print0 | while IFS= read -r -d '' z; do (cd "$(dirname "$z")" && unzip -qo "$z"); done
  fi
  dbsat_dir=$(dirname "$(find "$d" -type f -name dbsat | head -1)")
  [ -f "$dbsat_dir/dbsat" ] || { echo "the DBSAT zip has no dbsat launcher (files: $(cd "$d" && find . -maxdepth 2 | head -20 | tr '\n' ' '))"; return 1; }
  chmod +x "$dbsat_dir/dbsat"
  # DBSAT reads the password from the terminal prompt; it is given on stdin and never echoed
  (cd "$dbsat_dir" && export PATH="$home:$PATH" LD_LIBRARY_PATH="$home" TNS_ADMIN="$wdir" &&
    printf '%s\n' "$ADMIN_PW" | ./dbsat collect -n "ADMIN@$VAL_DB_SERVICE" "$REPORT_DIR/dbsat" &&
    ./dbsat report -n "$REPORT_DIR/dbsat")
}

# ---- 7 ---------------------------------------------------------------------------------------------------------------
readable_export() {   # 9.3a the tested application as readable YAML (documentation)
  local out=$1 f
  rm -rf "$out"; mkdir -p "$out"
  f=$(mktemp --suffix .sql)
  printf 'apex export -applicationid %s -exptype READABLE_YAML -split -skipexportdate -dir %s\n' "$APP_ID" "$out" > "$f"
  S "$APP_SCHEMA" "$f" check; local rc=$?; rm -f "$f"
  [ "$rc" -eq 0 ] && [ -n "$(find "$out" -type f | head -1)" ]
}
schemaspy() {   # 9.3b SchemaSpy HTML documentation of the tested schema (tables, columns, comments, keys, diagrams)
  local out=$1 lib=$TOOLS/schemaspy wdir=$TOOLS/wallet-jdbc
  rm -rf "$lib" "$wdir" "$out"; mkdir -p "$lib" "$wdir" "$out"
  bash "$HERE/../lib/fetch.sh" "$SCHEMASPY_URL" "$SCHEMASPY_SHA256" "$lib/schemaspy.jar" &&
  bash "$HERE/../lib/fetch.sh" "$OJDBC_URL" "$OJDBC_SHA256" "$lib/ojdbc11.jar" &&
  bash "$HERE/../lib/fetch.sh" "$ORAPKI_URL" "$ORAPKI_SHA256" "$lib/oraclepki.jar" && unzip -qo "${WALLET:?}" -d "$wdir" || return 1
  # a SchemaSpy database type for a wallet connection (TNS alias + wallet folder); the proxy user reads XXFUSION
  cat > "$lib/ora-wallet.properties" <<PROPS
extends=ora
description=Oracle (wallet)
connectionSpec=jdbc:oracle:thin:@<db>?TNS_ADMIN=<host>
db=TNS alias of the wallet
host=wallet folder
driver=oracle.jdbc.OracleDriver
PROPS
  java -jar "$lib/schemaspy.jar" -t "$lib/ora-wallet.properties" -dp "$lib/ojdbc11.jar:$lib/oraclepki.jar" \
    -db "$VAL_DB_SERVICE" -host "$wdir" -u "${CI_USER}[$APP_SCHEMA]" -p "$CI_PW" -s "$APP_SCHEMA" -cat % \
    -vizjs -noimplied -o "$out" && [ -f "$out/index.html" ]
}

# ---- 9.1 -------------------------------------------------------------------------------------------------------------
export_app() {  # APEXlang export (SQLcl) of the application that passed jobs 5-8
  local out=$1 f
  rm -rf "$out"; mkdir -p "$out"
  f=$(mktemp --suffix .sql)
  printf 'apex export -applicationid %s -exptype APEXLANG -split -skipexportdate -dir %s\n' "$APP_ID" "$out" > "$f"
  S "$APP_SCHEMA" "$f" check; local rc=$?; rm -f "$f"
  [ "$rc" -eq 0 ] && find "$out" -name application.apx | grep -q .
}

# every database job: a new random password for the pipeline user, for this job only (set here, outside a step:
# a step runs in a subshell); 24 characters - upper, lower, digits (ADB password rules), no quote
if [ "${1:-}" != ui ]; then   # the browser job never signs in as the pipeline user
  CI_PW="Ci$(openssl rand -hex 10)Z9"
  echo "::add-mask::$CI_PW"
  export CI_PW
fi
ci_password() { S ADMIN "$HERE/ci-password.sql" check ci_user="$CI_USER" ci_pw="$CI_PW"; }

# the browser job (ui) runs beside the DB-test job and never signs in as the pipeline user: it leaves the password
# alone (a new one would lock the other job out)
# N.0 of each database job: the pipeline user's new password (job 8 signs in as ADMIN only)
# (job 9 calls run.sh twice: finalize 9.0, then docs 9.3 - its documentation steps are 9.3a and 9.3b)
case ${1:-} in setup) n=3.0 ;; quick) n=4.0 ;; fresh) n=5.0 ;; upgrade) n=6.0 ;; kyc-install) n=6k.0 ;; kyc-test) n=7.6 ;; test) n=7.0 ;; finalize) n=9.0 ;; docs) n=9.3 ;; *) n=0.0 ;; esac
# kyc-ui (I-423) runs in the ui job and never signs in as the pipeline user. kyc-test is its own run.sh process with its own
# random password (CI_PW above), so it sets it like every database job (7.6-ci-password) - else its XXCUS sessions are denied (ORA-01017)
if [ "${1:-}" != ui ] && [ "${1:-}" != kyc-ui ]; then step "$n-ci-password" ci_password; fi
if [ "${1:-}" = ui ] || [ "${1:-}" = kyc-ui ]; then   # H1: the test users' password of this run (random, masked, never in git or a file)
  UI_PW="Ui$(openssl rand -hex 10)Z9"
  echo "::add-mask::$UI_PW"
  export UI_PW
fi
case ${1:?usage: run.sh setup|quick|fresh|upgrade <base-ref>|test|ui|kyc-install|kyc-test|kyc-ui|finalize <dir>|docs <dir>} in
  setup)
    step 3.1-start-db start_db
    step 3.2-bootstrap bootstrap
    step 3.2a-deploy-decision decide
    step 3.3-drop-old-backups drop_old_backups
    # I-075: APEX-SERT only in the full validation (Ready for review / full run); installed once, never removed
    if [ "${FULL_VALIDATION:-}" = true ]; then step 3.4-apex-sert sert_install
    else step 3.4-apex-sert echo "info: APEX-SERT runs in the full validation only (mark the PR Ready for review) - skipped"; fi
    # I-106: what this application stands on (REQUIRES in its app.env: KYC needs COMMON installed and itself registered in it)
    step 3.5-prerequisites prerequisites ;;
  quick)   # job 4 quick check (deploy=patch): the changed code alone, then its tests; the full deploy follows
    tr ' ' '\n' <<< "${PATCH_FILES:-}" | grep . > "$LOG_DIR/patch-files"
    tr ' ' '\n' <<< "${CHANGED_OBJECTS:-}" | grep . > "$LOG_DIR/changed-objects"
    step 4.Q0-version-guard guard patch CI
    if [ ! -s "$LOG_DIR/patch-files" ] && [ "${APP_CHANGED:-true}" != true ]; then
      # a failed run (4.Q7) already applied, validated and recorded this code: resume at the tests (4.Q6), no re-apply
      echo "info: the database already holds this code (applied and validated by an earlier run) - 4.Q1-4.Q5 skipped, the tests run (4.Q6-4.Q8)"
    else
      step 4.Q1-mark-record mark_dirty code
      step 4.Q2-apply-code apply_code
      if [ "${APP_CHANGED:-true}" = true ]; then
        step 4.Q3-import-app deploy "$THIS" app
      else
        step 4.Q3-import-app echo "info: the application (without its supporting objects) is the deployed one - not imported for the quick check"
      fi
      step 4.Q4-online-validation validate_online
      step 4.Q5-record-version record_deployed PATCH
    fi
    step 4.Q6-select-tests select_tests quick
    DB_TESTS=$(cat "$LOG_DIR/db-tests"); export DB_TESTS
    export KEEP_GOING=1
    step 4.Q7-db-tests db_tests
    step 4.Q8-record-tests record_tests failed
    finish ;;
  fresh)
    if [ "${APP_ONLY:-false}" = true ]; then
      # the database already holds this version's database objects: only the APEX application is replaced
      step 5.0a-version-guard guard app CI
      step 5.0b-mark-record mark_dirty app
      step 5.1-remove-apex-app remove_apex_app
      step 5.2-import-app deploy "$THIS" app
    else
      if [ "${DEPLOY:-full}" = loaded ]; then
        step 5.0a-loaded-guard loaded_guard
      elif [ "${DEPLOY:-full}" = data ]; then
        step 5.0a-install-guard install_guard
      else
        step 5.0b-mark-record mark_dirty all
        step 5.1-remove-app remove_app
        step 5.1a-remove-test-accounts remove_test_accounts
        step 5.2-deploy-this deploy "$THIS" install
        step 5.2a-record-install record_install
      fi
      if [ "${DEPLOY:-full}" != loaded ]; then
        step 5.2b-load-test-data load_data "$THIS" strict
        step 5.2c-data-loaded forget_install
      fi
      trap keep_resume_steps EXIT   # I-078: from here on a failure resumes at the failed step next time
    fi
    rstep 5.3-online-validation validate_online
    rstep 5.4-dependency-check dependency_check
    if [ "${APP_ONLY:-false}" != true ]; then rstep 5.5-record-fresh-install record_fresh; fi
    # (C - the DB tests on the fresh install - is held back: the tests still need the data an upgraded database has)
    # F: no upgrade test when this version has the base's database scripts - the fresh install is the deployed version
    # application only, or F (the database scripts are the base's): no upgrade test (job 6) - this version is deployed now
    if [ "${APP_ONLY:-false}" = true ] || [ "${DB_CHANGED:-true}" = false ]; then step 5.6-record-version record_deployed FULL; fi ;;
  upgrade)
    # deploy=upgrade (job 5 skipped: it passed for this version on an earlier run) - that pass must still be recorded
    if [ "${DEPLOY:-full}" = upgraded ]; then
      # deploy=upgraded: 6.1-6.5 passed for this version on an earlier run - resume at 6.6 (I-078 / option A)
      step 6.0a-upgraded-guard upgraded_guard
    else
      if [ "${DEPLOY:-full}" = upgrade ]; then step 6.0a-version-guard guard upgrade CI; fi
      step 6.0b-mark-record mark_dirty keep-fresh
      step 6.1-remove-app remove_app
      step 6.2-build-last build_last "${2:?base ref}"
      step 6.2a-deploy-last deploy "$LAST/$APP_REL" install
      step 6.3-load-last-test-data load_last_data
      step 6.4-snapshot snapshot_before
      step 6.5-upgrade-this deploy "$THIS" upgrade
      step 6.5a-record-upgraded record_upgraded
    fi
    trap keep_resume_steps EXIT   # I-078: from here on a failure resumes at the failed step next time
    rstep 6.6-nothing-lost compare
    rstep 6.7-load-this-test-data load_data "$THIS" strict
    rstep 6.8-same-as-fresh-install same_as_fresh
    rstep 6.9-online-validation validate_online
    step 6.10-record-version record_deployed FULL ;;
  test)   # job 7 (database): A - every step runs; the job fails at the end with all of their failures together
    export KEEP_GOING=1
    # reuse / app: the database held a fully verified version - only what changed since the last tested commit (Q2)
    if [ "${DEPLOY:-full}" = retest ]; then
      # retest: the database holds the version it passed with; only the test data changed - load it, run the test
      # files that failed last time (and the fixtures), record the version when they pass. No scans, no browser test.
      step 7.0a-version-guard guard retest CI || finish
      step 7.0b-load-test-data load_data "$THIS" strict || finish
      step 7.0c-test-prerequisites test_prerequisites
      step 7.1-select-tests select_tests failed
      DB_TESTS=$(cat "$LOG_DIR/db-tests" 2>/dev/null || echo NONE); export DB_TESTS
      step 7.2-db-tests db_tests
      step 7.2a-record-tests record_tests failed
      if [ ! -s "$LOG_DIR/failed" ]; then step 7.3-record-version record_deployed FULL; fi
      finish; exit 0
    fi
    case ${DEPLOY:-full} in reuse|app) kind="delta" ;; *) kind="full" ;; esac
    step 7.0a-version-guard guard version CI || finish
    step 7.1-select-tests select_tests "$kind"
    DB_TESTS=$(cat "$LOG_DIR/db-tests" 2>/dev/null || echo "${DB_TESTS:-ALL}"); export DB_TESTS
    step 7.2-db-tests db_tests
    step 7.2a-record-tests record_tests
    # reuse: the application and database are the ones scanned - a scan that passed for this version is not run again (Q3)
    for c in sert:7.4-apex-sert:sert_eval dbsat:7.5-dbsat:dbsat; do
      IFS=: read -r check name fn <<< "$c"
      if [ "${FULL_VALIDATION:-}" != true ]; then   # I-075
        step "$name" echo "info: $check runs in the full validation only (mark the PR Ready for review) - skipped"
      elif passed_before "$check" CI; then
        step "$name" echo "info: $check passed for this version on an earlier run (database not redeployed) - not run again"
      elif step "$name" "$fn"; then
        record_passed "$check" CI > /dev/null || true
      fi
    done
    finish ;;
  ui)     # job 8 (browser, in parallel with job 7 - G): test users, then every page as each of them
    export KEEP_GOING=1
    # reuse: the application is the one tested - a browser test that passed for this version and these pages is not
    # run again (Q4)
    step 8.0-version-guard guard version ADMIN || finish
    if passed_before ui ADMIN; then
      step 8.3-browser-tests echo "info: the browser test passed for this version on an earlier run (application not redeployed) - not run again"
      finish; exit 0
    fi
    step 8.1-test-users test_users
    step 8.2-test-passwords test_passwords
    page_errors_mark || true
    step 8.3-browser-tests ui_smoke
    step 8.3a-page-errors page_errors
    if [ ! -s "$LOG_DIR/failed" ]; then record_passed ui ADMIN > /dev/null || true; fi
    finish ;;
  kyc-install)   # job 6k, COMMON PR only (APP_DIR=repos/kyc): KYC is installed on top of this COMMON version, before jobs 7 / 8 test it
    # the database holds the last release of every application (user decision): KYC is installed only when missing; after COMMON's
    # removal (5.1 / 6.1) KYC is re-registered in COMMON, not reinstalled (#445)
    step 6k.0-kyc-record-tables kyc_tables
    step 6k.0a-kyc-grants kyc_grants
    step 6k.1-kyc-prerequisites prerequisites
    step 6k.1a-kyc-present kyc_present
    if [ -f "$LOG_DIR/kyc-missing" ]; then
      step 6k.2-kyc-remove-app remove_app
      step 6k.2a-kyc-remove-test-accounts remove_test_accounts
      step 6k.3-kyc-install deploy "$THIS" install
      step 6k.4-kyc-test-data load_data "$THIS" strict
    else
      step 6k.2-kyc-reregister kyc_reregister
    fi
    step 6k.5-kyc-online-validation validate_online
    finish ;;
  kyc-test)   # job 7 after test (I-423), COMMON PR only: the database tests of KYC, installed on the same database (APP_DIR=repos/kyc)
    # KYC is whatever the database holds from its last run; no version guard, no record - a COMMON change must not break it
    export KEEP_GOING=1
    step 7.6a-kyc-installed kyc_installed
    if [ -f "$LOG_DIR/kyc-absent" ]; then finish; exit 0; fi
    DB_TESTS=ALL; export DB_TESTS
    step 7.6-kyc-db-tests db_tests
    finish ;;
  kyc-ui)     # job 8 after ui (I-423), COMMON PR only: the pages of KYC as KYC's test users (APP_DIR=repos/kyc)
    export KEEP_GOING=1
    PAGES=ALL; export PAGES   # every page of KYC, not the COMMON pages of this pull request
    step 8.5-kyc-installed kyc_installed
    if [ -f "$LOG_DIR/kyc-absent" ]; then finish; exit 0; fi
    step 8.5-kyc-test-users test_users
    step 8.5a-kyc-test-passwords test_passwords
    step 8.5b-kyc-browser-tests ui_smoke
    finish ;;
  finalize)
    step 9.0a-version-guard guard version CI
    step 9.1-export export_app "${2:?output dir}/app" ;;
  docs)   # E: after the merge (9.3 is not needed to merge)
    step 9.3a-apex-docs readable_export "${2:?output dir}/apex-docs"
    step 9.3b-db-docs schemaspy "$2/db-docs" ;;
  *)
    echo "unknown job: $1" >&2; exit 2 ;;
esac
