# Hand-over: register tests for TMR-Lite

Ioana Marin (DV lead), 14.10.2026

Context: vrem teste de registre generate automat din harta de registre, si vrem sa stim care din "drop"-urile primite de la design sunt bune.

## Ce gasiti aici
- `rtl/` - TMR-Lite asa cum e in main (3 fisiere, vezi `tmr_lite.f`).
- `specs/TMR_regs_export.csv` - export din xlsx-ul echipei. Formatele nu sunt uniforme; un registru apare de doua ori.
- `seed/tmr_ctrl.reg.jsonl` - un singur registru convertit in schema, ca exemplu.
- `drops/rev_*/` - 8 drop-uri de RTL primite de la design. `drops/CHANGELOG.md` = descrierea lor din memorie (Radu), neverificata.
- `emails/` - mail-ul lui Radu despre export si drop-uri.

## Ce trebuie sa iasa
1. Harta de registre in schema (`*.reg.jsonl`) din CSV, cu decizia pentru fiecare ambiguitate in `DECISIONS.md`.
2. Generatorul de teste + testele, care trec pe `rtl/` (Icarus 12 si Verilator 5).
3. Pentru fiecare drop: verdict (bun / defect / echivalent), cu dovada din simulare (log + ce check a picat). Daca un drop nu poate fi prins de niciun test, explicati de ce si cum ati demonstrat.
4. Ce spune CHANGELOG-ul si ce ati gasit voi, drop cu drop.

Atentie: diff-urile intre drop-uri sunt pline de schimbari de formatare. Un diff textual nu e o dovada.
