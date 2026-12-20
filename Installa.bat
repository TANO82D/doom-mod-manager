@echo off
title DOOM Mod Manager - installazione
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0installer\Installa.ps1" %*
if errorlevel 1 (
  echo.
  echo Installazione non riuscita: leggi il messaggio qui sopra.
  pause
)
