from pathlib import Path

# Scriptul se afla in tests/, cu un nivel sub radacina proiectului.
root = Path(__file__).resolve().parents[1]
drops = root / "data" / "drops"
if not drops.is_dir():
    drops = root / "drops"  # structura originala primita de la profa

if not drops.is_dir():
    raise SystemExit("Nu am gasit data/drops sau drops langa script.")

asteptate = {"tmr_pkg.sv", "tmr_lite.sv", "tmr_defines.svh"}
total = 0

for folder in sorted(drops.iterdir()):
    if not folder.is_dir():
        continue

    print(f"\n{folder.name}")
    gasite = set()
    for fisier in sorted(folder.iterdir()):
        if fisier.is_file() and fisier.suffix.lower() in (".sv", ".svh"):
            print(f"  {fisier.name}")
            gasite.add(fisier.name)

    lipsa = asteptate - gasite
    if lipsa:
        print("  Lipsesc:", ", ".join(sorted(lipsa)))
    total += 1

print(f"\nFoldere verificate: {total}")
