"""Two minutes from each of eighteen LibriVox readers (public domain).  python art/audio/fetch_voices.py  ->  art/source/audio/voices/<reader>.mp3
The game never uses a word of it: voices.py cuts it into syllables and puts them together in an order nobody said."""
import json, os, time, urllib.request, hashlib
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'source', 'audio'); os.makedirs(OUT + '/voices', exist_ok=True)
A, B = 'snf085_2109_librivox', 'nonfiction062_1901_librivox'
W = dict(bbs=(A, 'snf085_acrossafrica_carpenter_bbs'), dg=(A, 'snf085_borgias_buckley_dg'), sa=(A, 'snf085_boyhood_burroughs_sa'), vm=(A, 'snf085_brownesfolly_hawthorne_vm'), pn81=(A, 'snf085_cracow_encbritannica_pn81'), cc=(A, 'snf085_cynocephali_photius_cc'), ge=(A, 'snf085_edgarallanpoe1_whr_ge'), pt=(A, 'snf085_familiarpreface_conrad_pt'), mtf=(A, 'snf085_helmholtz_helmholtz_mtf'), mh=(A, 'snf085_literature_cobb_mh'), ava=(A, 'snf085_japanning_encbritannica_ava'), jrh=(A, 'snf085_recipes_usarmy_jrh'),
         wc=(B, 'snf062_didbetsyross_hanford_wc'), lg=(B, 'snf062_effectualcalling_spurgeon_lg'), cm=(B, 'snf062_folliesoflegislatures_pomeroy_cm'), km=(B, 'snf062_nicolateslatheman_gernsback_km'), unk=(B, 'snf062_onheightseawaves_unk'), sw=(B, 'snf062_traditiontalent_eliot_sw'))
rec = OUT + '/voices.json'; src = json.load(open(rec)) if os.path.exists(rec) else {}
for r, (item, f) in W.items():
    p = f'{OUT}/voices/{r}.mp3'
    if os.path.exists(p) and r in src: continue
    q = urllib.request.Request(f'https://archive.org/download/{item}/{f}_128kb.mp3', headers={'User-Agent': 'asset-fetch/1.0 (generic script)', 'Range': 'bytes=800000-2720000'})
    b = urllib.request.urlopen(q, timeout=120).read(); open(p, 'wb').write(b)
    src[r] = dict(file=f'voices/{r}.mp3', page='https://archive.org/details/' + item, licence='Public domain (Public Domain Mark 1.0)', by='LibriVox volunteer "%s"' % r, part=f + ', bytes 800000 to 2720000', sha1=hashlib.sha1(b).hexdigest()); json.dump(src, open(rec, 'w'), indent=1); print(r, len(b) // 1024, 'KB', flush=True); time.sleep(4)
