import csv
from pathlib import Path as P
def read(n):
    with open('results/'+n,newline='') as f:return list(csv.DictReader(f))
rows=read('drops_m1.csv')
assert {r['drop'] for r in rows}=={d.name for d in P('data/drops').glob('rev_*') if d.is_dir()}
checks=read('checks.csv')
for r in rows:
    sub=[c for c in checks if c['target']==r['drop']]
    assert len(sub)==int(r['checks'])
    assert [c['check'] for c in sub if c['verdict']=='FAIL']==[x for x in r['checks_failed'].split(' | ') if x]
    assert P(r['log_path']).read_text().count('FAIL ')==int(r['failure_count'])
    assert (r['verdict']=='PASS')==(int(r['failure_count'])==0)
print('PASS: all drops, logs and per-check outcomes agree')
