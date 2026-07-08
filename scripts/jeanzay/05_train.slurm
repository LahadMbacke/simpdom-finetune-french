#!/bin/bash
#SBATCH --job-name=simpdom_train
#SBATCH --output=logs/simpdom_train_%j.out
#SBATCH --error=logs/simpdom_train_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --gres=gpu:1
#SBATCH -A hcg@v100
#SBATCH --time=10:00:00
#SBATCH --hint=nomultithread

# Etape 6/6: entrainement + eval. SOURCE_WEBSITE/TARGET_WEBSITE viennent de
# la sortie de 04_prepare_seed.slurm (script scripts/jeanzay/list_combos.py) --
# remplacez les valeurs ci-dessous par une des lignes affichees.

set -e
cd "$SCRATCH/simpdom"

module purge
module load python/3.9.12
source "$SCRATCH/venv_simpdom/bin/activate"

export HF_HOME="$SCRATCH/.cache/huggingface"
export TOKENIZERS_PARALLELISM=false

DOMTREE_DATA_PATH="$SCRATCH/simpdom_data/extracted_xpaths"
GOLDMINE_DATA_PATH="$SCRATCH/simpdom_data/goldmine"
RESULT_PATH="$SCRATCH/simpdom_data/results"
VERTICAL="auto"

# A REMPLACER par un couple issu de: python scripts/jeanzay/list_combos.py auto 3
SOURCE_WEBSITE="msn-aol-kbb"
TARGET_WEBSITE="autobytel_automotive_autoweb_carquotes_cars_motortrend_yahoo"

mkdir -p "$RESULT_PATH"

python -m simpdom.run_node_level_model --run train \
  --vertical="$VERTICAL" \
  --source_website="$SOURCE_WEBSITE" \
  --target_website="$TARGET_WEBSITE" \
  --result_path="$RESULT_PATH" \
  --domtree_data_path="$DOMTREE_DATA_PATH" \
  --goldmine_data_path="$GOLDMINE_DATA_PATH" \
  --batch_size 16 --epochs 20 --circle_features partner \
  --semantic_encoder cos_sim --objective classification \
  --use_uniform_embedding=false --add_goldmine=false

echo "Resultats dans: $RESULT_PATH/$VERTICAL/${TARGET_WEBSITE}-results/score/"
