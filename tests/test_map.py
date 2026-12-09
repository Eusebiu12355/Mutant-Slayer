from pathlib import Path as P
import json
def records(file):
    return [json.loads(x) for x in P(file).read_text().splitlines()]
def test():
    regs=records('maps/tmr.reg.jsonl')
    examples=records('data/hand/three.reg.jsonl')
    assert len(examples)==3
    assert len(set(r['offset'] for r in regs))==len(regs)
    assert len(set(r['id'] for r in regs))==len(regs)
    for r in regs+examples:
        src=r['source']
        assert (P('data')/src['file']).read_text().splitlines()[src['line']-1]==src['quote']
        assert r['width']==32 and r['offset']%4==0 and r['access'] in ['RW','RO','W1C']
        mask=reset=0
        for f in r['fields']:
            assert 0<=f['lsb']<=f['msb']<32 and f['access']==r['access']
            bits=1<<(f['msb']-f['lsb']+1)
            assert 0<=f['reset']<bits
            m=(bits-1)<<f['lsb']
            assert not mask&m
            mask|=m
            reset|=f['reset']<<f['lsb']
        assert reset==r['reset']
    for e in examples:
        r=next(r for r in regs if r['name']==e['name'])
        assert all(r[k]==e[k] for k in e if k!='source')
    assert 'W1C IRQ_STAT' in P('gen/tests.svh').read_text()
    assert any(r['name']=='VERSION' and r['reset']==65538 for r in regs)
    print('PASS: conversion, offsets, masks, reset composition, source lines, examples and generator')
if __name__=='__main__':test()
