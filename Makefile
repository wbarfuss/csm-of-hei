# Usage: make slides ID=03.02    make pdf ID=03.02    make lecture ID=03.02
# Runs in the active Python environment (conda activate iw).
.PHONY: lecture slides pdf check-id

check-id:
	@test -n "$(ID)" || { echo "Usage: make <lecture|slides|pdf> ID=03.02"; exit 1; }

lecture: check-id
	tools/build_lecture.sh $(ID) all
slides: check-id
	tools/build_lecture.sh $(ID) slides
pdf: check-id
	tools/build_lecture.sh $(ID) pdf
