# Verificarea independentă a trei registre

Exemplele din `three.reg.jsonl` au fost specificate separat de convertor, cu asistență AI. Acesta este un suport de revizie. Fiecare student trebuie să refacă verificarea înainte de a o declara proprie. Căile de mai jos pornesc din data/.

| Registru | Export CSV | Adresă și acces în RTL | Reset și verificare |
|---|---|---|---|
| LOAD | specs/TMR_regs_export.csv:5 | rtl/tmr_pkg.sv:6 dă 0x04. rtl/tmr_lite.sv:106,167 scrie cu mască și citește 32 de biți. | rtl/tmr_lite.sv:98 și rtl/tmr_defines.svh:6 dau 0xFFFF, adică 65535. Caută RESET LOAD și LOAD partial în logs/rtl.log de la rădăcină. |
| PRESCALE | specs/TMR_regs_export.csv:7–8 | rtl/tmr_pkg.sv:8 dă 0x0C. rtl/tmr_lite.sv:107,169 limitează DIV la [7:0], RW. | rtl/tmr_lite.sv:99 și rtl/tmr_defines.svh:7 dau 7. Valoarea 3 este istorică. Compară RESET PRESCALE în rtl.log și rev_62c7078.log. |
| ID | specs/TMR_regs_export.csv:16 | rtl/tmr_pkg.sv:12,14 dă 0x1C + 4 = 0x20. rtl/tmr_lite.sv:104–110,174 nu oferă scriere și citește o constantă. | rtl/tmr_defines.svh:8 dă 0x544D5201 = 1414353409. Linia 9 este comentată. Verifică RESET ID și RO ID. |

Refă manual calculele, apoi rulează `python src/run.py B` și compară câmpurile din cele două fișiere JSONL. Testul verifică exact inclusiv linia citatului.
