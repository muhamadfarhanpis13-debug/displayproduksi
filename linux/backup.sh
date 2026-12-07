#!/usr/bin/env bash
# Backup database + folder uploads ke folder tujuan (flashdisk / harddisk eksternal / NAS).
# Pemakaian:  linux/backup.sh /media/admin/FLASHDISK/Backup-Produksi
# Tanpa argumen, backup disimpan ke folder "backup" di sebelah aplikasi.
# Backup buatan script ini yang lebih tua dari 30 hari dihapus otomatis.
set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TUJUAN="${1:-$APP_DIR/backup}"
DEST="$TUJUAN/$(date +%Y-%m-%d_%H%M)"
PY="$APP_DIR/venv/bin/python"
[ -x "$PY" ] || PY=python3

mkdir -p "$DEST"
cd "$APP_DIR"

# Salin database dengan API backup SQLite (aman walau aplikasi sedang berjalan)
"$PY" -c "import sqlite3,sys; s=sqlite3.connect('produksi.db'); d=sqlite3.connect(sys.argv[1]); s.backup(d); d.close(); s.close()" "$DEST/produksi.db" \
  || { echo "Gagal menyalin database."; exit 1; }

if [ -d uploads ]; then
  cp -r --preserve=timestamps uploads "$DEST/uploads" || { echo "Gagal menyalin folder uploads."; exit 1; }
fi

echo "Backup selesai: $DEST"

# Hapus backup lama (nama folder yyyy-mm-dd_HHMM yang berisi produksi.db, lebih tua dari 30 hari)
find "$TUJUAN" -mindepth 1 -maxdepth 1 -type d -regextype posix-extended \
  -regex '.*/[0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{4}' -mtime +30 \
  -exec test -f '{}/produksi.db' \; -exec rm -rf '{}' +
