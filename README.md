# zeby to uruchomić potrzeba

@echo off
chcp 65001 >nul
color 0A
mode con: cols=88 lines=28

if not exist "%~dp0dc_tool.ps1" (
  echo [BLAD] Nie znaleziono pliku dc_tool.ps1 w tym samym folderze!
  pause
  exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0dc_tool.ps1"
if errorlevel 1 (
  echo.
  echo [BLAD] Skrypt PowerShell zakonczyl sie bledem.
  pause
)



zapisz jako .bat
