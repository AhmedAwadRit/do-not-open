"""python tools/announce.py RELEASE.json [--show]     Posts a release with its patch notes to the Discord webhook in the variable WEBHOOK.
RELEASE.json comes from `gh release view [TAG] --json tagName,url,assets`. The notes are the version's part of CHANGELOG.md. --show prints the post and sends nothing.
release.yml does this after every release, and for the newest one when a commit on main says [announce]. The address is a secret: it is never printed."""
import json, os, re, sys, time, urllib.error, urllib.parse, urllib.request
ROOM, ALL = 4000, 5600 # Discord takes 4096 letters in one box and 6000 in one post

def notes(version):
    s = open(os.path.join(os.path.dirname(__file__), '..', 'CHANGELOG.md'), encoding='utf8').read().replace('\r\n', '\n')
    m = re.search(r'^## ' + re.escape(version) + r'[^\n]*\n(.*?)(?=^## |\Z)', s, re.M | re.S)
    if not m or not m[1].strip(): sys.exit(f'CHANGELOG.md says nothing about {version}')
    return m[1].strip()

def boxes(text): # whole lines only
    out = ['']
    for l in text.split('\n'):
        if len(out[-1]) + len(l) + 1 > ROOM: out.append('')
        out[-1] += l + '\n'
    return [b.strip() for b in out if b.strip()]

def posts(r):
    v = r['tagName'].lstrip('v'); names = {'DoNotOpen-Windows.zip': 'Windows', 'DoNotOpen-Mac.zip': 'Mac'}
    get = ' · '.join(f"[{names[a['name']]}]({a['url']}) ({a['size'] / 1e6:.0f} MB)" for a in sorted(r['assets'], key=lambda a: a['name'], reverse=True) if a['name'] in names)
    if not get: sys.exit('this release has no downloads')
    e = [{'color': 0xBE211B, 'description': b} for b in boxes(notes(v))]
    e[0] |= {'title': f'Do Not Open {v}', 'url': r['url']}
    e[-1]['fields'] = [{'name': 'Download', 'value': get}, {'name': 'The first start', 'value': f"Windows and macOS both ask whether you are sure. [What to click]({r['url']})"}]
    e[-1]['image'] = {'url': 'https://ahmedawadrit.github.io/do-not-open/img/room.jpg'}
    out = [[]]
    for b in e:
        if out[-1] and sum(len(json.dumps(x, ensure_ascii=False)) for x in out[-1] + [b]) > ALL: out.append([])
        out[-1].append(b)
    return [{'embeds': x, 'allowed_mentions': {'parse': []}} for x in out]

def send(hook, post):
    q = urllib.request.Request(hook + '?wait=true', json.dumps(post).encode(), {'Content-Type': 'application/json', 'User-Agent': 'DiscordBot (release-notes, 1.0)'})
    for _ in range(4):
        try: return json.load(urllib.request.urlopen(q, timeout=30))['id']
        except urllib.error.HTTPError as x:
            said = x.read().decode('utf8', 'replace')[:400]
            if x.code != 429: sys.exit(f'Discord said {x.code}: {said}')
            time.sleep(min(30, float(json.loads(said).get('retry_after', 5)) + 1))
        except urllib.error.URLError as x: sys.exit(f'Discord was not reached: {type(x.reason).__name__}')
    sys.exit('Discord wanted us to wait too long')

if __name__ == '__main__':
    p = posts(json.load(open(sys.argv[1], encoding='utf8')))
    if '--show' in sys.argv: sys.stdout.reconfigure(encoding='utf8'); print(json.dumps(p, indent=1, ensure_ascii=False)); sys.exit()
    hook = os.environ.get('WEBHOOK', '').strip().split('?')[0]; u = urllib.parse.urlsplit(hook)
    if not hook: sys.exit('the secret DO_NOT_OPEN is empty or missing')
    if u.scheme != 'https' or not re.fullmatch(r'((ptb|canary)\.)?discord(app)?\.com', u.netloc) or not u.path.startswith('/api/'): sys.exit('the secret DO_NOT_OPEN is not the address of a Discord webhook')
    for x in p: print('posted, message', send(hook, x))
