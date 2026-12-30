#!/usr/bin/env python3
"""Training material of the COMMON features from the pipeline's browser test (repos/common/deployment/ui/smoke_ui.py).

training_material.py <screens dir> <out dir> [feature ...]
  <screens dir>  ui/TCOM_ADMIN/screens of the report-8-browser artifact of a full run started with "record video"
                 (one picture per page, named like the page file: p00047-attachments.png)
  <out dir>      receives <feature>/<feature>.mp4 (title card, one captioned scene per page, end card) - a GitHub Release
                 asset, never git - and writes docs/components/<feature>/{user-guide,training-manual,setup-manual,narration,
                 video}.md and subtitles.vtt (git).
Texts come from the pages' own help text, the feature README and requirements; nothing is invented. A page that is opened by
another page (a dialog, a record page) is shown as the smoke test saw it, without data, and the caption says so.
Needs: pip install pillow imageio-ffmpeg.
"""
import glob, os, re, subprocess, sys, textwrap
from PIL import Image, ImageDraw, ImageFont
import imageio_ffmpeg

HERE = os.path.dirname(os.path.abspath(__file__))
COMMON = os.path.abspath(os.path.join(HERE, '..'))
SHOTS, OUT = sys.argv[1], sys.argv[2]
ONLY = sys.argv[3:]
W, H = 1440, 900
FONT = '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
FONT_B = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
FF = imageio_ffmpeg.get_ffmpeg_exe()
TITLE_S, SCENE_S, END_S = 4, 8, 7


def read(p):
    return open(p, encoding='utf-8').read() if os.path.exists(p) else ''


def sentences(t, n):
    t = re.sub(r'\s+', ' ', t).strip()
    parts = re.split(r'(?<=[.!?])\s+', t)
    return ' '.join(parts[:n])


def section(readme, name):
    m = re.search(r'^## ' + re.escape(name) + r'[^\n]*\n(.*?)(?=^## |\Z)', readme, re.S | re.M)
    return m.group(1).strip() if m else ''


def page_info(path):
    s = read(path)
    num = int(re.search(r'p(\d+)-', os.path.basename(path)).group(1))
    title = re.search(r'^    title: (.*)$', s, re.M)
    name = re.search(r'^page \d+ \(\n    name: (.*)$', s, re.M)
    m = re.search(r'^    help \{\n        helpText:\n            ```\n(.*?)\n            ```', s, re.S | re.M) \
        or re.search(r'^    help \{\n        helpText: (.*)$', s, re.M)
    help_ = re.sub(r'\s+', ' ', m.group(1)).strip() if m else ''
    dialog = 'pageMode: modalDialog' in s
    needs_record = bool(re.search(r'pageItem P%d_(ENTITY_NAME|PK1_VALUE)\b' % num, s))
    public = 'authorizationScheme: @public' in s or num == 50
    return dict(num=num, title=((name if (title and '&' in title.group(1) and name) else (title or name)).group(1).strip()) if (title or name) else f'Page {num}', help=help_,
                dialog=dialog, record=needs_record, public=public, file=os.path.basename(path)[:-4])


def is_error_screen(png):
    """the browser's "Bad Request" / error card of the web server (a dialog opened without its parent page): the card is white
    with a red logo in the middle of a grey page and no application header"""
    im = Image.open(png).convert('RGB').resize((W, H))
    top = im.crop((0, 0, W, 60)).resize((1, 1)).getpixel((0, 0))        # the application header is darker than the error page
    logo = im.crop((690, 300, 750, 390)).getcolors(10000) or []
    red = sum(n for n, c in logo if c[0] > 170 and c[1] < 90 and c[2] < 80)
    return red > 300 and top[0] > 225


def fit(text, limit=250):
    """whole sentences that fit the caption (never cut in the middle of a sentence)"""
    t = re.sub(r'\s+', ' ', text).strip()
    out = ''
    for part in re.split(r'(?<=[.!?])\s+', t):
        if len((out + ' ' + part).strip()) > limit:
            break
        out = (out + ' ' + part).strip()
    return out or ((t[:limit].rsplit(' ', 1)[0] + '...') if t else '')


def wrap_draw(d, text, font, x, y, width, fill, line_h):
    for line in textwrap.wrap(text, width=width):
        d.text((x, y), line, font=font, fill=fill); y += line_h
    return y


def card(title, lines, path, accent=(0, 99, 140)):
    im = Image.new('RGB', (W, H), (250, 249, 248)); d = ImageDraw.Draw(im)
    d.rectangle([0, 0, W, 14], fill=accent)
    y = 250
    y = wrap_draw(d, title, ImageFont.truetype(FONT_B, 64), 90, y, 36, (30, 30, 30), 80) + 30
    for l in lines:
        y = wrap_draw(d, l, ImageFont.truetype(FONT, 30), 90, y, 78, (70, 70, 70), 42) + 12
    im.save(path)


def scene(png, caption, path):
    im = Image.open(png).convert('RGB').resize((W, H)); d = ImageDraw.Draw(im, 'RGBA')
    f = ImageFont.truetype(FONT, 26); lines = textwrap.wrap(caption, width=96)[:3]
    h = 30 + 36 * len(lines)
    d.rectangle([0, H - h, W, H], fill=(20, 40, 55, 235))
    y = H - h + 15
    for l in lines:
        d.text((40, y), l, font=f, fill=(255, 255, 255)); y += 36
    im.save(path)


def vtt_time(s):
    return '%02d:%02d:%02d.000' % (s // 3600, s % 3600 // 60, s % 60)


# pages of the application itself (app/pages) that belong to a feature's material
EXTRA_PAGES = {'applications': ['app/pages/p00100-administration.apx']}


def feature_data(f):
    readme = read(f'{COMMON}/features/{f}/README.md')
    purpose = section(readme, 'Purpose'); usage = section(readme, 'Usage'); benefit = section(readme, 'Benefit')
    paths = glob.glob(f'{COMMON}/features/{f}/pages/*.apx') + [f'{COMMON}/{p}' for p in EXTRA_PAGES.get(f, [])]
    pages = [page_info(p) for p in sorted(paths, key=lambda p: os.path.basename(p))]
    return readme, purpose, usage, benefit, pages


def make(f):
    readme, purpose, usage, benefit, pages = feature_data(f)
    title = re.match(r'# (.*)', readme).group(1)
    work = f'{OUT}/{f}/frames'; os.makedirs(work, exist_ok=True)
    scenes = []   # (png, seconds, caption, spoken)
    skipped = []
    card(title, [purpose, benefit], f'{work}/00.png')
    scenes.append((f'{work}/00.png', TITLE_S, title, f'{title}. {purpose} {benefit}'))
    for i, p in enumerate(pages, 1):
        shot = f'{SHOTS}/{p["file"]}.png'
        if not os.path.exists(shot):
            continue
        if p['record'] or p['public'] or is_error_screen(shot):
            skipped.append(p)       # opened by another page or with a link: the smoke test sees an error or an empty page
            continue
        note = ''
        body = fit(p['help']) or sentences(purpose, 1)
        cap = f'Page {p["num"]} - {p["title"]}: {body}{note}'
        out = f'{work}/{i:02d}.png'; scene(shot, cap, out)
        scenes.append((out, SCENE_S, cap, f'Page {p["num"]}, {p["title"]}. {body}{note}'))
    guide = read(f'{COMMON}/docs/components/{f}/app-guide.md')
    first = [l.lstrip('#- ').strip() for l in guide.split('\n') if l.startswith('## ')][:4]
    card('How another application uses it', first + ['Step by step: docs/components/%s/app-guide.md' % f], f'{work}/99.png', (90, 120, 60))
    scenes.append((f'{work}/99.png', END_S, 'How another application uses it',
                   'How another application uses it. ' + '. '.join(first) + '.'))
    # video: one still per scene
    lst = f'{work}/list.txt'
    with open(lst, 'w') as fh:
        for png, sec, *_ in scenes:
            fh.write(f"file '{png}'\nduration {sec}\n")
        fh.write(f"file '{scenes[-1][0]}'\n")
    mp4 = f'{OUT}/{f}/{f}.mp4'
    subprocess.run([FF, '-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', lst, '-vf', 'fps=10,format=yuv420p',
                    '-c:v', 'libx264', '-crf', '30', '-preset', 'veryfast', mp4], check=True)
    total = sum(s[1] for s in scenes)
    # documents
    docs = f'{COMMON}/docs/components/{f}'
    t = 0; vtt = ['WEBVTT', '']; nar = [f'# {title} - narration (voice-over script)', '',
         f'Video: `{f}.mp4`, {total // 60} min {total % 60} s. One scene per page; the time is where the scene starts.', '']
    for k, (png, sec, cap, spoken) in enumerate(scenes):
        vtt += [f'{vtt_time(t)} --> {vtt_time(t + sec)}', cap, '']
        nar += [f'**{t // 60:02d}:{t % 60:02d}** {spoken}', '']
        t += sec
    open(f'{docs}/subtitles.vtt', 'w').write('\n'.join(vtt))
    open(f'{docs}/narration.md', 'w').write('\n'.join(nar))
    open(f'{docs}/video.md', 'w').write(
        f'# {title} - video\n\nVideo: `{f}.mp4` ({total // 60} min {total % 60} s), the asset `common-{f}-training.mp4` of the GitHub Release `training-videos` (made by the pipeline, step 9.1b; never kept in git). '
        f'Made from the pictures of the pipeline\'s browser test (job 8) of the release, one scene per page it can open, with the captions of '
        f'`subtitles.vtt` and the script of `narration.md`.\n\nScenes: ' + ', '.join(f'{p["num"]} {p["title"]}' for p in pages) +
        '.\n' + (('\nNot in the video: ' + ', '.join(f'{p["num"]} {p["title"]}' for p in skipped) + ' - pages another page opens, record pages and public pages. '
        'The browser test cannot open them with data; they are in the user guide. A recording on a database with sample data '
        '(`tools/record_user_guide.py`) adds them.\n') if skipped else ''))
    # user guide
    ug = [f'# {title} - user guide', '', f'**What it is for.** {purpose}', '', f'**Who uses it and how.** {usage}', '', f'**Benefit.** {benefit}', '',
          '## Before you start', '', section(readme, 'Roles and privileges') or 'Ask your administrator for access.', '', '## Step by step', '']
    for p in pages:
        ug += [f'### {p["title"]} (page {p["num"]})', '',
               p['help'] or 'See the feature purpose above.',
               *(['', '*This page is opened from another page (a dialog); it is not opened from the menu.*'] if p['dialog'] else []),
               *(['', '*This page is opened for a record from the application that owns the record.*'] if p['record'] and not p['dialog'] else []),
               *(['', '*This page is for an outside person and needs the one-time link from the e-mail.*'] if p['public'] else []), '']
    ug += ['## More', '', f'Video and subtitles: `video.md`, `subtitles.vtt`. For developers of another application: `app-guide.md`.', '']
    open(f'{docs}/user-guide.md', 'w').write('\n'.join(ug))
    # training manual
    tm = [f'# {title} - training manual', '', '## Goal', '', purpose, '', '## Before the course', '',
          '- A user with the privileges of this feature (see the user guide) and, for record pages, a record of an application that uses it.',
          '- About 5 minutes per page.', '', '## Exercises', '']
    for n, p in enumerate(pages, 1):
        first = sentences(p['help'], 1) or sentences(purpose, 1)
        tm += [f'{n}. Open **{p["title"]}** (page {p["num"]}). {first} Say in your own words what the page is for, and what you can do on it.']
    tm += ['', '## Check yourself', '',
           f'1. What is {title} for? (Answer: {sentences(purpose, 1)})',
           f'2. Who may use it? (Answer: see the privileges in the user guide; the data you see is limited by your role.)',
           f'3. How does another application start to use it? (Answer: see `app-guide.md`.)', '']
    open(f'{docs}/training-manual.md', 'w').write('\n'.join(tm))
    # setup manual
    sm = [f'# {title} - setup manual', '', '## Installation requirements', '', section(readme, 'Installation requirements'), '',
          '## Roles and privileges', '', section(readme, 'Roles and privileges'), '', '## Pages', '',
          *[f'- {p["num"]} {p["title"]}' for p in pages], '', '## Database objects', '', section(readme, 'Database objects') or '-', '',
          *(['## Setup', '', section(readme, 'Setup'), ''] if section(readme, 'Setup') else []),
          '## Connecting an application', '', f'See `app-guide.md` (what to register and how to link to the pages).', '']
    open(f'{docs}/setup-manual.md', 'w').write('\n'.join(sm))
    print(f, len(scenes), 'scenes', total, 's', os.path.getsize(mp4) // 1024, 'KB')


for f in sorted(os.listdir(f'{COMMON}/features')):
    if not ONLY or f in ONLY:
        make(f)
