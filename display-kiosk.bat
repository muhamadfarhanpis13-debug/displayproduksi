@echo off
rem Membuka halaman Display layar penuh (mode kiosk) untuk monitor produksi.
rem Kalau ada layar kedua (TV, mode Extend / Win+P), Display dibuka di sana; kalau tidak, di layar utama.
rem Untuk menutup: klik layar Display, lalu tekan Alt+F4.
set URL=http://localhost:5000/display?kiosk=1

rem Tunggu sampai server siap (maks. ~60 detik)
for /l %%i in (1,1,30) do (
  powershell -NoProfile -Command "try { Invoke-WebRequest -UseBasicParsing %URL% -TimeoutSec 2 | Out-Null; exit 0 } catch { exit 1 }" && goto buka
  timeout /t 2 /nobreak >nul
)

:buka
rem Cari posisi layar kedua
set POSISI=0,0
for /f %%p in ('powershell -NoProfile -Command "Add-Type -AssemblyName System.Windows.Forms; $s = [Windows.Forms.Screen]::AllScreens | Where-Object { -not $_.Primary } | Select-Object -First 1; if ($s) { [string]($s.Bounds.X + 50) + [char]44 + ($s.Bounds.Y + 50) }"') do set POSISI=%%p

set CHROME=%ProgramFiles%\Google\Chrome\Application\chrome.exe
if not exist "%CHROME%" set CHROME=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe
if not exist "%CHROME%" set CHROME=%LocalAppData%\Google\Chrome\Application\chrome.exe
if exist "%CHROME%" (
  start "" "%CHROME%" --kiosk --noerrdialogs --disable-session-crashed-bubble --no-first-run --window-position=%POSISI% --user-data-dir="%LocalAppData%\PIS-Display" %URL%
) else (
  start "" msedge --kiosk %URL% --edge-kiosk-type=fullscreen --kiosk-idle-timeout-minutes=0 --no-first-run --window-position=%POSISI% --user-data-dir="%LocalAppData%\PIS-Display-Edge"
)
