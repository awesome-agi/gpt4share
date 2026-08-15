#!/usr/bin/env bash
#
# Idempotent setup for the gpt4share content repository.
#
# gpt4share is a curated collection of AI-related documents (PDF, Word, Excel),
# images, and prompt lists. There is no application to build; the "development"
# workflow is content curation. This script installs lightweight tooling so an
# agent (or contributor) can read and verify the documents it manages.

set -euo pipefail

echo "==> Installing system packages (poppler-utils for PDF text extraction)"
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update -y
sudo apt-get install -y --no-install-recommends poppler-utils

echo "==> Installing Python libraries for reading Office/CSV content"
# Ubuntu 24.04 ships a PEP 668 "externally managed" Python; --break-system-packages
# is the supported way to add packages to the system interpreter here.
python3 -m pip install --break-system-packages --upgrade \
  openpyxl \
  python-docx \
  xlrd \
  pandas

echo "==> Verifying tooling"
pdftotext -v
python3 - <<'PY'
import importlib
for mod in ("openpyxl", "docx", "xlrd", "pandas"):
    m = importlib.import_module(mod)
    print(f"  {mod}: {getattr(m, '__version__', 'ok')}")
PY

echo "==> Install complete."
