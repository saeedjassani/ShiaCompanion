"""List words ending in اله (وَاٰلِهِ, مَالِهِ...) whose pronoun hā lacks the silah mark
before a word that is not hamzat al-wasl - the cases silah.py skips (item 8 in
scripts/RESTORING_MISSING_ZIKRS.md). Run from the repo root:
    python3 -I scripts/zikr_arabic/silah_ale.py
Prints: uid, tab (1 = main text), line, word, next word. Review each by hand."""
import json,re,glob,os,collections,sys
D=re.compile('[ً-ٰٟۖ-ۭ]')
AR=re.compile('[ء-ي]')
res=collections.defaultdict(list)
for f in sorted(glob.glob('assets/zikr/*')):
    u=os.path.basename(f)
    try: d=json.load(open(f))
    except: continue
    for pi,p in enumerate([d['data']]+(d.get('tabs') or [])):
        lines=p.split('\n')
        ar=[(i,l) for i,l in enumerate(lines) if AR.search(l) and not re.search('[A-Za-z]',l)]
        for k,(i,l) in enumerate(ar):
            toks=l.split()
            for j,w in enumerate(toks):
                core=w.strip('،.۔:؛')
                sk=D.sub('',core)
                if not sk.endswith('اله') or sk.endswith('لله'): continue
                if sk in ('اله','واله','فاله','باله','لاله') and 'ٰ' in core and 'لٰه' in core: continue  # ilah
                if re.search('لٰه',core): continue
                if not re.search('ه[ُِ]$',core): continue
                if w!=core and w[-1] in '.۔': continue  # sentence stop
                if j+1<len(toks): nx=toks[j+1]
                elif k+1<len(ar) and ar[k+1][0]<=i+3: nx=ar[k+1][1].split()[0]
                else: nx=''
                if nx=='' : continue
                if re.match('[اٱ][^َُِ]',nx) or nx.startswith('ٱ'): continue  # wasl
                res[u].append((pi+1,i,core,nx))
for u,v in res.items():
    for x in v: print(u,*x)
