# camera-ml-pipeline. `make help` lists the targets.
# CI only calls these targets, so that it can be repeated on another platform.

PYTHON ?= python3
VENV   := .venv
BIN    := $(VENV)/bin

.DEFAULT_GOAL := help
.PHONY: help install lint fmt test check clean

help:  ## list the targets
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  make %-10s %s\n", $$1, $$2}'

$(VENV)/.installed: pyproject.toml
	$(PYTHON) -m venv $(VENV)
	$(BIN)/pip install -q --upgrade pip
	$(BIN)/pip install -q -e ".[dev]"
	@touch $@

install: $(VENV)/.installed  ## Python environment for the style and the tests (.venv)

lint: install  ## check the style
	$(BIN)/ruff check .
	$(BIN)/ruff format --check .

fmt: install  ## fix the style
	$(BIN)/ruff check --fix .
	$(BIN)/ruff format .

test: install  ## tests, report in out/junit.xml
	$(BIN)/pytest --junitxml=out/junit.xml

check: lint test  ## everything that CI checks

clean:  ## delete caches and the test report; models and runs in out/ stay
	rm -rf out/junit.xml .pytest_cache .ruff_cache
	find . -name __pycache__ -type d -prune -not -path './.venv/*' -exec rm -rf {} +
