@echo off
setlocal
cd /d "%~dp0"
if not exist prod.keys (
  echo Taruh file prod.keys dari konsol Anda sendiri di folder ini, lalu jalankan lagi.
  pause
  exit /b 1
)
if exist kerja rmdir /s /q kerja
mkdir kerja
for %%d in (exefs romfs control) do xcopy /e /i /q /y "bahan NSP\%%d" "kerja\%%d" >nul
"bahan NSP\alat\hacbrewpack.exe" -k prod.keys --titleid 01004342574e0000 --nologo --exefsdir kerja/exefs --romfsdir kerja/romfs --controldir kerja/control --ncadir kerja/nca --tempdir kerja/temp --backupdir kerja/backup --nspdir kerja/nsp > kerja\catatan.txt 2>&1
if exist kerja\nsp\01004342574e0000.nsp (
  move /y kerja\nsp\01004342574e0000.nsp "Countryball World [01004342574E0000][3.2.0].nsp" >nul
  rmdir /s /q kerja
  echo Selesai: "Countryball World [01004342574E0000][3.2.0].nsp"
) else (
  type kerja\catatan.txt
  echo GAGAL. Pesan di atas menjelaskan sebabnya.
)
pause
