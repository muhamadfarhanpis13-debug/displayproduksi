#!/usr/bin/env bash
# Membuka halaman Display layar penuh (mode kiosk) untuk monitor produksi.
# Tekan Alt+F4 untuk menutup.
URL="${PIS_DISPLAY_URL:-http://localhost:5000/display?kiosk=1}"

# Tunggu sampai server siap (maks. ~60 detik)
for _ in $(seq 1 30); do
  python3 -c "import urllib.request,sys; urllib.request.urlopen(sys.argv[1], timeout=2)" "$URL" 2>/dev/null && break
  sleep 2
done

# Matikan screensaver/layar mati di sesi X11 (diabaikan bila tidak tersedia)
command -v xset >/dev/null && { xset s off; xset -dpms; xset s noblank; } 2>/dev/null

for b in google-chrome google-chrome-stable chromium chromium-browser; do
  if command -v "$b" >/dev/null; then
    exec "$b" --kiosk --noerrdialogs --disable-session-crashed-bubble --no-first-run \
      --password-store=basic --user-data-dir="$HOME/pis-display" "$URL"  # bukan folder tersembunyi: Chromium snap tidak bisa menulis ke sana
  fi
done

command -v firefox >/dev/null && exec firefox --kiosk "$URL"
echo "Tidak ada Chrome/Chromium/Firefox. Pasang dengan: sudo snap install chromium"
exit 1
