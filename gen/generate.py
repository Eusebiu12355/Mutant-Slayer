import json
from pathlib import Path as P
def generate(path):
    data=[json.loads(s) for s in P(path).read_text().splitlines()]
    out=[]
    for r in data:
        n=r['name']; addr=r['offset']; val=r['reset']
        out.append(f'rd("RESET {n}",{addr},32\'h{val:08x},0);')
    for r in data:
        n=r['name']; a=r['offset']; v=r['reset']
        if r['access']=='RW':
            for field in r['fields']:
                for i in range(field['lsb'],field['msb']+1):
                    out.append(f'wr("{n}",{a},32\'h{1<<i:08x},15,0); rd("WALK {n}",{a},32\'h{1<<i:08x},0);')
            out.append(f'wr("{n}",{a},0,15,0); rd("ZERO {n}",{a},0,0);')
        elif r['access']=='RO':
            out.append(f'wr("{n}",{a},32\'h{v^0xffffffff:08x},15,0); rd("RO {n}",{a},32\'h{v:08x},0);')
        elif r['access']=='W1C':
            out.extend(['pulse_irq(3);',f'wr("{n}",{a},1,15,0); rd("W1C {n}",{a},2,0);',f'wr("{n}",{a},2,15,0); rd("CLEAR {n}",{a},0,0);'])
    P('gen/tests.svh').write_text('\n'.join(out)+'\n')
generate('maps/tmr.reg.jsonl')
