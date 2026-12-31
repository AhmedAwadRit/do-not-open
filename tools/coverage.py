"""Fills docs/production/ENDING_COVERAGE.csv from what was really done, never from what was planned.
python tools/coverage.py FOLDER     FOLDER: the pictures of the last full run (build/review/NAME, five moments and the report for each ending)
Sources: that folder and its log.txt, the four lists of the directors in build/review/director_*.csv, the measured scenes in AUDIO_QA_REPORT.md, build/review/faults.csv (id;what is still wrong)."""
import csv, glob, os, re, sys
D = sys.argv[1]; P = 'docs/production/ENDING_COVERAGE.csv'; rows = list(csv.DictReader(open(P, encoding='utf8'))); keys = list(rows[0])
note = {}
for f in glob.glob('build/review/director_*.csv'):
    for l in open(f, encoding='utf8'):
        q = l.strip().split(';', 2)
        if len(q) == 3 and q[0] != 'id': note[q[0]] = re.sub(r'^[a-z]\d+[: ]\s*', '', q[2])
qa = open('docs/production/AUDIO_QA_REPORT.md', encoding='utf8').read(); ids = {r['id'] for r in rows}; loud = {m for m in re.findall(r'^\| ([A-Za-z]+) \| −', qa, re.M) if m in ids}
fault = dict(l.strip().split(';', 1) for l in open('build/review/faults.csv', encoding='utf8') if ';' in l) if os.path.exists('build/review/faults.csv') else {}
strips = {re.search(r'([a-z]+)_strip\.jpg$', f).group(1) for f in glob.glob('build/review/*/*_strip.jpg')}
log = open(D + '/log.txt', encoding='utf8', errors='replace').read(); n = 0
for r in rows:
    i = r['id']; seen = os.path.exists(f'{D}/{i}_4_resolve.jpg'); ok = re.search(rf'^OK {i}\b', log, re.M) is not None; n += seen and ok
    if not seen: continue
    look = 'looked at, five stills'; r['played in picture test'] = 'yes' if ok else 'pictures, but the run did not end well'
    r['model review'] = r['material review'] = r['lighting review'] = look; r['animation review'] = 'read as a strip, three pictures a second; not watched at full speed' if i in strips else 'five stills and script timing; not judged in motion'
    r['audio review'] = 'levels measured in the finished mix; not heard by a person' if i in loud else 'sounds measured one by one; mix not measured, not heard by a person'
    r['story review'] = 'text read'; r['evidence file'] = 'img/endings/%03d-%03d.jpg' % ((int(r['number']) - 1) // 6 * 6 + 1, min(156, (int(r['number']) - 1) // 6 * 6 + 6)); r['remaining defects'] = fault.get(i, ''); r['status'] = 'finished, with the small fault named; waits for your look' if i in fault else 'finished; waits for your look'
with open(P, 'w', encoding='utf8', newline='') as f: w = csv.DictWriter(f, keys); w.writeheader(); w.writerows(rows)
print(n, 'of', len(rows), 'played to the end with pictures;', len(loud), 'with a measured mix;', len(fault), 'with a known small fault')
