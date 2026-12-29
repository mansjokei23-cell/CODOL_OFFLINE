# Ultimo paso del instalador: deja Ember apuntando a la carpeta nueva y crea los accesos.
param([string]$Destino, [string]$Cliente, [switch]$SinAccesos)
$ErrorActionPreference = 'Stop'
$sep = '\'
$srv = $Destino + $sep + 'Servidor'; $man = $srv + $sep + 'managed'; $his = $srv + $sep + 'HISTORIA_PRUEBA'
function Leer($p) { [IO.File]::ReadAllText($p) }
function Escribir($p, $t) { [IO.File]::WriteAllText($p, $t, (New-Object Text.UTF8Encoding($false))) }
function Compacto($t) {   # quita espacios fuera de las comillas, igual que lo guarda Ember
  $o = New-Object Text.StringBuilder; $c = $false; $e = $false
  foreach ($x in $t.ToCharArray()) {
    if ($c) { [void]$o.Append($x); if ($e) { $e = $false } elseif ($x -eq '\') { $e = $true } elseif ($x -eq '"') { $c = $false } }
    elseif ($x -eq '"') { $c = $true; [void]$o.Append($x) } elseif (-not [char]::IsWhiteSpace($x)) { [void]$o.Append($x) }
  }
  $o.ToString()
}
function EnJson($t) { $t.Replace('\', '\\') }
function Ruta($p) { if ($env:CODOL_PRUEBA) { $p.Replace('\', '/') } else { $p } }

$lib = "$man\data\launcher.local.library.json"; $j = Leer (Ruta $lib) | ConvertFrom-Json
$ins = @($j.installations | Where-Object { $_.id -eq $j.selected_installation })[0]
if (-not $ins) { throw 'Ember no tiene un juego elegido.' }
# 1. Pedido del cliente: mismas opciones, rutas nuevas, y el nombre con su huella
$viejo = Split-Path -Leaf ($ins.native_client_config.Replace('\', '/'))
$texto = Leer (Ruta "$man\runtime\requests\$viejo"); $r = ($texto | ConvertFrom-Json).request
$texto = $texto.Replace('"' + (EnJson $r.client_root) + '"', '"' + (EnJson $Cliente) + '"').Replace('"' + (EnJson $r.player_data_root), '"' + (EnJson $man))
$h = [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes((Compacto $texto)))).Replace('-', '').ToLower().Substring(0, 12)
$nuevo = ($viejo -replace '[0-9a-f]{12}\.json$', '') + "$h.json"
Get-ChildItem -LiteralPath (Ruta "$man\runtime\requests") -Filter 'compatible*.json' -File | Remove-Item -Force
Escribir (Ruta "$man\runtime\requests\$nuevo") $texto
$conf = "$man\runtime/requests\$nuevo"
# 2. Biblioteca de Ember: solo este juego y una partida desde cero
$ins.client_root = $Cliente; $ins.native_client_config = $conf
$g = $ins.game_translation
if ($g) {   # la traduccion lleva un nombre dentro: se cambia por 'Espanol' y se renueva su huella
  $dir = Ruta "$man\data\game-translations\$($ins.build_id)"; $b = Leer (Join-Path $dir "$($g.sha256).json")
  $m = [regex]::Match($b, '(?m)^\s{0,4}"name"\s*:\s*"((?:[^"\\]|\\.)*)"')
  if (-not $m.Success) { throw 'No reconozco el archivo de traduccion.' }
  $b = $b.Substring(0, $m.Groups[1].Index) + 'Espanol' + $b.Substring($m.Groups[1].Index + $m.Groups[1].Length)
  $by = (New-Object Text.UTF8Encoding($false)).GetBytes($b); $hs = [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($by)).Replace('-', '').ToLower()
  Get-ChildItem -LiteralPath $dir -Filter '*.json' -File | Remove-Item -Force
  [IO.File]::WriteAllBytes((Join-Path $dir "$hs.json"), $by); $g.name = 'Espanol'; $g.sha256 = $hs; $g.bytes = $by.Length
}
$j.installations = @($ins)
$p = @($j.saves | Where-Object { $_.id -eq $j.selected_save })[0]; if (-not $p) { $p = @($j.saves)[0] }
$id = 'c0d01000-0000-4000-8000-000000000001'; $p.id = $id; $p.name = 'Desde cero'; $p.save_root = "$man\data\offline-saves\$id"
if ($p.summary -and $p.summary.summary) { $p.summary.summary.nickname = $null; $p.summary.summary.rank = 1; $p.summary.summary.experience = 0 }
$j.saves = @($p); $j.selected_save = $id
Escribir (Ruta $lib) ($j | ConvertTo-Json -Depth 30)
$l = "$man\data\launcher.local.json"; $k = Leer (Ruta $l) | ConvertFrom-Json; $k.client_root = $Cliente; $k.native_client_config = $conf; Escribir (Ruta $l) ($k | ConvertTo-Json -Depth 30)
# 3. Donde esta el menu del juego
Escribir (Ruta "$his\instalado.txt") ((Split-Path -Parent $Cliente) + '\Addons\custom_codo.gfx')
if ($SinAccesos) { return }
# 4. Accesos, desinstalador y carpeta del servidor oculta
$sh = New-Object -ComObject WScript.Shell
foreach ($d in [Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs')) {
  $a = $sh.CreateShortcut((Join-Path $d 'CODOL.lnk')); $a.TargetPath = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
  $a.Arguments = '-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + $his + '\historia.ps1" -Directo'
  $a.WorkingDirectory = $Destino; $a.IconLocation = "$Cliente\codol1649370-compatible.exe,0"; $a.WindowStyle = 7; $a.Description = 'Call of Duty Online'; $a.Save()
}
$u = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\CODOL_Local'; [void](New-Item -Path $u -Force)
$v = @{ DisplayName = 'Call of Duty Online (sin conexion)'; DisplayIcon = "$Cliente\codol1649370-compatible.exe"; InstallLocation = $Destino; UninstallString = 'powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "' + $his + '\instalador\asistente.ps1" -Modo quitar -Origen "' + $Destino + '"'; DisplayVersion = '3.19.26.22'; Publisher = 'Copia personal' }
foreach ($n in $v.Keys) { Set-ItemProperty -Path $u -Name $n -Value $v[$n] }
(Get-Item -LiteralPath $srv -Force).Attributes = 'Directory, Hidden'
