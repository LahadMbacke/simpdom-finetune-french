"""Imprime les couples (source_website, target_website) generes par
prepare_data_for_seed_n.py pour un vertical/seed_num donnes.

combine_data_util.generate_website_lists() calcule ces couples mais
prepare_data_for_seed_n.py ne les affiche jamais (effet de bord silencieux:
il ecrit les fichiers concatenes et jette les noms). Ce script rappelle la
meme fonction sans re-ecrire les fichiers pour retrouver les valeurs exactes
a passer a --source_website/--target_website de run_node_level_model.py.

Usage: python list_combos.py <vertical> <seed_num>
"""
import sys

from simpdom import combine_data_util
from simpdom import constants

vertical = sys.argv[1]
seed_num = int(sys.argv[2])

website_list = constants.VERTICAL_WEBSITES[vertical]
sources, targets = combine_data_util.generate_website_lists(
    seed_num, website_list, goldmine_folder=None)

for round_index, (source, target) in enumerate(zip(sources, targets)):
  print(f"{round_index}\t{source}\t{target}")
