#!/usr/bin/env python3
"""Une trechos de legenda em FRASES (para o Claude traduzir e a voz ler com entonação natural).
  frases.py prep  en.srt frases.tsv     -> TSV: id<TAB>inicio_s<TAB>fim_s<TAB>texto_en
  frases.py build frases.tsv pt.tsv out.srt  -> pt.tsv: id<TAB>texto_pt ; gera SRT com os tempos das frases
Tempos de cada palavra são interpolados dentro do trecho original; frases longas são quebradas em pausas/virgulas.
"""
import re, sys

def ts(t):
    h=int(t//3600); m=int(t%3600//60); s=t%60
    return f"{h:02d}:{m:02d}:{int(s):02d},{int(round((s-int(s))*1000)):03d}".replace(",1000",",999")

def parse(path):
    out=[]
    for blk in re.split(r"\n\s*\n", open(path,encoding="utf-8").read().strip()):
        l=blk.strip().splitlines()
        if len(l)<3: continue
        m=re.match(r"(\d+):(\d+):(\d+),(\d+) --> (\d+):(\d+):(\d+),(\d+)", l[1])
        a=[int(x) for x in m.groups()]
        s=a[0]*3600+a[1]*60+a[2]+a[3]/1000; e=a[4]*3600+a[5]*60+a[6]+a[7]/1000
        out.append((s,e," ".join(x.strip() for x in l[2:])))
    return out

def words(cues):
    W=[]  # (palavra, inicio, fim, fim_de_trecho)
    for s,e,t in cues:
        ws=t.split()
        if not ws: continue
        tot=sum(len(w)+1 for w in ws); pos=0
        for i,w in enumerate(ws):
            a=s+(e-s)*pos/tot; pos+=len(w)+1; b=s+(e-s)*pos/tot
            W.append([w,a,b,i==len(ws)-1])
    return W

def prep(src,dst,maxdur=14.0,gap=1.2):
    W=words(parse(src)); S=[]; cur=[]
    def flush():
        if cur: S.append((cur[0][1],cur[-1][2]," ".join(x[0] for x in cur)))
    for i,w in enumerate(W):
        cur.append(w)
        end=re.search(r"[.?!][\"')\]]*$",w[0]) is not None
        nxt=W[i+1] if i+1<len(W) else None
        pause=nxt is not None and nxt[1]-w[2]>gap
        long_=(w[2]-cur[0][1]>maxdur) and (re.search(r"[,;:]$",w[0]) or w[3])
        if end or pause or long_ or nxt is None:
            flush(); cur=[]
    with open(dst,"w",encoding="utf-8") as f:
        for n,(a,b,t) in enumerate(S,1):
            f.write(f"{n}\t{a:.2f}\t{b:.2f}\t{t}\n")
    print(len(S),"frases")

def build(frases,pt,out):
    F=[l.rstrip("\n").split("\t",3) for l in open(frases,encoding="utf-8") if l.strip()]
    P={}
    for l in open(pt,encoding="utf-8"):
        if l.strip():
            k,v=l.rstrip("\n").split("\t",1); P[int(k)]=v.strip()
    miss=[int(f[0]) for f in F if int(f[0]) not in P]
    if miss: sys.exit(f"faltam traduções: {miss[:20]}... ({len(miss)})")
    # Texto "-" = fragmento curto fundido à frase seguinte (o início dela recua para o do fragmento)
    with open(out,"w",encoding="utf-8") as o:
        n=0; pend=None
        for f in F:
            t=P[int(f[0])]
            if t=="-":
                pend=float(f[1]) if pend is None else pend; continue
            a=float(f[1]) if pend is None else min(pend,float(f[1])); pend=None; n+=1
            o.write(f"{n}\n{ts(a)} --> {ts(float(f[2]))}\n{t}\n\n")
    print(n,"cues ->",out)

if __name__=="__main__":
    c=sys.argv[1]
    prep(*sys.argv[2:4]) if c=="prep" else build(*sys.argv[2:5])
