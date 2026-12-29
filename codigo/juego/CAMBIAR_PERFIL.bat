@echo off
title Cambiar perfil de CODOL
echo  Cierra el juego antes de seguir.
del "%~dp0HISTORIA_PRUEBA\partida\perfil_listo.txt" 2>nul
start "" /min powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0HISTORIA_PRUEBA\historia.ps1" -Directo
