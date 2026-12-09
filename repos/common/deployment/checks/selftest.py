#!/usr/bin/env python3
"""Self-test of the pipeline's decision logic (step 1.1):
  - checks/affected.py chooses the DB tests and pages a pull request affects (and the tests of given objects)
  - checks/fingerprint.py: renumbering keeps the structure; a code change changes only the code manifest
  - db/decide.py: reuse / app / patch / full from what the database holds
A throwaway git repository holds a small COMMON layout; each case compares the choice. Exit 1 when any is wrong."""
import os, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))


def git(*a, cwd):
    subprocess.run(['git', *a], cwd=cwd, check=True, capture_output=True)


def write(root, path, text='x\n'):
    p = os.path.join(root, path); os.makedirs(os.path.dirname(p), exist_ok=True); open(p, 'w').write(text)


def case(root, name, files, want_tests, want_pages):
    base = subprocess.run(['git', 'rev-parse', 'HEAD'], cwd=root, capture_output=True, text=True).stdout.strip()
    for f, t in files.items():
        write(root, f, t)
    git('add', '-A', cwd=root); git('commit', '-qm', name, cwd=root)
    out = subprocess.run([sys.executable, os.path.join(HERE, 'affected.py'), base], cwd=root, capture_output=True,
                         text=True, check=True).stdout
    got = dict(l.split('=', 1) for l in out.split('\n') if '=' in l)
    ok = got.get('db_tests') == want_tests and got.get('pages') == want_pages
    print(('PASS ' if ok else 'FAIL ') + f'{name}: db_tests={got.get("db_tests")} pages={got.get("pages")}')
    return ok


with tempfile.TemporaryDirectory() as root:
    git('init', '-q', cwd=root); git('config', 'user.email', 't@t', cwd=root); git('config', 'user.name', 't', cwd=root)
    write(root, 'repos/common/features/reference-data/db/package_bodies/xxfnd_lookup_pkg.pkb')
    write(root, 'repos/common/features/reference-data/tests/r90_lookup_test.sql')
    write(root, 'repos/common/features/reference-data/pages/p00102-lookups.apx')
    write(root, 'repos/common/tests/r78_common_test.sql', 'begin xxfnd_lookup_pkg.x; end;\n')
    write(root, 'repos/common/tests/r79_other_test.sql', 'begin null; end;\n')
    git('add', '-A', cwd=root); git('commit', '-qm', 'start', cwd=root)
    results = [
        case(root, 'a page only', {'repos/common/features/reference-data/pages/p00102-lookups.apx': 'y\n'},
             'repos/common/features/reference-data/tests/r90_lookup_test.sql', '1 102'),
        case(root, 'a package: its feature tests and the release tests that name it',
             {'repos/common/features/reference-data/db/package_bodies/xxfnd_lookup_pkg.pkb': 'y\n'},
             'repos/common/features/reference-data/tests/r90_lookup_test.sql repos/common/tests/r78_common_test.sql', '1'),
        case(root, 'a test file only', {'repos/common/tests/r79_other_test.sql': 'begin null; null; end;\n'},
             'repos/common/tests/r79_other_test.sql', '1'),
        case(root, 'the framework: everything', {'repos/common/db/framework/x.sql': 'y\n'}, 'ALL', 'ALL'),
        case(root, 'a KYC-only change: nothing of COMMON', {'repos/kyc/x.sql': 'y\n'}, 'NONE', '1'),
        case(root, 'a page under app/pages: that page (Q5)', {'repos/common/app/pages/p00100-administration.apx': 'y\n'},
             'NONE', '1 100'),
        case(root, 'an application shared component: everything', {'repos/common/app/shared-components/lov.apx': 'y\n'},
             'ALL', 'ALL'),
    ]
    out = subprocess.run([sys.executable, os.path.join(HERE, 'affected.py'), '--objects', 'XXFND_LOOKUP_PKG'], cwd=root,
                         capture_output=True, text=True, check=True).stdout.strip()
    want = 'db_tests=repos/common/features/reference-data/tests/r90_lookup_test.sql repos/common/tests/r78_common_test.sql'
    print(('PASS ' if out == want else 'FAIL ') + f'objects mode: {out}')
    results.append(out == want)

# ---- fingerprint.py and decide.py ----------------------------------------------------------------------------------
DECIDE = os.path.join(HERE, '..', 'db', 'decide.py')


def build(root, install, upgrade=None):
    """a built version: db/deploy/install + upgrade (upgrade = install unless given) and dist/app"""
    d = os.path.join(root, 'repos/common/db/deploy')
    shutil.rmtree(d, ignore_errors=True)
    for sub, files in (('install', install), ('upgrade', upgrade or install)):
        for f, t in files.items():
            write(root, f'repos/common/db/deploy/{sub}/{f}', t)
        write(root, f'repos/common/db/deploy/{sub}/run-all.sql', ''.join(f'@@{f}\n' for f in sorted(files)))
    write(root, 'repos/common/dist/app/application.apx', 'app\n')
    write(root, 'repos/common/dist/app/supporting-objects/install.sql', ''.join(sorted(install.values())))
    out = subprocess.run([sys.executable, os.path.join(HERE, 'fingerprint.py'), root], capture_output=True, text=True,
                         check=True).stdout
    fp = dict(l.split('=', 1) for l in out.split('\n') if '=' in l)
    fp['manifest'] = open(os.path.join(d, 'code-manifest.txt')).read()
    return fp


def record(fp, verified='FULL'):
    lines = [f'DEPLOYED {fp["fingerprint"]} {fp["db_fingerprint"]} {fp["struct_fingerprint"]} {fp["app_fingerprint"]} {verified} abc']
    lines += [f'CODE {l.split()[0]} {l.split()[1]}' for l in fp['manifest'].split('\n') if l.strip()]
    return '\n'.join(lines) + '\n'


def decide(root, rec, fp, start='', data_only='0'):
    open(os.path.join(root, 'rec.txt'), 'w').write(rec)
    open(os.path.join(root, 'repos/common/db/deploy/code-manifest.txt'), 'w').write(fp['manifest'])   # this version's
    env = dict(os.environ, FINGERPRINT=fp['fingerprint'], DB_FINGERPRINT=fp['db_fingerprint'],
               STRUCT_FINGERPRINT=fp['struct_fingerprint'], APP_FINGERPRINT=fp['app_fingerprint'],
               INSTALL_FINGERPRINT=fp['install_fingerprint'], START_FROM=start, DATA_ONLY=data_only)
    subprocess.run([sys.executable, DECIDE, os.path.join(root, 'rec.txt'),
                    os.path.join(root, 'repos/common/db/deploy/code-manifest.txt'), os.path.join(root, 'out')],
                   env=env, check=True, capture_output=True)
    r = lambda f: open(os.path.join(root, 'out', f)).read().split()
    return r('deploy')[0], r('patch-files'), r('changed-objects')


def check(name, got, want):
    ok = got == want
    print(('PASS ' if ok else 'FAIL ') + f'{name}: {got}' + ('' if ok else f' (expected {want})'))
    results.append(ok)


with tempfile.TemporaryDirectory() as root:
    v1 = {'0010-table-xxfnd_a.sql': 'create table a\n', '0020-package-spec-xxfnd_a_pkg.pks': 'spec 1\n',
          '0030-package-body-xxfnd_a_pkg.pkb': 'body 1\n', '0040-view-xxfnd_a_v.sql': 'view 1\n'}
    a = build(root, v1)
    renum = {'0010-table-xxfnd_a.sql': 'create table a\n', '0015-package-spec-xxfnd_b_pkg.pks': 'spec b\n',
             '0025-package-spec-xxfnd_a_pkg.pks': 'spec 1\n', '0035-package-body-xxfnd_a_pkg.pkb': 'body 1\n',
             '0045-view-xxfnd_a_v.sql': 'view 1\n'}
    b = build(root, renum)
    check('fingerprint: a new package renumbers the later files - same structure', b['struct_fingerprint'], a['struct_fingerprint'])
    check('decide: same version, fully verified -> reuse', decide(root, record(b), b)[0], 'reuse')
    check('decide: same version, quick check only -> patch (never reuse)', decide(root, record(b, 'PATCH'), b)[0], 'patch')
    check('decide: start from job 5 -> full', decide(root, record(b), b, '5')[0], 'full')
    fresh = record(b, 'DIRTY') + f'PASSED fresh {b["fingerprint"]}\n'
    check('decide: job 5 passed for this version, run did not finish -> upgrade', decide(root, fresh, b)[0], 'upgrade')
    check('decide: start from job 6, job 5 passed -> upgrade', decide(root, record(a) + f'PASSED fresh {b["fingerprint"]}\n', b, '6')[0], 'upgrade')
    check('decide: start from job 6, job 5 not passed -> rules (full)', decide(root, record(b, 'DIRTY'), b, '6')[0], 'full')
    check('decide: start from job 7 but not verified -> rules (full)', decide(root, record(b, 'DIRTY'), b, '7')[0], 'full')
    check('decide: job 5 passed for another version -> full', decide(root, record(b, 'DIRTY') + 'PASSED fresh other\n', b)[0], 'full')
    check('decide: last deploy did not finish -> full', decide(root, record(b, 'DIRTY'), b)[0], 'full')
    check('decide: nothing recorded -> full', decide(root, '', b)[0], 'full')
    c = build(root, dict(v1, **{'0030-package-body-xxfnd_a_pkg.pkb': 'body 2\n'}))
    check('fingerprint: a package body change keeps the structure', c['struct_fingerprint'], a['struct_fingerprint'])
    check('decide: a package body changed -> patch with that file and object',
          decide(root, record(a), c), ('patch', ['install/0030-package-body-xxfnd_a_pkg.pkb'], ['XXFND_A_PKG']))
    check('decide: a new package -> patch with its files', decide(root, record(a), b),
          ('patch', ['install/0015-package-spec-xxfnd_b_pkg.pks'], ['XXFND_B_PKG']))
    check('decide: a package removed -> full', decide(root, record(b), a)[0], 'full')
    d = build(root, dict(v1, **{'0010-table-xxfnd_a.sql': 'create table a (x number)\n'}))
    check('fingerprint: a table change changes the structure', d['struct_fingerprint'] != a['struct_fingerprint'], True)
    check('decide: a table changed -> full', decide(root, record(a), d)[0], 'full')
    e = build(root, v1, dict(v1, **{'0030-package-body-xxfnd_a_pkg.pkb': 'body other\n'}))
    check('fingerprint: install and upgrade copies differ - structure', e['struct_fingerprint'] != a['struct_fingerprint'], True)
    f = build(root, dict(v1, **{'0050-01-step-xxfnd_a-add-column.sql': 'exec add_column\n'}))
    data = os.path.join(root, 'repos/common/db/admin/test-data.json')
    write(root, 'repos/common/db/admin/test-data.json', '{"tables": []}\n'); g1 = build(root, v1)
    write(root, 'repos/common/db/admin/test-data.json', '{"tables": [], "no_data": {}}\n'); g2 = build(root, v1)
    os.remove(data)
    check('fingerprint: a test data change keeps the install fingerprint', g2['install_fingerprint'], g1['install_fingerprint'])
    check('fingerprint: a test data change changes the version fingerprint', g2['fingerprint'] != g1['fingerprint'], True)
    inst = record(g1, 'DIRTY') + f'PASSED install {g1["install_fingerprint"]}\n'
    check('decide: installed, data load failed, only the data changed -> data', decide(root, inst, g2)[0], 'data')
    check('decide: same, start from job 5 -> data (no redeploy)', decide(root, inst, g2, '5')[0], 'data')
    check('decide: installed, then the scripts changed -> full', decide(root, inst, f)[0], 'full')
    upg = record(g1, 'DIRTY') + f'PASSED fresh {g1["fingerprint"]}\nPASSED upgraded {g1["fingerprint"]}\n'
    check('decide: upgraded, job 6 stopped later -> upgraded (resume at 6.6)', decide(root, upg, g1)[0], 'upgraded')
    check('decide: upgraded, then the scripts changed -> not upgraded', decide(root, upg, f)[0] != 'upgraded', True)
    loaded = record(g1, 'DIRTY') + f'PASSED loaded {g1["fingerprint"]}\n'
    check('decide: installed with its data, job 5 stopped later -> loaded (resume at 5.3)', decide(root, loaded, g1)[0], 'loaded')
    check('decide: same, start from job 5 asked -> full', decide(root, loaded, g1, '5')[0], 'full')
    check('decide: loaded, then the test data changed -> not loaded', decide(root, loaded, g2)[0] != 'loaded', True)
    # I-078: resume at the failed step
    res = lambda: open(os.path.join(root, 'out', 'resume-at')).read().strip()
    note = lambda: open(os.path.join(root, 'out', 'start-note')).read()
    f1 = g1['fingerprint']
    decide(root, loaded, g1)
    check('resume: loaded, no step kept -> 5.3', res(), '5.3-online-validation')
    kept = loaded + f'PASSED step:5.3-online-validation {f1}\nPASSED step:5.4-dependency-check {f1}\n'
    decide(root, kept, g1)
    check('resume: 5.3 and 5.4 kept -> resumes at 5.5', res(), '5.5-record-fresh-install')
    decide(root, loaded + f'PASSED step:5.3-online-validation other\n', g1)
    check('resume: a step kept for another version does not count -> 5.3', res(), '5.3-online-validation')
    decide(root, kept, g1, '5.3')
    check('resume: start from step 5.3 asked -> 5.3 (earlier is always allowed)', res(), '5.3-online-validation')
    decide(root, loaded, g1, '5.5')
    check('resume: start from step 5.5 asked, 5.3 not kept -> 5.3 and a note', (res(), 'not possible' in note()), ('5.3-online-validation', True))
    check('resume: a step asked for, nothing to resume -> the usual decision', decide(root, record(g1, 'DIRTY'), g1, '5.5')[0], 'full')
    check('resume: ... and a note', 'cannot resume' in note(), True)
    check('decide: verified version, only the test data changed since -> retest', decide(root, record(g1), g2, data_only='1')[0], 'retest')
    check('decide: verified version, data changed, start from job 5 -> full', decide(root, record(g1), g2, '5', '1')[0], 'full')
    check('decide: verified version, more than the data changed -> not retest', decide(root, record(g1), g2)[0] != 'retest', True)
    check('decide: a numbered step added -> full', decide(root, record(a), f)[0], 'full')
# I-077: the application's own objects (db/app_objects.py); I-076: nothing lost without a backup schema
HERE_DB = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'db')
with tempfile.TemporaryDirectory() as t:
    os.makedirs(os.path.join(t, 'install')); os.makedirs(os.path.join(t, 'upgrade'))
    open(os.path.join(t, 'install', '0010-x.sql'), 'w').write(
        "create table if not exists xxfnd_a (id number);\n-- create table xxfnd_commented (id number)\n"
        "begin xxfnd_ddl_pkg.create_table('XXHR_B', q'~create table xxhr_b (id number)~'); end;\n/\n"
        "create or replace editionable package body xxfnd_p as end;\n/\ncreate or replace force view xxfnd_v as select 1 x from dual;\n"
        "begin dbms_scheduler.create_job(job_name => 'XXFND_JOB', job_type => 'PLSQL_BLOCK'); end;\n/\n")
    open(os.path.join(t, 'upgrade', '0010-y.sql'), 'w').write("begin xxfnd_ddl_pkg.rename_table('XXFND_OLD', 'XXFND_NEW'); end;\n/\n")
    out = subprocess.run([sys.executable, os.path.join(HERE_DB, 'app_objects.py'), t], capture_output=True, text=True).stdout.split('\n')
    check('app objects: tables, DDL strings, package bodies, forced views, jobs, renamed tables; comments left out',
          [l for l in out if l], ['JOB XXFND_JOB', 'PACKAGE XXFND_P', 'TABLE XXFND_A', 'TABLE XXFND_NEW', 'TABLE XXHR_B', 'VIEW XXFND_V'])
    def snap(name, lines):
        f = os.path.join(t, name); open(f, 'w').write(''.join('\t'.join(l) + '\n' for l in lines)); return f
    before = snap('b', [('T', 'A', '2'), ('R', 'A', '1', '10'), ('R', 'A', '2', '20'), ('T', 'GONE', '1')])
    cmp = lambda after: subprocess.run([sys.executable, os.path.join(HERE_DB, 'snapshot_compare.py'), before, after],
                                       capture_output=True, text=True)
    r = cmp(snap('a1', [('T', 'A', '3'), ('R', 'A', '1', '10'), ('R', 'A', '2', '21'), ('R', 'A', '3', '30')]))
    check('nothing lost: a changed row and a new row are fine, a removed table is INFO', (r.returncode, 'INFO changed' in r.stdout, 'INFO removed' in r.stdout), (0, True, True))
    r = cmp(snap('a2', [('T', 'A', '2'), ('R', 'A', '1', '10'), ('R', 'A', '3', '30')]))
    check('nothing lost: a row gone (same count) fails', (r.returncode, 'FAIL rows lost' in r.stdout), (1, True))
    ret = os.path.join(t, 'retired'); open(ret, 'w').write('A\t2\n')
    r = subprocess.run([sys.executable, os.path.join(HERE_DB, 'snapshot_compare.py'), before, snap('a4', [('T', 'A', '1'), ('R', 'A', '1', '10')]), ret], capture_output=True, text=True)
    check('nothing lost: a row listed as retired on purpose is INFO', (r.returncode, 'INFO retired' in r.stdout), (0, True))
    r = subprocess.run([sys.executable, os.path.join(HERE_DB, 'snapshot_compare.py'), before, snap('a5', [('T', 'A', '1'), ('R', 'A', '2', '20')]), ret], capture_output=True, text=True)
    check('nothing lost: a row not listed still fails when another is retired', (r.returncode, 'FAIL rows lost' in r.stdout), (1, True))
    r = cmp(snap('a3', [('T', 'A', '1'), ('R', 'A', '1', '10')]))
    check('nothing lost: fewer rows fails', (r.returncode, 'FAIL data lost' in r.stdout), (1, True))
sys.exit(0 if all(results) else 1)
