# python tools/packlist.py GAME.exe|GAME.pck|GAME.zip   Which shaders are in the finished game? One line for each file: kind, group, shader, how many variants it has and how many of those are empty. An empty one makes the game build the whole file itself.
import sys,struct,zipfile,io,collections
p=sys.argv[1]; f=open(p,'rb')
if p.endswith('.zip'):
    z=zipfile.ZipFile(p); n=[x for x in z.namelist() if x.endswith('.pck') or x.endswith('.exe')][0]; f=io.BytesIO(z.read(n))
start=0
if f.read(4)!=b'GDPC': f.seek(-12,2); size,magic=struct.unpack('<Q4s',f.read(12)); assert magic==b'GDPC'; f.seek(-12-size,2); start=f.tell(); assert f.read(4)==b'GDPC'
ver,a,b,c,flags,base=struct.unpack('<IIIIIQ',f.read(28)); base+=start if flags&2 else 0
if ver>=3: f.seek(start+struct.unpack('<Q',f.read(8))[0])
else: f.read(64)
kinds=collections.Counter(); empty=0; L=[]
for _ in range(struct.unpack('<I',f.read(4))[0]):
    n=struct.unpack('<I',f.read(4))[0]; name=f.read(n).rstrip(b'\0').decode(); off,size=struct.unpack('<QQ',f.read(16)); f.read(20)
    if 'shader_cache/' in name: L.append((name.split('shader_cache/')[1],off+base,size))
for name,off,size in sorted(L):
    f.seek(off); d=f.read(size); k,g,h=name.split('/'); v,n=struct.unpack('<II',d[4:12]); o=12; s=[]
    for _ in range(n): q=struct.unpack('<I',d[o:o+4])[0]; s.append(q); o+=4+q
    e=s.count(0); empty+=e>0; kinds[k+' '+g[:12]]+=1; print(k,g[:12],h[:12],n,'variants',e,'empty',[i for i,q in enumerate(s) if q==0] if e else '')
print('##',len(L),'files,',empty,'with empty variants'); [print('##',k,v) for k,v in sorted(kinds.items()) if 'Scene' in k or 'Fog' in k or 'Canvas' in k or 'Motion' in k]
