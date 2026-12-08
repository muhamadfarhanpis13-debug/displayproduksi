@echo off
rem Membuka halaman Display layar penuh (mode kiosk) untuk monitor produksi.
rem Kalau ada layar kedua (TV, mode Extend / Win+P), Display dibuka di sana; kalau tidak, di layar utama.
rem Dijalankan otomatis oleh jalankan.bat dengan argumen "otomatis": tidak dibuka dobel, dan kalau hanya ada
rem satu layar, Display dibuka sebagai tab browser biasa supaya layar kerja tidak tertutup.
rem Untuk menutup: klik layar Display, lalu tekan Alt+F4.
rem Pakai 127.0.0.1, bukan localhost: di Windows localhost dicoba lewat IPv6 dulu sehingga pengecekan kehabisan waktu
set URL=http://127.0.0.1:5000/display?kiosk=1

rem Tunggu sampai server siap (maks. ~60 detik)
for /l %%i in (1,1,30) do (
  powershell -NoProfile -Command "try { Invoke-WebRequest -UseBasicParsing %URL% -TimeoutSec 2 | Out-Null; exit 0 } catch { exit 1 }" && goto buka
  timeout /t 2 /nobreak >nul
)
if "%~1"=="otomatis" exit /b 1

:buka
rem Cari posisi layar kedua
set POSISI=
for /f %%p in ('powershell -NoProfile -Command "Add-Type -AssemblyName System.Windows.Forms; $s = [Windows.Forms.Screen]::AllScreens | Where-Object { -not $_.Primary } | Select-Object -First 1; if ($s) { [string]($s.Bounds.X + 50) + [char]44 + ($s.Bounds.Y + 50) }"') do set POSISI=%%p

if not "%~1"=="otomatis" goto layarpenuh
if not defined POSISI (
  start "" "%URL%"
  exit /b 0
)
rem Sudah terbuka? Tidak perlu dibuka lagi (halamannya memuat ulang sendiri)
powershell -NoProfile -Command "$p = Get-CimInstance Win32_Process | Where-Object { $_.Name -in 'chrome.exe','msedge.exe' -and $_.CommandLine -match 'PIS-Display' }; foreach ($x in $p) { if ([int64](Get-Process -Id $x.ProcessId -ErrorAction SilentlyContinue).MainWindowHandle) { exit 0 } }; exit 1" && exit /b 0

:layarpenuh
if not defined POSISI set POSISI=0,0

set CHROME=%ProgramFiles%\Google\Chrome\Application\chrome.exe
if not exist "%CHROME%" set CHROME=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe
if not exist "%CHROME%" set CHROME=%LocalAppData%\Google\Chrome\Application\chrome.exe
if exist "%CHROME%" (
  start "" "%CHROME%" --kiosk --noerrdialogs --disable-session-crashed-bubble --no-first-run --window-position=%POSISI% --user-data-dir="%LocalAppData%\PIS-Display" %URL%
) else (
  start "" msedge --kiosk %URL% --edge-kiosk-type=fullscreen --kiosk-idle-timeout-minutes=0 --no-first-run --window-position=%POSISI% --user-data-dir="%LocalAppData%\PIS-Display-Edge"
)
