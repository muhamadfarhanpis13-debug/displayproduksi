#!/usr/bin/env bash
# Menjalankan server secara manual (tanpa service), misalnya untuk uji coba.
# Untuk pemakaian sehari-hari, pakai service hasil linux/install.sh.
cd "$(dirname "${BASH_SOURCE[0]}")/.."
export HOST="${HOST:-0.0.0.0}"
exec venv/bin/python app.py "$@"
