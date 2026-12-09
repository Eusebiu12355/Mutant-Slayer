from pathlib import Path as P
import csv,json,re
src='specs/TMR_regs_export.csv'
lines=(P('data')/src).read_text().splitlines()
regs={}; latest={}
for i,row in enumerate(csv.DictReader(lines),2):
    if row['Reg']=='TOTAL': break
    if not row['Field']: continue
    if row['Reg']:
        n=row['Reg']
        regs.setdefault(n,dict(id='TMR-'+n,ip='TMR',kind='register',name=n,offset=int(row['Addr'],0),width=32,reset=0,fields=[],source=dict(file=src,page=None,line=i,section=None,quote=lines[i-1])))
    key=n,row['Field']
    if key not in latest or row['Last edited']>latest[key]['Last edited']: latest[key]=row
for (n,f),row in latest.items():
    a=row['Access'].upper().replace('/','')
    a={'READ-ONLY':'RO','R':'RO','RW1C':'W1C'}.get(a,a)
    if a not in ('RW','RO','W1C'): raise ValueError(a)
    b=list(map(int,re.findall('[0-9]+',row['Bits'])))
    v=int(row['Reset'],0); r=regs[n]
    r['fields'].append(dict(name=f,msb=b[0],lsb=b[-1],access=a,reset=v))
    r['reset'] |= v<<b[-1]
    r['access']=a
P('maps/tmr.reg.jsonl').write_text(''.join(json.dumps(r)+'\n' for r in regs.values()))

