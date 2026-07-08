#!/bin/bash
#SBATCH --job-name=simpdom_pack
#SBATCH --output=logs/simpdom_pack_%j.out
#SBATCH --error=logs/simpdom_pack_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH -A hcg@v100

#SBATCH --partition=prepost
#SBATCH --time=04:00:00
#SBATCH --hint=nomultithread

# Etape 1/6: pack_data.py n'a pas de flag --vertical: il lit
# constants.VERTICAL_WEBSITES (les 8 verticaux SWDE) et packe TOUTES les
# pages HTML en un seul pickle. C'est donc a lancer une seule fois, meme si
# on ne s'interesse d'abord qu'au vertical "auto". Purement CPU/IO, pas
# besoin de GPU.

set -e
cd "$SCRATCH/simpdom"

module purge
module load python/3.9.12
source "$SCRATCH/venv_simpdom/bin/activate"

SWDE_PATH="$SCRATCH/simpdom_data/swde_raw/sourceCode"
OUTPUT_PICKLE="$SCRATCH/simpdom_data/swde.pickle"

mkdir -p "$(dirname "$OUTPUT_PICKLE")"

python -m simpdom.pack_data \
  --input_swde_path="$SWDE_PATH" \
  --output_pack_path="$OUTPUT_PICKLE" \
  --first_n_pages=-1

echo "Pickle ecrit: $OUTPUT_PICKLE"