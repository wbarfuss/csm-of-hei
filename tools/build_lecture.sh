#!/usr/bin/env bash
# Build slides and PDF handout for one lecture, from an executed copy.
# Usage: tools/build_lecture.sh 03.02 [slides|pdf|all]
# Mirrors the housekeeping cells at the end of each lecture notebook.
# The source notebook is never modified.
set -euo pipefail

id="${1:?usage: $0 <lecture id, e.g. 03.02> [slides|pdf|all]}"
what="${2:-all}"
cd "$(dirname "$0")/.."

matches=( ./"$id"-*.ipynb )
if [[ ${#matches[@]} -ne 1 || ! -f "${matches[0]}" ]]; then
  echo "Expected exactly one notebook matching $id-*.ipynb, found: ${matches[*]}" >&2
  exit 1
fi
nb="$(basename "${matches[0]}")"; name="${nb%.ipynb}"
tmp="${name}_"

cleanup() { rm -rf "./${tmp}"*; }
trap cleanup EXIT
mkdir -p __slides __scripts

echo "Executing a copy of $nb ..."
cp "$nb" "$tmp.ipynb"
jupyter nbconvert "$tmp.ipynb" --to notebook --execute --inplace \
  --ExecutePreprocessor.timeout=600 --ExecutePreprocessor.kernel_name=python3

if [[ "$what" == slides || "$what" == all ]]; then
  echo "Building slides ..."
  jupyter nbconvert "$tmp.ipynb" --to slides --embed-images \
    --TagRemovePreprocessor.enabled=True \
    --TagRemovePreprocessor.remove_cell_tags hide_cell \
    --TagRemovePreprocessor.remove_input_tags hide_input \
    --TagRemovePreprocessor.remove_all_outputs_tags hide_outputs \
    --output "$name" --output-dir ./__slides
fi

if [[ "$what" == pdf || "$what" == all ]]; then
  echo "Building PDF ..."
  quarto render "$tmp.ipynb" --to pdf --profile standalone
  mv "$tmp.pdf" "__scripts/$name.pdf"
fi

echo "Done: $name"
