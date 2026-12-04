#!/usr/bin/env bash
# Instalasi Sistem Produksi Buku di Linux (Ubuntu/Debian).
# Pemakaian (dari folder aplikasi):
#   bash linux/install.sh            pasang server sebagai service (jalan otomatis saat NUC menyala)
#   bash linux/install.sh --kiosk    sama, plus buka Display layar penuh otomatis saat login
# Aman dijalankan ulang (misalnya setelah update kode).
set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_USER="${SUDO_USER:-$USER}"
SERVICE=pis-produksi
PORT="${PORT:-5000}"

if [ "$(id -u)" -eq 0 ] && [ -z "${SUDO_USER:-}" ]; then
  echo "Jalankan sebagai user biasa (bukan root). Script akan meminta sudo bila perlu."
  exit 1
fi

echo "==> Memasang paket sistem (python3, venv)"
sudo apt-get update -qq
sudo apt-get install -y -qq python3 python3-venv python3-pip

echo "==> Membuat virtualenv dan memasang dependensi"
cd "$APP_DIR"
[ -d venv ] || python3 -m venv venv
venv/bin/pip install -q --upgrade pip
venv/bin/pip install -q -r requirements.txt

chmod +x linux/*.sh
mkdir -p uploads

echo "==> Memasang service systemd: $SERVICE"
sudo tee /etc/systemd/system/$SERVICE.service >/dev/null <<EOF
[Unit]
Description=Sistem Produksi Buku PT PIS
After=network-online.target
Wants=network-online.target

[Service]
User=$APP_USER
WorkingDirectory=$APP_DIR
Environment=HOST=0.0.0.0
Environment=PORT=$PORT
Environment=PYTHONUNBUFFERED=1
ExecStart=$APP_DIR/venv/bin/python app.py
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable --now $SERVICE
sudo systemctl restart $SERVICE

if command -v ufw >/dev/null && sudo ufw status | grep -q "Status: active"; then
  echo "==> Membuka port $PORT di firewall (ufw)"
  sudo ufw allow "$PORT/tcp" >/dev/null
fi

if [ "${1:-}" = "--kiosk" ]; then
  echo "==> Memasang Display kiosk otomatis saat login"
  AUTOSTART="/home/$APP_USER/.config/autostart"
  mkdir -p "$AUTOSTART"
  cat > "$AUTOSTART/pis-display.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=PIS Display Produksi
Exec=$APP_DIR/linux/display-kiosk.sh
X-GNOME-Autostart-enabled=true
EOF
  # Layar jangan mati/terkunci (GNOME). Desktop lain: atur di pengaturan Power/Screensaver.
  if command -v gsettings >/dev/null; then
    gsettings set org.gnome.desktop.session idle-delay 0 2>/dev/null || true
    gsettings set org.gnome.desktop.screensaver lock-enabled false 2>/dev/null || true
  fi
fi

IP="$(hostname -I 2>/dev/null | awk '{print $1}')"
echo
echo "Selesai. Aplikasi berjalan di:"
echo "  - di NUC ini      : http://localhost:$PORT"
echo "  - dari PC lain    : http://${IP:-<IP-NUC>}:$PORT"
echo "Cek status: sudo systemctl status $SERVICE   |   Log: journalctl -u $SERVICE -f"
