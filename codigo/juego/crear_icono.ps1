param([string]$Escritorio = [Environment]::GetFolderPath('Desktop'))
$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
$juego = Join-Path (Split-Path -Parent $raiz) 'CODOL 3.19.26.22\CODOL_v3.19.26.22'
if ((Split-Path -Leaf $raiz) -ne 'EmberForge_PRUEBA' -or -not (Test-Path -LiteralPath (Join-Path $raiz 'managed\program\codol-launcher.exe'))) { Write-Host 'No encuentro Ember. Este archivo va dentro de EmberForge_PRUEBA.'; exit 1 }
if (-not (Test-Path -LiteralPath $juego)) { Write-Host 'No encuentro la carpeta del juego CODOL 3.19.26.22 al lado de EmberForge_PRUEBA.'; exit 1 }
$icono = Join-Path $raiz 'launcher-icon.ico'
$exe = Get-ChildItem -LiteralPath $juego -Filter 'codol*.exe' -File | Select-Object -First 1
if ($exe) { $icono = $exe.FullName }
$a = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $Escritorio 'CODOL.lnk'))
$a.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$a.Arguments = '-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + (Join-Path $PSScriptRoot 'historia.ps1') + '" -Directo'
$a.WorkingDirectory = $raiz; $a.IconLocation = "$icono,0"; $a.WindowStyle = 7; $a.Description = 'Call of Duty Online'
$a.Save()
Write-Host 'LISTO. En tu escritorio esta el icono CODOL.'
