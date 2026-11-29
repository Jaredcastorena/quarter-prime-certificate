PYTHON ?= python3

.PHONY: verify reproduce paper

verify:
	bash scripts/verify.sh

reproduce:
	$(PYTHON) scripts/reproduce.py

paper:
	$(PYTHON) scripts/build_paper.py
