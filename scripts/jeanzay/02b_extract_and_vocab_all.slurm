#!/bin/bash
#SBATCH --job-name=simpdom_extract_all
#SBATCH --output=logs/simpdom_extract_all_%j.out
#SBATCH --error=logs/simpdom_extract_all_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH -A hcg@a100
#SBATCH --partition=prepost
#SBATCH --time=15:00:00
#SBATCH --hint=nomultithread

# Etape 2/6 (tous verticaux): meme chose que 02_extract_and_vocab.slurm mais
# sans le filtre --vertical="auto" -- traite les 8 verticaux de SWDE (donc
# reprocesse aussi "auto", ce qui regenere/ecrase ses fichiers a l'identique,
# sans consequence). Le vertical "auto" ayant deja valide le pipeline, ceci
# etend la reproduction du papier a l'experience complete.
# CPU uniquement (pas de GPU necessaire ici).

set -e
cd "$SCRATCH/simpdom"

module purge
module load python/3.9.12
source "$SCRATCH/venv_simpdom/bin/activate"

SWDE_PATH="$SCRATCH/simpdom_data/swde_raw/sourceCode"
PICKLE_PATH="$SCRATCH/simpdom_data/swde.pickle"
DOMTREE_DATA_PATH="$SCRATCH/simpdom_data/extracted_xpaths"
GLOVE_FILE="$SCRATCH/simpdom/glove/glove.6B.100d.txt"

mkdir -p "$DOMTREE_DATA_PATH"

python -m simpdom.extract_xpaths \
  --input_groundtruth_path="$SWDE_PATH/groundtruth" \
  --input_pickle_path="$PICKLE_PATH" \
  --output_data_path="$DOMTREE_DATA_PATH" \
  --build_circle_features --max_depth_search 5 --max_xpath_dist 2 \
  --max_friends_num 10

python -m simpdom.process_domtree_data \
  --domtree_path="$DOMTREE_DATA_PATH" \
  --word_embedding_path="$GLOVE_FILE" \
  --word_frequence_cutoff 3 --dim_word_glove 100

echo "Features + vocab prets (tous verticaux) dans: $DOMTREE_DATA_PATH"
