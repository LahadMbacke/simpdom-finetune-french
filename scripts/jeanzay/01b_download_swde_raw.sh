#!/bin/bash
# A LANCER SUR LE NOEUD FRONTAL (jean-zay3), PAS EN SBATCH: telechargement,
# donc besoin d'internet, indisponible sur les noeuds de calcul.
#
# Les .htm bruts de SWDE ont ete supprimes de
# ".../MarkupLM Finetuning/SWDE/<vertical>/<site>/" (seul le dossier
# "processed/" -- specifique au pipeline MarkupLM -- a ete garde). Le
# pipeline SimpDOM a besoin des pages HTML brutes pour extract_xpaths.py, on
# retelecharge donc l'archive originale dans un nouvel emplacement dedie.
set -e

SWDE_RAW_DIR="$SCRATCH/simpdom_data/swde_raw"
mkdir -p "$SWDE_RAW_DIR"
cd "$SWDE_RAW_DIR"

module load p7zip 2>/dev/null || true
command -v 7z >/dev/null || { echo "7z introuvable: chargez le module p7zip correct sur Jean Zay (module avail p7zip / 7z)"; exit 1; }

curl -L \
  https://codeplexarchive.blob.core.windows.net/archive/projects/swde/swde.zip \
  --output swde.zip

unzip -o swde.zip
cd sourceCode
unzip -o sourceCode.zip
cd sourceCode

for f in auto book camera nbaplayer university restaurant job movie groundtruth; do
  7z x "${f}.7z"
done
rm -f ./*.7z ./*.zip

echo "SWDE brut pret dans: $SWDE_RAW_DIR/sourceCode/sourceCode"
