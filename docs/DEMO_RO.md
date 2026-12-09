# Demonstrație de 5 minute · MutantTeam

## 0:00–0:30 · Porniți regresia

Extrageți ZIP-ul. Deschideți PowerShell în folderul cu README și rulați `.\run_all.bat`. Lăsați-l să ruleze în timp ce explicați proiectul. Lucrați pe blocul de registre al unui timer. Un „mutant” este o versiune în care comportamentul a fost modificat intenționat. Un test îl detectează când rezultatul observat diferă de valoarea calculată independent.

## 0:30–1:40 · A — Dragan Iulian-Alexandru

Arată `tb/reference.svh` și `logs/reference_A.log`. Pentru rulare separată folosește `python src/run.py A`. Urmărește semnalele din interfața `tmr_if` în `tb/tb.sv`.

- La scriere, AW transmite adresa și W transmite datele. DUT cere ca ambele să fie valide împreună. B confirmă scrierea. La citire, AR transmite adresa și R aduce datele și răspunsul.
- Resetul este activ la zero. Schimbăm intrările pe frontul descrescător ca să fie stabile când circuitul le preia pe frontul crescător.
- Scriem numai biți de 1 în CTRL. Citim 7 fiindcă există doar trei biți implementați.
- Pentru LOAD, pornește de la `11 22 33 44`. Datele noi sunt `AA BB CC DD`. Cu WSTRB = 0101, octeții 2 și 0 sunt activi. Rezultatul este `11 BB 33 DD`. Cu 0000 nu se mai schimbă nimic.

Întrebare posibilă: de ce există mai multe verificări decât registre? Fiecare tranzacție verifică separat acceptarea, răspunsul și, la citire, valoarea.

## 1:40–2:50 · B — Szatmari Alex-Levente

Rulează `python src/run.py B` după ce s-a încheiat regresia. Arată liniile 7–8 din `data/specs/TMR_regs_export.csv`, linia 9 din email și linia 7 din `data/rtl/tmr_defines.svh`. Rândul mai nou dă 7. Ultimul rând din fișier este cel vechi.

Caută PRESCALE în `maps/tmr.reg.jsonl`, apoi RESET PRESCALE în `gen/tests.svh`. Generatorul transformă regula din hartă într-o citire cu rezultat așteptat. RW permite citire și scriere, RO trebuie să ignore scrierile, W1C șterge biții în care se scrie 1. La walking-one, un singur bit este setat pe rând.

Întrebare posibilă: de ce nu luăm resetul direct din DUT? Dacă designul defect ar furniza și valoarea așteptată, testul ar valida aceeași eroare.

## 2:50–4:20 · C — Fediuc Eusebiu

Deschide `results/drops_m1.csv` și `logs/rev_62c7078.log`. Caută FAIL RESET PRESCALE. La 90 ns, valoarea observată este 3, cea așteptată este 7. Compară cu `logs/rtl.log` și cu intrarea C04 din DECISIONS.md. CHANGELOG spune că s-au schimbat doar comentarii. Linia activă a macro-ului contrazice afirmația.

Arată `results/checks.csv` și `results/eda_comparison.csv`. Fiecare rulare completă face 512 comparații. Șase revizii diferă de referință. O revizie poate avea mai multe comparații eșuate dintr-un singur defect. Pentru reluare folosește `python src/run.py C`.

Întrebare posibilă: de ce trece 7b9d8c5? În referință WREADY copiază AWREADY. În revizie aceeași expresie e scrisă direct. Înlocuind AWREADY cu expresia sa, obții exact aceeași logică. Pentru fc8426c putem afirma doar că testele trec.

## 4:20–5:00 · Încheiere

Prezentați ideea pentru M2. Dacă un test trece fără să poată diferenția două valori posibile, câmpul rămâne neobservabil. Veți introduce erori cunoscute în copii ale hărții, păstrând RTL-ul curat, și veți măsura câte erori sunt detectate și localizate corect.

Dacă primiți o altă revizie, urmați secțiunea din README despre data/drops. Pentru depanare comparați același index al testului pe referință și pe revizia nouă. Nu modificați originalul pentru a obține PASS.
