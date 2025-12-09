.PHONY: install config install-dev lint format quality clean pip-clean nuke-venv run build release default

# -----------------------------
# Installation
# -----------------------------
install:
	pip install -e .

install-dev:
	pip install -e .[dev]

# -----------------------------
# Code Quality
# -----------------------------
lint:
	ruff check --fix .

format:
	ruff format .

quality: lint format

#-----------------------------
# Build and Release
#-----------------------------
build: clean
	python -m build

dist: build
	@echo "→ Attempting to build DEB package..."
	@fpm -s python -t deb dist/*.whl || echo "Skipped: fpm DEB build failed or unavailable."

	@echo "→ Attempting to build RPM package..."
	@fpm -s python -t rpm dist/*.whl || echo "Skipped: fpm RPM build failed or unavailable."

	@echo "→ Attempting to build AppImage..."
	@bash scripts/build_appimage.sh || echo "Skipped: AppImage build failed or unavailable."

	@echo "→ Attempting to build Windows EXE..."
	@python -m nuitka \
	    --onefile \
	    --windows-console=no \
	    --include-data-dir=src/TeleDM=TeleDM \
	    --follow-imports \
	    --enable-plugin=tk-inter \
	    src/TeleDM/cli.py \
	    || echo "Skipped: Nuitka EXE build failed or unavailable."

	@echo "→ Attempting to build macOS .app bundle..."
	@python setup-macapp.py py2app || echo "Skipped: macOS build failed or unavailable."

	@echo "\nDist build complete. Any unsupported formats were skipped automatically."

#-----------------------------
# Cleanup
#-----------------------------
clean:
	rm -rf build dist *.egg-info __pycache__ .ruff_cache
	find . -type d -name "__pycache__" -exec rm -rf {} +
	find . -type d -name ".mypy_cache" -exec rm -rf {} +
	find . -type d -name ".pytest_cache" -exec rm -rf {} +
	find . -type f -name "*.pyc" -exec rm -f {} +
	find . -type f -name "*.pyo" -exec rm -f {} +
	find . -type f -name "*~" -exec rm -f {} +
	find . -type f -name ".DS_Store" -exec rm -f {} +

pip-clean:
	pip uninstall -y TeleDM
	pip cache purge

nuke-venv:
	@echo "WARNING: This will attempt to uninstall ALL packages in your vEnv."
	@echo "Press Ctrl+C to abort in the next 5 seconds..."
	@sleep 5
	pip freeze | grep -v "@" | cut -d= -f1 | xargs pip uninstall -y
	pip freeze | cut -d' ' -f1 | xargs pip uninstall -y

#-----------------------------
# Run Application
#-----------------------------
run:
	teledm

config:
	teledm config

#-----------------------------
# Default Target
#-----------------------------
default: # Listing the make commands
	@echo "Makefile commands:"
	@echo "  install        - Install the package"
	@echo "  install-dev    - Install the package with development dependencies"
	@echo "  lint           - Run code linting and fix issues"
	@echo "  format         - Format code using black"
	@echo "  quality        - Run all code quality checks (lint and format)"
	@echo "  build          - Build the package for distribution"
	@echo "  release        - Build and upload the package to PyPI"
	@echo "  clean          - Clean build artifacts and caches"
	@echo "  pip-clean      - Uninstall the package and clear pip cache"
	@echo "  nuke-venv      - Uninstall all packages in the current virtual environment"
	@echo "  run            - Run the TeleDM application"
