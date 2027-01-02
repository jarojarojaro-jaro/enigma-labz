"""draft-head.py URL MODEL.gguf BACKUP.bin: replaces the draft head (block 40) of MODEL with the one in the GGUF at URL, which must have the same
types and sizes. Only those bytes are downloaded. The old ones go to BACKUP.bin, their places to BACKUP.bin.json."""
import json,math,struct,sys,urllib.request as u
def head(rd):
    b=rd(0,8);assert b[:4]==b'GGUF'
    p=[0]; buf=[b'']; 
    def need(n):
        while len(buf[0])<p[0]+n: buf[0]+=rd(len(buf[0]),8<<20)
    def R(f):
        n=struct.calcsize(f); need(n); v=struct.unpack_from('<'+f,buf[0],p[0]); p[0]+=n; return v[0] if len(v)==1 else v
    def S(): n=R('Q'); need(n); s=buf[0][p[0]:p[0]+n]; p[0]+=n; return s.decode('utf8','replace')
    T={0:'B',1:'b',2:'H',3:'h',4:'I',5:'i',6:'f',7:'?',10:'Q',11:'q',12:'d'}
    def V(t):
        if t==8: return S()
        if t==9:
            et=R('I'); n=R('Q')
            if et==8: return [S() for _ in range(n)]
            z=struct.calcsize(T[et]); need(z*n); p[0]+=z*n; return None
        return R(T[t])
    R('I');R('I'); nt=R('Q'); nk=R('Q'); kv={}
    for _ in range(nk): k=S(); kv[k]=V(R('I'))
    ts={}
    for _ in range(nt):
        n=S(); d=[R('Q') for _ in range(R('I'))]; ty=R('I'); o=R('Q'); ts[n]=(d,ty,o)
    al=kv.get('general.alignment',32); base=(p[0]+al-1)//al*al
    return kv,ts,base
def loc(f):
    h=open(f,'rb')
    def rd(o,n): h.seek(o); return h.read(n)
    return rd
def web(url):
    def rd(o,n): return u.urlopen(u.Request(url,headers={'Range':f'bytes={o}-{o+n-1}','User-Agent':'x'}),timeout=60).read()
    return rd
url,ven,bak=sys.argv[1:4]; w=web(url); kn,tn,bn=head(w); kv,tv,bv=head(loc(ven)); ns=sorted(n for n in tv if n.startswith('blk.40.'))
bad=[(n,tv[n][:2],tn.get(n,(0,0))[:2]) for n in ns if n not in tn or tv[n][:2]!=tn[n][:2]]; print('tensors',len(ns),'different',bad)
if bad: sys.exit(1)
B={0:(1,4),1:(1,2),8:(32,34),12:(256,144),13:(256,176),14:(256,210),30:(1,2)}
size=lambda t:math.prod(t[0])//B[t[1]][0]*B[t[1]][1]
new={n:w(bn+tn[n][2],size(tn[n])) for n in ns}; assert all(len(new[n])==size(tv[n]) for n in ns)
h=open(ven,'r+b'); o=open(bak,'xb'); tot=0; idx=[]
for n in ns:
    h.seek(bv+tv[n][2]); old=h.read(size(tv[n])); idx.append((n,bv+tv[n][2],len(old))); o.write(old)
o.close(); json.dump(idx,open(bak+'.json','w'))
for n in ns: h.seek(bv+tv[n][2]); h.write(new[n]); tot+=len(new[n])
h.close(); print('draft head replaced:',round(tot/1e6),'MB')
