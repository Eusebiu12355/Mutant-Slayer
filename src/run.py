"""Offline regression. The reference must pass. A mutant mismatch is evidence."""
from pathlib import Path as P
import csv,json,os,re,subprocess as sp,sys,shutil,tempfile
os.chdir(P(__file__).resolve().parents[1])
mode=sys.argv[1].upper() if len(sys.argv)>1 else 'ALL'
if mode not in ('A','B','C','ALL'): sys.exit('Use A, B, C or ALL')
for folder in ('logs','maps','results','eda'):P(folder).mkdir(exist_ok=True)
def run(*cmd):
    p=sp.run(cmd,stdout=sp.PIPE,stderr=sp.STDOUT,text=True,errors='replace',timeout=90)
    if p.returncode and 'RESULT checks=' not in p.stdout: raise RuntimeError(p.stdout)
    return p.stdout
def table(path,cols,rows):
    with open(path,'w',newline='',encoding='utf-8') as f:
        w=csv.writer(f);w.writerow(cols);w.writerows(rows)
def py(f,*args):return run(sys.executable,'-B',f,*args)
if mode!='A':
    py('src/convert.py')
    py('gen/generate.py')
    test=py('tests/test_map.py')
    # The hand-over validator is also available as a standalone command.
    import importlib.util
    if importlib.util.find_spec('jsonschema') and importlib.util.find_spec('referencing'):
        test+=py('data/common/validate.py','maps/tmr.reg.jsonl','data/hand/three.reg.jsonl','--inputs','data')
    else:test+='Official validator unavailable. Run the separate README command with requirements installed.\n'
    P('logs/map.log').write_text(test)
    stats=dict(registers=len(P('maps/tmr.reg.jsonl').read_text().splitlines()),examples=len(P('data/hand/three.reg.jsonl').read_text().splitlines()),tests='PASS')
    P('results/map.json').write_text(json.dumps(stats,indent=2))
    print(test,stats)
    if mode=='B':sys.exit(0)
    py('src/eda.py')
use_iv=os.environ.get('SIM','').lower()=='iverilog' or not shutil.which('vsim')
sim='Icarus Verilog' if use_iv else 'ModelSim'
checks=[]
def simulate(d,name,only=False):
    with tempfile.TemporaryDirectory(dir='.') as tmp:
        tmp=P(tmp)
        files=[str(d/'tmr_pkg.sv'),str(d/'tmr_lite.sv'),'tb/tb.sv']
        if use_iv:
            build=run('iverilog','-g2012','-I'+d.as_posix(),*(['-DONLY_A'] if only else []),'-s','tb','-o',str(tmp/'sim.vvp'),*files)
            out=run('vvp',str(tmp/'sim.vvp'))
        else:
            lib=tmp.as_posix()+'/work'
            run('vlib',lib)
            build=run('vlog','-work',lib,'-sv','+incdir+'+d.as_posix(),*(['+define+ONLY_A'] if only else []),*files)
            out=run('vsim','-c','-lib',lib,'-l',str(tmp/'vsim.log'),'-onfinish','exit','-do','run -all; quit -f','tb')
        log='logs/'+name+'.log'
        lines=[re.sub('^# ','',x) for x in out.splitlines()]
        lines=[x for x in lines if x.startswith(('PASS ','FAIL ','READ ','RESULT '))]
        if not any(x.startswith('RESULT ') for x in lines): raise RuntimeError(build+out)
        P(log).write_text('Simulator: '+sim+'\n'+'\n'.join(lines)+'\n')
        n,e=map(int,re.search(r'RESULT checks=(\d+) errors=(\d+)',out).groups())
        fails=[];idx=0
        for line in lines:
            if line.startswith(('PASS ','FAIL ')):
                idx+=1
                status=line.split()[0]
                tag=re.sub(r'^PASS \d+ |^FAIL ','',line).split(' t=')[0]
                if status=='FAIL':fails.append(tag)
                checks.append([name,idx,tag,status,log])
        assert idx==n and len(fails)==e and n>0
        print(name,n,'checks,',e,'errors',flush=True)
        return [name,sim,'FAIL' if e else 'PASS',n,e,' | '.join(fails),log]
if mode in ('A','ALL'):
    a=simulate(P('data/rtl'),'reference_A',True)
    P('results/reference.json').write_text(json.dumps(dict(checks=a[3],errors=a[4],log=a[6]),indent=2))
    if a[4]:sys.exit('Reference A failed')
    if mode=='A':sys.exit(0)
clean=simulate(P('data/rtl'),'rtl')
if clean[4]:sys.exit('Clean DUT failed')
drops=[simulate(d,d.name) for d in sorted(P('data/drops').glob('rev_*')) if d.is_dir()]
assert drops and all(r[3]==clean[3] for r in drops)
columns=['drop','simulator','verdict','checks','failure_count','checks_failed','log_path']
table('results/drops_m1.csv',columns,drops)
table('results/checks.csv',['target','index','check','verdict','log_path'],checks)
summary=dict(clean_checks=clean[3],clean_errors=clean[4],drops=len(drops),failed=sum(r[4]>0 for r in drops),passed=sum(r[4]==0 for r in drops))
P('results/summary.json').write_text(json.dumps(summary,indent=2))
print(summary)
py('tests/test_results.py')
# Preserve the independent EDA observation. Extra reviewer inputs need a new EDA run.
with open('data/eda/observed.csv',newline='') as f:
    online={r['target']:(int(r['checks']),int(r['errors'])) for r in csv.DictReader(f)}
same=all(P('eda',f).read_text().strip()==P('data/eda',f).read_text().strip() for f in ('design.sv','testbench.sv'))
comparison=[]
for r in [clean]+drops:
    pair=online.get(r[0])
    verdict='NEW INPUT' if not same or pair is None else ('MATCH' if pair==(r[3],r[4]) else 'DIFFER')
    comparison.append([r[0],r[3],r[4],*(pair or ('','')),verdict])
table('results/eda_comparison.csv',['target','local_checks','local_errors','eda_checks','eda_errors','status'],comparison)
if any(r[-1]=='DIFFER' for r in comparison):sys.exit('EDA comparison failed')
