# B · Szatmari Alex-Levente · Fișă de discuție · Mutant Slayer

Extras tehnic din conversația echipei cu OpenAI Codex. AI a fost folosit pentru implementare, verificări și redactarea documentației M1. Această fișă nu cuprinde istoricul integral.

## Conversia datelor

> salut, am de facut partea de member b la mutant slayer si din ce am inteles trebuie sa iau registrele din csv si sa le transform intr un jsonl si dupa sa generez teste. cu ce ar trebui sa incep?

În `src/convert.py`, datele din CSV trec mai întâi printr-o hartă JSONL. Așa se poate verifica ce primește generatorul înainte să scrie testele.

## Rândurile fără nume

> m am uitat prin csv si vad ca la unele randuri nu mai apare nici numele registrului nici adresa, alea sunt tot ale registrului de mai sus sau trebuie sa le ignor?

Exemplul CTRL din `data/seed/` confirmă că toate cele trei câmpuri țin de același registru. Dacă ignorăm rândurile cu numele gol, pierdem PERIODIC și PRESCALE_EN.

## Tipurile de acces

> vad ca unele registre au rw altele R/W si altele RW, chiar conteaza cum sunt scrise? nu pot sa le fac pe toate cu upper si gata?

În `src/convert.py`, după `upper()` trebuie eliminată și bara din R/W. Pentru R și READ-ONLY folosim RO. RW1C devine W1C.

## Cele două valori PRESCALE

> am observat ca prescale apare de doua ori o data cu reset 7 si o data cu 3. dupa ce ma iau aici ca si in rtl vad ceva comentariu cu 3?

Ambele valori apar în CSV. Emailul indică rândul mai recent, iar macro-ul activ din `tmr_defines.svh` confirmă 7. Valoarea 3 apare într-un comentariu din RTL.

## Formatul JSONL

> da de ce trebuie jsonl si nu un json normal cu toate registrele intr o lista? ce avantaj avem daca le punem separat pe fiecare linie?

Validatorul profesoarei citește un registru pe linie. De aceea `maps/tmr.reg.jsonl` conține obiecte separate, fără o listă în jurul lor.

## Testarea fiecărui bit

> nu prea inteleg partea aia cu walking ones, de ce trebuie sa verific fiecare bit separat? daca scriu de exemplu toti bitii pe 1 si dupa citesc inapoi nu e suficient?

În `gen/tests.svh`, CTRL este testat cu 1, 2 și 4. Dacă doi biți sunt inversați, o scriere cu toți biții pe 1 poate ascunde problema.

## Verificarea conversiei

> daca eu gresesc o valoare cand convertesc csv ul atunci si testele generate o sa fie gresite. cum imi dau seama daca problema e la generator sau la circuitul pe care il testam?

Într-o copie, Codex a schimbat resetul din 7 în 3 atât pentru PRESCALE, cât și pentru DIV. `tests/test_map.py` a detectat eroarea prin comparația cu exemplul separat.
