# python tools/mac/compare.py MAC WINDOWS   Two folders with the pictures of game/tests/endings.gd (try.sh with ALL=1 makes the Mac's, tools/shaders.sh the others).
# Names every picture that has many more burnt-white or dead-black points on the Mac: that is what broken numbers on a graphics card look like.
import sys,os,glob
from PIL import Image
def points(f):
    h=Image.open(f).convert('RGB').resize((480,270)); w=b=0
    d=h.tobytes()
    for i in range(0,len(d),3): w+=min(d[i:i+3])>240; b+=sum(d[i:i+3])<4
    return w,b
mac,win=sys.argv[1:3]; n=bad=0
for f in sorted(glob.glob(mac+'/*.jpg')+glob.glob(mac+'/*.png')):
    k=os.path.splitext(os.path.basename(f))[0]; o=next((win+'/'+k+e for e in ('.png','.jpg') if os.path.exists(win+'/'+k+e)),None)
    if not o: continue
    a,c=points(f),points(o); n+=1
    if a[0]-c[0]>100+0.3*a[0] or a[1]-c[1]>2500+0.3*a[1]: bad+=1; print(f'{k}: white {a[0]} on the Mac, {c[0]} on Windows; black {a[1]}, {c[1]}')
print(n,'pictures compared,',bad,'to look at')
