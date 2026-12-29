@echo off
title Call of Duty Online
powershell -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0HISTORIA_PRUEBA\instalador\asistente.ps1" -Modo crear -Origen "%~dp0."
