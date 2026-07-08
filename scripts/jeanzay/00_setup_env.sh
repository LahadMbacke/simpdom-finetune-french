#!/bin/bash
# A LANCER SUR LE NOEUD FRONTAL (jean-zay3), PAS EN SBATCH.
# Ce script a besoin d'internet (pip install) qui n'est pas disponible sur les
# noeuds de calcul. Une fois le venv cree, les jobs sbatch se contentent de
# l'activer.
set -e

cd "$SCRATCH/simpdom"

module purge
module load python/3.9.12

python -m venv "$SCRATCH/venv_simpdom"
source "$SCRATCH/venv_simpdom/bin/activate"

pip install --upgrade pip

# tensorflow>=2.0 non pinne (comme ecrit dans requirements.txt) resout vers la
# derniere version (2.20 au 07/2026), or tensorflow-addons est en fin de vie
# et ne supporte que TF 2.13-2.16 (cf. son propre README) -- au-dela, son
# import casse sur des chemins internes de Keras qui ont bouge
# (keras.src.engine.keras_tensor n'existe plus). Il faut donc figer les
# versions explicitement, requirements.txt seul ne suffit pas.
#
# requirements.txt du repo ne liste pas non plus tensorflow-addons alors que
# simpdom/models.py fait "import tensorflow_addons as tfa" au niveau module:
# sans ce paquet, TOUT script qui importe models.py (donc run_node_level_model.py)
# plantera a l'import, meme si vous n'utilisez pas le transformer encoder.
pip install "tensorflow==2.13.*" "tensorflow-addons==0.21.*" \
            "tensor2tensor==1.15.7" "protobuf<4" "numpy==1.23.5"
# tensor2tensor tire tensorflow_probability, qui utilise l'alias np.bool
# supprime depuis numpy 1.24: numpy doit rester strictement sous 1.24.

# tensor2tensor.models.__init__ importe aussi ses modules de RL (tic-tac-toe
# etc.) qui s'enregistrent aupres de gym au chargement du module -- meme si
# on ne se sert que de "from tensor2tensor.models import transformer". Le
# gym recent (0.26, la derniere version avant l'abandon du projet) a change
# l'API interne de EnvSpec (kwargs=None au lieu de {}), ce qui casse cet
# enregistrement fait avec le code de 2020. Il faut un gym de la meme epoque.
pip install "gym==0.17.3"
pip install absl-py numpy tqdm lxml bert-tensorflow networkx
# lxml >=5.2 a extrait lxml.html.clean (utilise par extract_xpaths.py) dans un
# paquet separe.
pip install lxml_html_clean

# tensor2tensor/models/__init__.py importe eagerly tout le "model zoo" (RL,
# video, GAN, mesh-tensorflow, VQA...) pour forcer leur enregistrement dans
# un registre global -- alors que simpdom/models.py n'utilise que
# transformer.transformer_tiny() et transformer.TransformerEncoder, definis
# dans tensor2tensor/models/transformer.py lui-meme. Ces branches mortes
# tirent des paquets a la compatibilite fragile (tensorflow_gan ->
# tensorflow_hub -> pkg_resources, etc.) qui cassent l'import sans rapport
# avec l'usage reel. On reduit ce __init__.py au strict necessaire.
T2T_MODELS_INIT="$(python -c 'import tensor2tensor.models as m, os; print(os.path.dirname(m.__file__))')/__init__.py"
if ! grep -q "Trimmed down" "$T2T_MODELS_INIT" 2>/dev/null; then
  cp "$T2T_MODELS_INIT" "$T2T_MODELS_INIT.orig"
  cat > "$T2T_MODELS_INIT" << 'EOF'
# coding=utf-8
"""Trimmed down: only the transformer model is needed by SimpDOM.
Original file backed up as __init__.py.orig (imports the full T2T model zoo:
RL, video, GAN, mesh-tensorflow... none of which SimpDOM uses and several of
which have broken transitive dependencies on this Python/TF version).
"""
from __future__ import absolute_import
from __future__ import division
from __future__ import print_function

from tensor2tensor.layers import modalities  # pylint: disable=g-import-not-at-top
from tensor2tensor.models import transformer
from tensor2tensor.utils import contrib
from tensor2tensor.utils import registry


def model(name):
  return registry.model(name)
EOF
fi

echo "Verification des imports critiques..."
python -c "
import tensorflow as tf
import tensorflow_addons as tfa
from tensor2tensor.models import transformer
print('tensorflow', tf.__version__)
print('tensorflow_addons', tfa.__version__)
print('OK: tous les imports critiques fonctionnent.')
"

echo "Venv pret: $SCRATCH/venv_simpdom"

# Decompresse les embeddings GloVe une bonne fois pour toutes (utilise a
# l'etape 3, process_domtree_data.py).
GLOVE_DIR="$SCRATCH/simpdom/glove"
if [[ ! -f "$GLOVE_DIR/glove.6B.100d.txt" ]]; then
  mkdir -p "$GLOVE_DIR"
  unzip -o "$SCRATCH/simpdom/glove.6B.zip" -d "$GLOVE_DIR"
fi
echo "GloVe pret: $GLOVE_DIR/glove.6B.100d.txt"
