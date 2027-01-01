"""Checks aamaal checklists against the zikrs they quote.

Every act names the line of assets/zikr/<uid> it comes from; this fails when the
line is not there, or does not state the act's number.

    python3 scripts/check_aamaal_tracker.py FILE
"""
import json,re,sys
import pathlib
R=str(pathlib.Path(__file__).resolve().parent.parent/'assets')+'/'
IDX=json.load(open(R+'zikr.json'))
W={2:'two|twice|double',3:'three|thrice',4:'four',5:'five',6:'six',7:'seven',8:'eight',10:'ten',12:'twelve',14:'fourteen',20:'twenty',22:'twenty-two',30:'thirty',33:'thirty-three',34:'thirty-four',40:'forty',50:'fifty',60:'sixty',70:'seventy',100:'hundred',1000:'thousand',1:'one|once|a '}
KIND={'ghusl','fast','vigil','prayer','read','surah','dhikr','istighfar','salawat','sadaqah','custom'}
PAT=re.compile(r"^N?(\d\d|\*)-(\d\d|\*)(-\d(#\d)?)?$")
def tab(uid,i):
    d=json.load(open(R+'zikr/'+uid)); t=[d.get('data','')]+d.get('tabs',[])
    return t[i] if i<len(t) else None
def days(u):
    v=IDX.get(u,{}).get('day'); return [x.strip() for x in (v if isinstance(v,list) else (v or '').split(','))]
def check(doc):
    E=[]
    for grp in ('occasions','periods'):
        ids=set()
        for o in doc.get(grp,[]):
            w=o.get('id','?')
            if w in ids: E.append(f'{w}: duplicate id')
            ids.add(w)
            for p in o['when']:
                if not PAT.match(p): E.append(f'{w}: bad pattern {p}')
            if grp=='occasions' and len({p[0]=='N' for p in o['when']})>1: E.append(f'{w}: mixes night and day')
            aids=set(); main=0
            for a in o['acts']:
                at=f"{w}/{a.get('id')}"
                if a.get('id') in aids: E.append(at+': duplicate act id')
                aids.add(a.get('id')); main+=bool(a.get('main')) and not a.get('when')
                if a.get('kind') not in KIND: E.append(at+': bad kind')
                if grp=='periods' and a.get('every') not in('day','evening','prayer','night','month'): E.append(at+': needs every')
                if a.get('every')=='prayer' and (a.get('n') or a.get('auto') or not re.search('(each|every) obligatory prayer',a['from'].get('line',''))): E.append(at+': after each prayer needs a source line that says so, and no n or auto')
                if a['kind'] in('read','surah') and a.get('uid') not in IDX: E.append(at+': unknown uid')
                if '|' in (a.get('uid') or ''): E.append(at+': alias uid')
                if a.get('auto') and (a['kind'] not in('read','surah') or a.get('n') or IDX.get(a.get('uid'),{}).get('title','').startswith(('Namaz','Prayer','Salat'))): E.append(at+': auto not allowed')
                if len(a.get('label') or '')>40 or a['kind']=='custom' and not a.get('label'): E.append(at+': label')
                if a.get('insteadOf') and a['insteadOf'] not in {b.get('id') for b in o['acts']}: E.append(at+': insteadOf names no act')
                op=a.get('open')
                if op:
                    if op['uid'] not in IDX: E.append(at+': unknown open uid')
                    elif tab(op['uid'],op.get('tab',0)) is None: E.append(at+': no such open tab')
                elif a['kind'] in('prayer','dhikr','custom'): E.append(at+': needs open')
                f=a['from']
                if 'day' in f:
                    if f['day'] not in days(f['uid']): E.append(at+': from.day not on that entry')
                    if a.get('n'): E.append(at+': n needs a source line')
                    continue
                t=tab(f['uid'],f.get('tab',0))
                if t is None or f['line'].strip() not in [l.strip() for l in t.split('\n')]: E.append(at+': source line not found'); continue
                n=a.get('n')
                if n:
                    l=f['line'].lower().replace(',','')
                    l=re.sub(r'\(\w+\)','',l)
                    if not re.search(rf'(?<!\d){n}(?!\d)',l) and not re.search(W.get(n,'\0'),l): E.append(at+f': {n} not in source line')
                ar=a.get('ar')
                if a['kind']=='dhikr' and not ar: E.append(at+': dhikr needs ar')
                if ar and any(l not in tab(op['uid'],op.get('tab',0)) for l in ar.split('\n')): E.append(at+': ar not in the open tab')
            if not main and len(o['acts'])>2: E.append(w+': no main acts')
            if main>6: E.append(w+f': {main} main acts')
    return E
if __name__=='__main__':
    e=check(json.load(open(sys.argv[1]))); print('\n'.join(e) or 'OK')
