#!/data/data/com.termux/files/usr/bin/bash
set -e
cd ~/gta6-map

read -rp "Nom : " nom
read -rp "Quartier : " quartier
read -rp "Coords [x,y] (ex 128,-128) : " coords
read -rp "Statut (testé / à_vérifier / piège) [à_vérifier] : " statut
statut=${statut:-à_vérifier}
read -rp "Accès : " acces
read -rp "Sorties : " sorties
read -rp "Notes braquage : " notes

python3 - <<PY
import json, re
path = "parkings_souterrains.geojson"
with open(path, "r", encoding="utf-8") as f:
    data = json.load(f)
nums = [float(v) for v in re.findall(r"-?\d+(?:\.\d+)?", "${coords}")]
if len(nums) != 2:
    raise SystemExit("Coordonnées invalides, attends x,y")
idx = len(data["features"]) + 1
data["features"].append({
    "type": "Feature",
    "geometry": {"type": "Point", "coordinates": nums},
    "properties": {
        "id": f"ps-{idx:03d}",
        "nom": "${nom}",
        "quartier": "${quartier}",
        "acces": "${acces}",
        "sorties": "${sorties}",
        "statut": "${statut}",
        "notes_braquage": "${notes}"
    }
})
with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
PY

git add parkings_souterrains.geojson
git commit -m "Ajout parking: ${nom}"
git push
echo "OK : poussé sur GitHub Pages."
