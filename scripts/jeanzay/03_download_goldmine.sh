#!/bin/bash
# A LANCER SUR LE NOEUD FRONTAL (jean-zay3), PAS EN SBATCH: telechargement,
# donc besoin d'internet, indisponible sur les noeuds de calcul.
#
# Le README officiel propose "gcloud storage cp gs://gresearch/simpdom/..."
# mais ca suppose gcloud CLI installe + authentifie, ce qui n'est pas garanti
# sur Jean Zay. Le bucket gresearch est public en lecture, donc un simple
# wget via l'endpoint HTTP de GCS suffit.
set -e

GOLDMINE_DIR="$SCRATCH/simpdom_data/goldmine"
mkdir -p "$GOLDMINE_DIR"
cd "$GOLDMINE_DIR"

wget -O goldmine_data.zip \
  "https://storage.googleapis.com/gresearch/simpdom/goldmine_data.zip"

unzip -o goldmine_data.zip
rm goldmine_data.zip

echo "Goldmine data prete: $GOLDMINE_DIR"
