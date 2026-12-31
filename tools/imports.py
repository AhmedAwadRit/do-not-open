"""python tools/imports.py pull|push PROJECT   A common store of finished imports (build/imports), so that ten copies of the project compress each picture once and not ten times.
Kept by content: NAME-HASHOFPATH / md5 of the source. pull fetches what fits the sources of this project; push keeps what is complete (checked with Godot's own checksum)."""
import glob, hashlib, json, os, re, shutil, sys, time
what, root = sys.argv[1], sys.argv[2].rstrip('/\\'); store = 'build/imports'; os.makedirs(store, exist_ok=True); imp = root + '/.godot/imported'; t0 = time.time(); n = [0, 0, 0]
memo_file = store + '/sums_' + re.sub(r'\W+', '_', root) + '.json'
try: memo = json.load(open(memo_file))
except Exception: memo = {}
def md5(p):
    s = os.stat(p); k = '%s|%d|%d' % (p, s.st_mtime_ns, s.st_size)
    if k not in memo: memo[k] = hashlib.md5(open(p, 'rb').read()).hexdigest()
    used[k] = memo[k]; return memo[k]
used = {}
def fields(p):
    s = open(p, encoding='utf8', errors='ignore').read(); return dict(re.findall(r'^(\w+)="([^"]*)"', s, re.M)), re.findall(r'^dest_files=\[(.*)\]', s, re.M)
def style(s): # the settings of the import count too
    i = s.find('[params]'); return hashlib.md5(s[i:].replace('\r', '').encode()).hexdigest()[:8]
for f in glob.glob(root + '/**/*.import', recursive=True):
    src = f[:-7]
    if not os.path.isfile(src): continue
    try:
        _, dest = fields(f)
        if not dest or not dest[0].strip(): continue
        names = [os.path.basename(x) for x in re.findall(r'"([^"]+)"', dest[0])]; key = re.match(r'.*-[0-9a-f]{32}', names[0]).group(0); m = imp + '/' + key + '.md5'; sm = md5(src)
        have = os.path.isfile(m) and fields(m)[0].get('source_md5') == sm and all(os.path.isfile(imp + '/' + x) for x in names)
        box = '%s/%s/%s-%s' % (store, key, sm, style(open(f, encoding='utf8').read()))
        # Godot does not see that only a setting has changed: then the finished file is the same as the one with the other settings. Such a file is old: fetch the right one or have it made again, and never store it.
        mine = fields(m)[0].get('dest_md5') if have else ''; right = fields(box + '/' + key + '.md5')[0].get('dest_md5') if os.path.isfile(box + '/ok') else ''
        old = have and not right and any(fields(x)[0].get('dest_md5') == mine for x in glob.glob('%s/%s/%s-*/%s.md5' % (store, key, sm, key)))
        if what == 'pull' and old and src.endswith('.glb'): os.remove(m); have = False
        if what == 'pull' and (not have or (right and right != mine and src.endswith('.glb'))) and right:
            os.makedirs(imp, exist_ok=True)
            for x in names + [key + '.md5']: shutil.copyfile(box + '/' + x, imp + '/' + x)
            n[0] += 1
        elif what == 'push' and have and not old and not os.path.isfile(box + '/ok'):
            h = hashlib.md5()
            for x in names: h.update(open(imp + '/' + x, 'rb').read())
            if h.hexdigest() != fields(m)[0].get('dest_md5'): n[2] += 1; continue
            os.makedirs(box, exist_ok=True)
            for x in names + [key + '.md5']: shutil.copyfile(imp + '/' + x, box + '/' + x)
            open(box + '/ok', 'w').close(); n[1] += 1
        elif not have: n[2] += 1
    except Exception as e: print('  ', os.path.basename(f), e)
json.dump(used, open(memo_file, 'w'))
print('imports %s %s: %d fetched, %d stored, %d open, %.0f s' % (what, root, *n, time.time() - t0))
