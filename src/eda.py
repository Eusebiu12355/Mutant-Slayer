"""Build two EDA Playground panels from the same inputs as the offline runs."""
from pathlib import Path as P
import re
def build():
    targets=[P('data/rtl'),*sorted(P('data/drops').glob('rev_*'))]
    design=[]; branches=[]; instances=[]
    t=P('tb/tb.sv').read_text()
    ports=t[t.index('  tmr_lite dut('):t.index('  int errors')]
    for i,d in enumerate(targets):
        tag=d.name
        rtl=(d/'tmr_lite.sv').read_text()
        rtl=re.sub(r'`include\s+"tmr_defines.svh"',lambda m:(d/'tmr_defines.svh').read_text(),rtl)
        source=(d/'tmr_pkg.sv').read_text()+'\n'+rtl
        source=re.sub(r'//[^\n]*','',source)
        source=re.sub(r'\b(tmr_pkg|tmr_lite)\b',r'\1_'+tag,source)
        source='\n'.join(line.strip() for line in source.splitlines() if line.strip())
        design.append(source+'\n'+'\n'.join('`undef '+m for m in ['TMR_DEFINES_SVH','TMR_LOAD_RST','TMR_PRESCALE_RST','TMR_ID_VALUE']))
        branches.append(f'if (INDEX=={i}) begin : u_{tag}\n'+ports.replace('tmr_lite dut','tmr_lite_'+tag+' dut')+'end')
        instances.append(f'  bench #({i}) {tag}();')
    t=t.replace(ports,'  generate\n'+'\n'.join(branches)+'\n  endgenerate\n')
    t=t.replace('module tb;', 'module bench #(parameter INDEX=0);')
    for f in ['gen/tests.svh','tb/reference.svh']: t=t.replace('`include "'+f+'"',P(f).read_text())
    t=t.replace('    if(got===exp)', '    if(1==0 && got===exp)').replace('FAIL %s','FAIL %m %s').replace('RESULT checks=', 'RESULT %m checks=')
    t=t.replace('if($time<300 || tag=="LOAD partial" || tag=="W1C IRQ_STAT")','if(INDEX==0 && ($time<300 || tag=="LOAD partial" || tag=="W1C IRQ_STAT"))')
    t=t.replace('    if(errors) $fatal(1,"Mismatch");\n    $finish;', '    done=1;').replace('  int errors','  bit done=0;\n  int errors')
    t+='\nmodule tb;\n'+'\n'.join(instances)+'\n  initial begin\n    $dumpfile("dump.vcd"); $dumpvars(0,rtl.b);\n    wait ('+' && '.join(d.name+'.done' for d in targets)+');\n    if(rtl.errors) $fatal(1,"Clean reference failed");\n    $finish;\n  end\nendmodule\n'
    P('eda/design.sv').write_text('`timescale 1ns/1ps\n'+'\n'.join(design)+'\n')
    P('eda/testbench.sv').write_text(t)
if __name__=='__main__':build()
