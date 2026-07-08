#!/bin/bash
#SBATCH --job-name=simpdom_prepseed_all
#SBATCH --output=logs/simpdom_prepseed_all_%j.out
#SBATCH --error=logs/simpdom_prepseed_all_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH -A hcg@a100
#SBATCH --partition=prepost
#SBATCH --time=02:00:00
#SBATCH --hint=nomultithread

# Etape 5/6 (tous verticaux): meme chose que 04_prepare_seed.slurm mais sans
# --vertical -- combine les sites source/target pour les 8 verticaux de SWDE,
# puis affiche les couples (source, target) de chacun.

set -e
cd "$SCRATCH/simpdom"

module purge
module load python/3.9.12
source "$SCRATCH/venv_simpdom/bin/activate"

DOMTREE_DATA_PATH="$SCRATCH/simpdom_data/extracted_xpaths"
GOLDMINE_DATA_PATH="$SCRATCH/simpdom_data/goldmine"
SEED_NUM=3

python -m simpdom.prepare_data_for_seed_n \
  --seed_num "$SEED_NUM" \
  --domtree_data_path="$DOMTREE_DATA_PATH" \
  --goldmine_data_path="$GOLDMINE_DATA_PATH"

for VERTICAL in auto book camera job movie nbaplayer restaurant university; do
  echo "=== $VERTICAL (seed_num=$SEED_NUM) ==="
  PYTHONPATH="$SCRATCH/simpdom:$PYTHONPATH" \
    python scripts/jeanzay/list_combos.py "$VERTICAL" "$SEED_NUM"
done
