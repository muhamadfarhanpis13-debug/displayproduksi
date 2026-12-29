@echo off
rem Menjalankan Sistem Produksi Buku di http://localhost:5000
rem Taruh shortcut file ini di folder Startup (Win+R, shell:startup) agar jalan otomatis saat login.
cd /d "%~dp0"
title Sistem Produksi Buku
rem 0.0.0.0 = bisa dibuka dari PC lain di jaringan kantor. Hapus baris ini agar hanya bisa dari PC ini.
set HOST=0.0.0.0
rem Buka Display otomatis setelah server siap. Hapus baris ini kalau tidak diperlukan.
start "Display" /min cmd /c .\display-kiosk.bat otomatis
py app.py
if errorlevel 1 (
  echo.
  echo Gagal menjalankan. Pastikan Python terpasang dan sudah menjalankan:
  echo     py -m pip install -r requirements.txt
  pause
)
