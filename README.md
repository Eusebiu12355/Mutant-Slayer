# MutantTeam · T06 · Milestone 1

Start in the extracted folder. The graded path is entirely local. No model, network connection or precompiled design is used. Python 3.10+ and a simulator on PATH are prerequisites. Tested with Python 3.14.3 and ModelSim Intel FPGA Edition 10.5b (vlib, vlog, vsim) on Windows. The combined two-panel simulation also ran on EDA Playground with Icarus Verilog 12.0, -Wall -g2012. The standalone Icarus CLI fallback needs iverilog and vvp. The Windows ModelSim run is the verified offline configuration.

## Quick start

| Step | Command |
|---|---|
| Windows, all roles | `run_all.bat` (PowerShell uses `.\run_all.bat`) |
| Linux, all roles | `sh run_all.sh` |
| A only | `python src/run.py A` |
| B only | `python src/run.py B` |
| C with B prerequisites | `python src/run.py C` |
| Independent schema validation | `python data/common/validate.py data/hand/three.reg.jsonl maps/tmr.reg.jsonl --inputs data` |
| Recheck reports | `python tests/test_results.py` |

Use python3 in place of python where needed. If both tools exist, ModelSim takes priority. Set SIM=iverilog in your shell to choose Icarus. The pipeline needs only the Python standard library. The instructor validator additionally uses the pinned packages in requirements.txt. For a prepared environment run `python -m pip install -r requirements.txt` before going offline, or install from a local wheel cache. The runner automatically invokes the official validator when available and always runs the internal data checks. A skipped official validator is stated in logs/map.log. Its checked reference transcript is in data/hand/validation.txt.

## Reading the results

A drives AW and W together and samples on falling edges after the active edge. B normalizes the source data. C recompiles the package and DUT from each directory, never mixing headers. Each temporary simulation library is discarded. The logs retain PASS, FAIL, READ and RESULT lines. A mismatch on the reference, missing report or inconsistency is a regression error. A failing mutant is an expected measurement. B and R checks pack VALID above the two response bits, so 4 means valid OKAY and 6 means valid SLVERR. All printed register values are hexadecimal.

To try a reviewer's revision, copy its three RTL sources to a new data/drops/rev_<id>/ folder and run `python src/run.py C`. Use a simple alphanumeric identifier. The additional revision appears in drops_m1.csv. A changed input set marks the old online snapshot NEW INPUT. Leave data/rtl unchanged. A new register export must follow the TMR CSV format and preserve the test fixtures.

## EDA Playground reproduction

Open a blank SystemVerilog playground. Copy eda/design.sv into Design and eda/testbench.sv into Testbench. Select Icarus Verilog 12.0 and -Wall -g2012. Run. Look for RESULT tb.rtl and one RESULT per revision. Select Open EPWave after run for the clean interface tb.rtl.b. Select Download files after run separately to export. The experiment is optional for offline reproduction. No public playground was saved.

src/eda.py inlines headers and gives each module and package its own name. Each bench receives the same stimuli. The online version suppresses per-check PASS messages to keep the console readable. data/eda contains the downloaded sources and the RESULT counts transcribed from the console. The service ZIP also included server startup files and a compiled binary, deliberately excluded under the M1 rules.

See docs/M1.md, DECISIONS.md and docs/DEMO_RO.md. The project topic PDF requires local runs. EDA was used as an additional cross-check at the team's request. Confirm acceptance of that extra step with the instructor.
