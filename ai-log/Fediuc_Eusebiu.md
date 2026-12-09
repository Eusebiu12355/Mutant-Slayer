# C · Fediuc Eusebiu · Fișă de discuție · Mutant Slayer

Extras tehnic din conversația echipei cu OpenAI Codex. AI a fost folosit pentru implementare, verificări și redactarea documentației M1. Această fișă nu cuprinde istoricul integral.

## Rolul lui Python

> Bun, deci am de făcut practic partea de membership la Mutant Slayer la proiectul ăsta și trebuie să rulez toate variantele din drop și să văd care trec și care nu. Și practic cum ar trebui să încep? Să fac în Python sau cum?

În `src/run.py`, Python alege reviziile și pornește simulatorul. Testbench-ul SystemVerilog compară rezultatele cu valorile așteptate.

## Fișierele din drops

> Bun, am înțeles, deci hai să facem ceva simpluț care să mi ia toate folderele din drop și să găsească fișierele de System Verilog din fiecare

`tests/list_drops.py` a găsit în fiecare revizie pachetul, modulul și headerul. Pe un folder gol de probă a semnalat toate cele trei fișiere lipsă.

## Rularea automată

> Ok, păi și cum combinezi astea sau cum le rulez fiecare dată? Mă rog, înțelegi tu, fără să trebuiască să le schimb manual de fiecare dată în simulator. Că ar fi puțin mai plictisitoare treaba asta

Funcția `simulate()` compilează fiecare revizie separat, cu același testbench. În EDA, modulele au nume distincte ca să poată rula împreună.

## Ce se întâmplă după FAIL

> Păi și gen dacă, mai între simulări the fail mi se oprește scriptul? Pentru că vreau să continue până la capăt, indiferent de celelalte bug-uri. Vreau să văd per ansamblu care e situația

Scriptul citește linia RESULT și trece la următorul mutant. În `results/drops_m1.csv` apar toate cele opt revizii, inclusiv cele de după primul FAIL.

## Interpretarea rezultatelor

> फिर normal sau am atâtea fail-uri sau e doar un caz așa să spunem orientativ? Bine, oricum o să văd și eu exact ce și cum, când testez și tot. Dar să am așa o idee despre ce ar trebui să obțin ca să știu cum să mă raportez, cum să privesc treburile

În `results/summary.json`, referința are zero erori. Șase revizii au FAIL și două PASS. Un PASS spune doar că testele executate nu au găsit diferențe.

## Mai multe erori la același registru

> Deci dacă am mai multe verificări care pică la aceeași variantă, cum îmi dau seama dacă sunt mai multe bug-uri? E unul singur sau care afectează mai multe teste?

În `logs/rev_3fa318c.log`, cinci verificări pică din cauza adresei VERSION. După corectarea adresei într-o copie, toate au trecut.

## Propunerea ERROR

> Bun, păi m-am mai uitat puțin prin run.py și nu înțeleg de ce la unele erori totuși se oprește scriptul, adică n-ar fi mai ok să trecem peste varianta aia și să o marcăm ca error cu error separat de fail? Gen ce ar trebui să modific? Că nu mi se pare ok

Separarea erorilor de compilare de FAIL a rămas o propunere. Trebuie schimbat și sumarul din `src/run.py`, altfel o simulare neexecutată ar putea apărea ca PASS.

## Coloana checks

> Așa și în drops underline M1 punct CSV avem și numărul de ăsta de verificări și câte au picat și numele lor. Nu e cam multă informație dacă doamna profesoară a cerut doar drop simulator check failed și log path. Ce coloane nu știu, ar fi worth it să le păstrez, nu știu. Adică să fim atenți la toate detaliile ca să livrăm cea mai bună și cea mai, nu știu, ușor de interpretat, înțeles soluție, dacă vrei

Coloana a rămas în raport. `tests/test_results.py` o folosește ca să verifice dacă numărul comparațiilor din raportul detaliat este corect.

## O revizie lipsă

> Deci m-am uitat și pe și în test underline results.py în fișierul de rezultat și văd că verificam dacă rezultatele din CSV coincid cu logurile. Dar dacă scriptul care generează CSV-ul a omis complet un folder din drops, cum îmi dau seama? Sau pot să verific asta?

Codex a scos rev_62c7078 dintr-o copie a CSV-ului. Testul a dat AssertionError la comparația dintre numele folderelor și cele din raport.

## Comparația simulatoarelor

> nu știu facă-ne dar dar scrie și în mod de sim ar trebui să mă aștepte rezultate adică sau dacă am acele rezultate și în model semi practic îmi garantează cumva că am făcut bine ce am făcut? Pentru că știu că mai existau discrepanțe, adică la alte materii ni se recomanda să facem în model sintocmai pentru că în Eda Playground nu funcționează în anumite contexte. Nu e aceeași materie, nu e aceeași, dar mă rog, ca și paranteză așa. Că știu că și modelele erau o variantă și cu care am mai lucrat

Toate cele nouă rânduri din `results/eda_comparison.csv` au MATCH. Verificarea compară totalurile. Nu stabilește dacă au picat exact aceleași teste.

## Alegerea simulatorului

> Ok, păi poate să încerc în ambele, ambele variante, doar așa de, nu știu, să mai fie ceva acolo să mă mai joc puțin. Tu dacă ar, nu știu, dacă tu ce mi-ai recomanda dacă ar fi alegere liberă? Ce mi-ai recomanda să folosesc? Edaplayground sau Modelsim? E relevant acum auditatea, nu știu, sau ușurința cu care mă mișc în sistem, dar nu știu, ce ai recomanda tu efectiv? Un plus, un minus, avantaje, dezavantaje

ModelSim permite rularea locală din Python. Icarus din EDA Playground a servit la verificarea suplimentară a rezultatelor.
