"""python tools/join.py patchfile "message"
Changes lines in shared files and commits only those lines: the same replacements go into the file in the folder (with everybody's open work in it) and into the last commit's version.
The patch file calls  patch('game/view/room.gd', [(old, new), ...]);  every old text must stand there exactly once in both."""
import subprocess, sys, os
def git(*a, inp=None, env=None): return subprocess.run(['git', *a], input=inp, capture_output=True, check=True, env=env).stdout
blobs = []; writes = []
def patch(name, reps):
    for src in ('folder', 'commit'):
        s = open(name, encoding='utf8', newline='').read() if src == 'folder' else git('show', 'HEAD:' + name).decode('utf8')
        nl = '\r\n' if '\r\n' in s else '\n'; s = s.replace('\r\n', '\n')
        for a, b in reps:
            if s.count(a) != 1: sys.exit('%s (%s): %d times: %s' % (name, src, s.count(a), a[:90]))
            s = s.replace(a, b)
        s = s.replace('\n', nl)
        if src == 'folder': writes.append((name, s))
        else: blobs.append((name, git('hash-object', '-w', '--stdin', inp=s.encode('utf8')).decode().strip()))
exec(open(sys.argv[1], encoding='utf8').read())
idx = os.path.abspath('build/join.index'); env = dict(os.environ, GIT_INDEX_FILE=idx); old = git('rev-parse', 'HEAD').decode().strip()
git('read-tree', 'HEAD', env=env)
for n, h in blobs: git('update-index', '--cacheinfo', '100644,%s,%s' % (h, n), env=env)
tree = git('write-tree', env=env).decode().strip(); os.remove(idx)
new = git('commit-tree', tree, '-p', old, inp=(sys.argv[2] + '\n\nCo-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>\n').encode('utf8')).decode().strip()
git('update-ref', 'refs/heads/' + git('symbolic-ref', '--short', 'HEAD').decode().strip(), new, old); git('read-tree', '--reset', 'HEAD')
for n, s in writes: open(n, 'w', encoding='utf8', newline='').write(s)
print(git('show', '--stat', '--format=%h %s', 'HEAD').decode())
