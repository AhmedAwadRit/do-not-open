"""How pictures are compressed.   python tools/textures.py fast    daily work: seconds instead of minutes, slightly blocky colours
                                   python tools/textures.py fine    before a build that people get to see: import takes long, best quality
"fine" leaves the relief and the roughness sheets as they are: finer ones look the same and would take 120 MB more of the graphics card.
Changes the .import files of all pictures (in the project given as second word, default game). Commit "fast" only, except in a release commit."""
import glob, sys
fine = {'fast': 'false', 'fine': 'true'}[sys.argv[1]]; root = sys.argv[2] if len(sys.argv) > 2 else 'game'; n = 0
for f in glob.glob(root + '/assets/**/*.import', recursive=True) + [root + '/project.godot']:
    if fine == 'true' and f.rsplit('.', 2)[0].endswith(('_orm', '_nrm')): continue
    s = open(f, encoding='utf8', newline='').read(); t = s.replace('compress/high_quality=' + ('false' if fine == 'true' else 'true'), 'compress/high_quality=' + fine).replace('"compress/high_quality": ' + ('false' if fine == 'true' else 'true'), '"compress/high_quality": ' + fine)
    if s != t: open(f, 'w', encoding='utf8', newline='').write(t); n += 1
print(n, 'files set to', sys.argv[1])
