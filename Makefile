# camera-ml-pipeline. `make help` lists the targets.
# CI only calls these targets, so that it can be repeated on another platform.

PYTHON ?= python3
VENV   := .venv
BIN    := $(VENV)/bin

.DEFAULT_GOAL := help
.PHONY: help install lint fmt test check mlflow clean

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

# The server of the version history. Its database and files are the only copy: make clean leaves them alone.
# MLflow is 0.7 GB, so it is installed here and not in make install.
MLFLOW_DATA ?= $(CURDIR)/mlflow-data
MLFLOW_PORT ?= 5000

$(VENV)/.registry: pyproject.toml | $(VENV)/.installed
	$(BIN)/pip install -q -e ".[registry]"
	@touch $@

# Only this computer can open the page: the server has no password. One worker and no background jobs are
# enough for one person, by default there are a dozen processes. MLflow sends no statistics about itself.
mlflow: $(VENV)/.registry  ## version history in the browser, http://127.0.0.1:5000; stop it with Ctrl+C
	@mkdir -p $(MLFLOW_DATA)
	MLFLOW_DISABLE_TELEMETRY=true MLFLOW_SERVER_ENABLE_JOB_EXECUTION=false $(BIN)/mlflow server \
	  --host 127.0.0.1 --port $(MLFLOW_PORT) --workers 1 \
	  --backend-store-uri sqlite:///$(MLFLOW_DATA)/mlflow.db --artifacts-destination $(MLFLOW_DATA)/files

clean:  ## delete caches and the test report; models and runs in out/ and the version history stay
	rm -rf out/junit.xml .pytest_cache .ruff_cache
	find . -name __pycache__ -type d -prune -not -path './.venv/*' -exec rm -rf {} +
