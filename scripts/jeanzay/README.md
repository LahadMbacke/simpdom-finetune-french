# Reproduction du pipeline SimpDOM sur Jean Zay

Reproduit le papier (https://arxiv.org/abs/2101.02415) sur le vertical SWDE
"auto" en premier lieu (10 sites web), en s'appuyant sur les donnees SWDE deja
extraites sur le cluster:
`/lustre/fsn1/projects/rech/hcg/ufy17on/MarkupLM Finetuning/SWDE/`

Compte SLURM utilise: `hcg@a100` (GPU) / `hcg@cpu` (CPU) -- a verifier, ce sont
des suppositions basees sur la convention Jean Zay et sur votre script existant
`run_markuplm_swde.slurm`. Si `hcg@cpu` n'est pas une allocation valide pour
votre projet, remplacez par `hcg@a100` partout (ou l'allocation CPU correcte).

## Ordre d'execution

1. **`00_setup_env.sh`** (noeud frontal, PAS sbatch -- besoin d'internet)
   Cree `$SCRATCH/venv_simpdom`, installe tensorflow / tensorflow-addons /
   tensor2tensor / bert-tensorflow, decompresse `glove.6B.zip`.
   Point fragile: `tensor2tensor` est a l'arret depuis ~2020 et peut refuser de
   s'installer proprement avec un tensorflow recent. Le script contient un
   bloc de versions figees en commentaire a essayer si l'install par defaut
   echoue. Lancez-le d'abord seul et lisez les erreurs avant de soumettre quoi
   que ce soit en sbatch.

2. **`sbatch 01_pack_data.slurm`** (CPU, ~qq heures)
   Serialise TOUTES les pages HTML de SWDE (les 8 verticaux, `pack_data.py` ne
   permet pas de filtrer) dans un seul pickle. Etape a ne faire qu'une fois,
   meme si on ne travaille que sur "auto" ensuite.

3. **`sbatch 02_extract_and_vocab.slurm`** (CPU)
   Extrait les features/labels par noeud DOM pour le vertical "auto"
   uniquement, puis construit vocabulaire + embeddings GloVe.

4. **`03_download_goldmine.sh`** (noeud frontal, PAS sbatch -- besoin
   d'internet)
   Telecharge `goldmine_data.zip` (annotations de type par noeud) depuis le
   bucket public GCS `gresearch` via `wget` (pas besoin de `gcloud` CLI/auth).

5. **`sbatch 04_prepare_seed.slurm`** (CPU, rapide)
   Concatene les sites source (entrainement) / target (eval) pour
   `seed_num=3` sur "auto", puis affiche tous les couples
   `(source_website, target_website)` possibles via `list_combos.py`.
   **Notez un couple dans la sortie** -- il en faut un pour l'etape 6.

6. **`sbatch 05_train.slurm`** (GPU)
   Entraine et evalue le modele. Remplacez `SOURCE_WEBSITE`/`TARGET_WEBSITE`
   dans le script par un couple obtenu a l'etape 5 avant de le lancer (les
   valeurs par defaut dans le script correspondent au round 0 de
   `seed_num=3`, calcule a la main -- verifiez qu'elles correspondent bien a
   la sortie reelle de `list_combos.py` avant de lancer, au cas ou l'ordre
   des sites dans `constants.VERTICAL_WEBSITES["auto"]` aurait change).
   Resultats: `$SCRATCH/simpdom_data/results/auto/<target>-results/score/`.

## Apres le smoke test sur "auto"

Une fois que ce premier vertical tourne sans erreur et donne des scores
plausibles (F1 proche de ceux du papier, Table 3/4), relancez les etapes 2, 4
et 5 sans `--vertical` (ou avec chaque autre vertical) pour couvrir les 8
verticaux de SWDE et reproduire l'experience complete du papier.
