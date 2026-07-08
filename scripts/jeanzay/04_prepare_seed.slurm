#!/bin/bash
#SBATCH --job-name=simpdom_prepseed
#SBATCH --output=logs/simpdom_prepseed_%j.out
#SBATCH --error=logs/simpdom_prepseed_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH -A hcg@a100
#SBATCH --partition=prepost
#SBATCH --time=01:00:00
#SBATCH --hint=nomultithread

# Etape 5/6: concatene les sites "source" (entrainement) et "target" (eval)
# pour un nombre de sites d'entrainement donne (seed_num), et affiche les
# couples (source, target) generes pour choisir lequel entrainer a l'etape 6.

set -e
cd "$SCRATCH/simpdom"

module purge
module load python/3.9.12
source "$SCRATCH/venv_simpdom/bin/activate"

DOMTREE_DATA_PATH="$SCRATCH/simpdom_data/extracted_xpaths"
GOLDMINE_DATA_PATH="$SCRATCH/simpdom_data/goldmine"
VERTICAL="auto"
SEED_NUM=3

python -m simpdom.prepare_data_for_seed_n \
  --seed_num "$SEED_NUM" \
  --domtree_data_path="$DOMTREE_DATA_PATH" \
  --goldmine_data_path="$GOLDMINE_DATA_PATH" \
  --vertical="$VERTICAL"

echo "Couples (source, target) disponibles pour vertical=$VERTICAL seed_num=$SEED_NUM:"
PYTHONPATH="$SCRATCH/simpdom:$PYTHONPATH" python scripts/jeanzay/list_combos.py "$VERTICAL" "$SEED_NUM"
echo "-> Reportez un couple source/target dans 05_train.slurm avant de le lancer."
