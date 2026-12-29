param([string]$Raiz = (Split-Path -Parent $PSScriptRoot), [string]$Proceso = 'codol_dedrun', [int]$Segundos = 0, [switch]$SinEmber, [switch]$Directo, [string]$Menu = (Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) 'CODOL 3.19.26.22\Addons\custom_codo.gfx'))
$ErrorActionPreference = 'Stop'
$dest = Join-Path $Raiz 'managed\program\local-platform\content\native-scripts\survival\maps\mp'
$orig = Join-Path $PSScriptRoot 'originales'
$nuev = Join-Path $PSScriptRoot 'nuevos'
$log  = Join-Path $PSScriptRoot 'registro.txt'
function Nota($t) { $l = '{0:HH:mm:ss.fff}  {1}' -f (Get-Date), $t; Add-Content -LiteralPath $log -Value $l; Write-Host $l }

# Instalacion definitiva: instalado.txt dice donde esta el menu del juego.
$inst = Join-Path $PSScriptRoot 'instalado.txt'; $instalado = Test-Path -LiteralPath $inst
if ($instalado) { $Menu = (Get-Content -LiteralPath $inst -Encoding UTF8 | Select-Object -First 1).Trim() }
if (-not $instalado -and (Split-Path -Leaf $Raiz) -ne 'EmberForge_PRUEBA') { Write-Host 'Este boton solo funciona dentro de EmberForge_PRUEBA.'; exit 1 }
if (-not (Test-Path -LiteralPath $dest)) { Write-Host 'No encuentro los guiones de Ember.'; exit 1 }

$lista = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'huellas.txt') | Where-Object { $_ } | ForEach-Object { $p = $_ -split ' ', 2; [pscustomobject]@{ Huella = $p[0]; Nombre = $p[1] } }
foreach ($f in $lista) {
  if ((Get-FileHash -LiteralPath (Join-Path $orig $f.Nombre) -Algorithm SHA256).Hash -ne $f.Huella) { Write-Host "Copia original danada: $($f.Nombre)"; exit 1 }
}
function Poner($desde) { foreach ($f in $lista) { Copy-Item -LiteralPath (Join-Path $desde $f.Nombre) -Destination (Join-Path $dest $f.Nombre) -Force } }
function Restaurar {
  for ($i = 0; $i -lt 20; $i++) {
    try {
      Poner $orig
      $mal = @($lista | Where-Object { (Get-FileHash -LiteralPath (Join-Path $dest $_.Nombre) -Algorithm SHA256).Hash -ne $_.Huella })
      if ($mal.Count -eq 0) { return $true }
    } catch { }
    Start-Sleep -Milliseconds 250
  }
  return $false
}
# Solo cuenta el servidor de partidas de ESTA copia, no el de EmberForge normal.
function Partidas {
  @(Get-Process -Name $Proceso -ErrorAction SilentlyContinue | Where-Object { $_.Path -and $_.Path.StartsWith($Raiz, [StringComparison]::OrdinalIgnoreCase) } | ForEach-Object { $_.Id })
}

# Menu: pone 'Zona del accidente' en Campana mientras juegas y luego deja el tuyo.
$hOrig = '1e82adfd7620e5eef90884eef0fd11e1f2c96ae5a9f9efe10201f3d57cf9e37f'; $hNuevo = '6ac5b365f7f234df9ffae6f20e0dcd5738ea4a4cdb1cccab8c451d4518b5089d'; $hPrevio = @('9c1683e5bc0cc989b9a3cf80ee4b21bad6e4274752c4f26a56ee3af17dece183', '7ef427739125cde03f0d7dbafe3082e39b0415c1afcd4d4b61874cad3b5735f7', '849b361a7cb82fd0f674b0a9dba9d2d22f556bf94ed5caeeea1ec669bee57dcd')
# Los dos cambios anteriores iban a otro archivo; si alguno quedo puesto, se devuelve el original.
$viejo = Join-Path (Split-Path -Parent $Menu) 'custom_ember_nuevo.gfx'; $hAntes = @('4e209c4f29bae06e8bc716c1e2cfd7cec4c9ebd553727ce6546df855902484bd', '62b609d14a0dd3bc94d7f44626b76e8dd40b9db6f96d39690d3fc1f5bbc68cb9')
function HuellaMenu { (Get-FileHash -LiteralPath $Menu -Algorithm SHA256).Hash.ToLower() }
# Guarda tu menu y crea el de Campana a partir de el (solo cambia un trozo).
function PrepararMenu {
  $o = Join-Path $PSScriptRoot 'menu\codo_original.gfx'; $c = Join-Path $PSScriptRoot 'menu\codo_campana.gfx'
  function HuellaDe($p) { if (Test-Path -LiteralPath $p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash.ToLower() } else { '' } }
  if ((HuellaDe $o) -ne $hOrig) {
    if ((HuellaMenu) -ne $hOrig) { return $false }
    Copy-Item -LiteralPath $Menu -Destination $o -Force
    if ((HuellaDe $o) -ne $hOrig) { return $false }
  }
  if ((HuellaDe $c) -ne $hNuevo) {
    $a = [IO.File]::ReadAllBytes($o); $m = [IO.File]::ReadAllBytes((Join-Path $PSScriptRoot 'menu\codo_parche.bin'))
    $ini = 22113244; $cola = 424411
    $n = New-Object byte[] ($ini + $m.Length + $cola)
    [Array]::Copy($a, 0, $n, 0, $ini); [Array]::Copy($m, 0, $n, $ini, $m.Length); [Array]::Copy($a, $a.Length - $cola, $n, $ini + $m.Length, $cola)
    [Array]::Copy([BitConverter]::GetBytes([int]$n.Length), 0, $n, 4, 4)
    [IO.File]::WriteAllBytes($c, $n)
  }
  return ((HuellaDe $c) -eq $hNuevo)
}
function MenuCampana {
  try {
    if (-not (Test-Path -LiteralPath $Menu)) { Nota 'Menu: no lo encuentro. Entra por Supervivencia.'; return }
    $h = HuellaMenu
    if ($h -eq $hNuevo) { Nota 'Menu de Campana listo.'; return }
    if ($h -ne $hOrig) { Nota 'Menu: tu menu cambio desde que hice esto, no lo toco. Entra por Supervivencia.'; return }
    if (-not (PrepararMenu)) { Nota 'Menu: no pude preparar el nuevo, dejo el tuyo. Entra por Supervivencia.'; return }
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'menu\codo_campana.gfx') -Destination $Menu -Force
    if ((HuellaMenu) -eq $hNuevo) { Nota 'Menu de Campana listo.' } else { Nota 'Menu: la copia salio mal, dejo el tuyo.'; Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'menu\codo_original.gfx') -Destination $Menu -Force }
  } catch { Nota "Menu: no pude cambiarlo ($($_.Exception.Message))" }
}
function MenuOriginal {
  try {
    if ((Test-Path -LiteralPath $viejo) -and $hAntes -contains (Get-FileHash -LiteralPath $viejo -Algorithm SHA256).Hash.ToLower()) { Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'menu\menu_original.gfx') -Destination $viejo -Force }
    if ((Test-Path -LiteralPath $Menu) -and ((@($hNuevo) + $hPrevio) -contains (HuellaMenu))) {
      Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'menu\codo_original.gfx') -Destination $Menu -Force; Nota 'Tu menu original de vuelta.'
    }
  } catch { Nota 'Aviso: no pude devolver tu menu. Abre y cierra este boton otra vez con el juego cerrado.' }
}

# Busca en el registro de Ember si la partida ejecuto nuestro guion.
function Resultado($desdeHora) {
  $base = Join-Path $Raiz 'managed\runtime\offline-runs'
  $r = @(Get-ChildItem -LiteralPath $base -Recurse -Filter 'stderr.jsonl' -File -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -ge $desdeHora } | Sort-Object LastWriteTime -Descending)
  if ($r.Count -eq 0) { Nota 'RESULTADO: no encontre el registro de la partida.'; return }
  $m = @(Select-String -LiteralPath $r[0].FullName -Pattern 'HISTORIA_MISION: (\w+)' -AllMatches | ForEach-Object { $_.Matches } | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique)
  if ($m.Count) { Nota ('RESULTADO: pasos de la mision completados: ' + ($m -join ', ')) } else { Nota 'RESULTADO: la mision no se activo. Entra a Campana, Zona del accidente.' }
}


# --- Modo directo: un solo icono abre el juego; la ventana de Ember queda oculta ---
$script:juegoVisto = $false; $script:sinJuego = $null; $script:cierre = $null; $script:apretado = $null; $script:cartel = $null; $script:rendido = $false; $script:navego = $false
$script:inicio = Get-Date; $script:anotado = @{}
if ($Directo) {
  Add-Type -AssemblyName System.Windows.Forms, System.Drawing
  Add-Type -Namespace Hist -Name Win -MemberDefinition @"
[DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int w, int t, uint f);
[DllImport("user32.dll", EntryPoint="ShowWindowAsync")] public static extern bool ShowWindow(IntPtr h, int c);
[DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
[DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
[DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr h, int i);
[DllImport("user32.dll")] public static extern int SetWindowLong(IntPtr h, int i, int v);
"@
}
function Cartel($texto) {
  if (-not $script:cartel) {
    $f = New-Object Windows.Forms.Form; $f.FormBorderStyle = 'None'; $f.StartPosition = 'CenterScreen'; $f.AutoScaleMode = 'None'; $f.ClientSize = New-Object Drawing.Size(620, 148); $f.BackColor = [Drawing.Color]::Black; $f.TopMost = $true; $f.ShowInTaskbar = $false
    $png = Join-Path $PSScriptRoot 'cargando.png'
    if (Test-Path -LiteralPath $png) { $f.BackgroundImage = New-Object Drawing.Bitmap($png); $f.BackgroundImageLayout = 'Stretch' }
    $e = New-Object Windows.Forms.Label; $e.Name = 'estado'; $e.AutoSize = $false; $e.BackColor = [Drawing.Color]::Black; $e.ForeColor = [Drawing.Color]::White; $e.Font = New-Object Drawing.Font('Arial', 14, [Drawing.FontStyle]::Regular, [Drawing.GraphicsUnit]::Pixel); $e.TextAlign = 'MiddleLeft'; $e.SetBounds(498, 114, 116, 26)
    $db = [Windows.Forms.Control].GetProperty('DoubleBuffered', [Reflection.BindingFlags]'Instance,NonPublic'); $db.SetValue($f, $true, $null); $db.SetValue($e, $true, $null)
    $p = New-Object Windows.Forms.Label; $p.Name = 'permiso'; $p.AutoSize = $false; $p.Visible = $false; $p.BackColor = [Drawing.Color]::Black; $p.ForeColor = [Drawing.Color]::FromArgb(255, 200, 60); $p.Font = New-Object Drawing.Font('Arial', 13, [Drawing.FontStyle]::Bold, [Drawing.GraphicsUnit]::Pixel); $p.TextAlign = 'MiddleLeft'; $p.SetBounds(436, 44, 178, 52); $p.Text = 'Si Windows pide permiso, dale a S' + [char]0xED + '.'
    $f.Controls.Add($p); $f.Controls.Add($e); $f.Show(); $f.Update(); $script:cartel = $f
  }
  $e = $script:cartel.Controls['estado']; if ($e.Text -ne $texto) { $e.Text = $texto; $e.Update() }; [Windows.Forms.Application]::DoEvents()
}
function Cartel2 { if ($Directo) { Cartel 'CARGANDO...' } }
function QuitarCartel { if ($script:cartel) { $script:cartel.Close(); $script:cartel = $null; [Windows.Forms.Application]::DoEvents() } }
function Aviso($texto) { if ($Directo) { QuitarCartel; [void][Windows.Forms.MessageBox]::Show($texto, 'CODOL') } }
function VentanaEmber {
  Get-Process -Name 'codol-launcher' -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 -and $_.Path -and $_.Path.StartsWith($Raiz, [StringComparison]::OrdinalIgnoreCase) } | Select-Object -First 1
}
function MostrarEmber($h) {
  $x = [Hist.Win]::GetWindowLong($h, -20); [void][Hist.Win]::ShowWindow($h, 0); [void][Hist.Win]::SetWindowLong($h, -20, ($x -band (-bnot 0x80)))
  [void][Hist.Win]::SetWindowPos($h, [IntPtr]::Zero, 80, 60, 0, 0, 0x4001); [void][Hist.Win]::ShowWindow($h, 5)
}
function EsconderEmber($h) {
  if ($script:escondida -eq $h) { return }
  $script:escondida = $h; $x = [Hist.Win]::GetWindowLong($h, -20)
  [void][Hist.Win]::ShowWindow($h, 0); [void][Hist.Win]::SetWindowLong($h, -20, ($x -bor 0x80)); [void][Hist.Win]::SetWindowPos($h, [IntPtr]::Zero, -12000, 0, 0, 0, 0x4015); [void][Hist.Win]::ShowWindow($h, 4)
}
$script:escondida = $null; $script:ayudante = $null; $script:ayudanteDesde = $null; $script:puntos = 0
# Aprieta "Iniciar juego" con un ayudante aparte: si se cuelga, se cierra y se repite.
function Apretar($h) {
  $a = $script:ayudante
  if ($a) {
    if ($a.HasExited) { $script:ayudante = $null; if ($a.ExitCode -eq 10) { return 'jugar' } }
    elseif (((Get-Date) - $script:ayudanteDesde).TotalSeconds -gt 20) { Nota 'Directo: el ayudante se colgo, repito.'; try { $a.Kill() } catch { }; $script:ayudante = $null }
    return ''
  }
  $script:ayudanteDesde = Get-Date
  $script:ayudante = Start-Process -FilePath (Get-Process -Id $PID).Path -WindowStyle Hidden -PassThru -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -File "' + (Join-Path $PSScriptRoot 'apretar.ps1') + '" -Ventana ' + $h.ToInt64())
  [void]$script:ayudante.Handle
  return ''
}
# Cierra lo que haya quedado escondido de un intento anterior (solo de esta copia y sin el juego abierto).
function LimpiarAnterior {
  if (Get-Process -Name 'codol1649370-compatible' -ErrorAction SilentlyContinue) { return }
  Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" -ErrorAction SilentlyContinue | Where-Object { $_.ProcessId -ne $PID -and $_.CommandLine -and $_.CommandLine -like "*$PSScriptRoot\historia.ps1*" } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
  $limite = (Get-Date).AddSeconds(20)
  while ($true) {
    $l = @(Get-Process -Name 'codol-launcher' -ErrorAction SilentlyContinue | Where-Object { $_.Path -and $_.Path.StartsWith($Raiz + '\', [StringComparison]::OrdinalIgnoreCase) })
    if ($l.Count -eq 0) { return }
    if ((Get-Date) -gt $limite) { $l | Stop-Process -Force -ErrorAction SilentlyContinue; Start-Sleep -Seconds 2; return }
    $l | Where-Object { $_.MainWindowHandle -ne 0 } | ForEach-Object { [void][Hist.Win]::PostMessage($_.MainWindowHandle, 0x10, [IntPtr]::Zero, [IntPtr]::Zero) }
    Start-Sleep -Milliseconds 700
  }
}
# Dos partidas propias de esta copia: desde cero y todo desbloqueado. La de EmberForge normal no se toca.
$script:Partidas2 = @(
  [pscustomobject]@{ Id = 'c0d01000-0000-4000-8000-000000000001'; Nombre = 'Desde cero'; Base = 'partida_nueva.sqlite'; Nivel = 1; Objetos = 70 },
  [pscustomobject]@{ Id = 'c0d01000-0000-4000-8000-000000000002'; Nombre = 'Todo desbloqueado'; Base = 'partida_todo.sqlite'; Nivel = 70; Objetos = 10030 })
$script:lib = Join-Path $Raiz 'managed\data\launcher.local.library.json'
function LeerLib { [IO.File]::ReadAllText($script:lib) | ConvertFrom-Json }
function EscribirLib($j) {
  $r = Join-Path $PSScriptRoot 'partida\library_antes.json'; if (-not (Test-Path -LiteralPath $r)) { Copy-Item -LiteralPath $script:lib -Destination $r }
  [IO.File]::WriteAllText($script:lib, ($j | ConvertTo-Json -Depth 30), (New-Object Text.UTF8Encoding($false)))
}
function BaseDe($p) { Join-Path $Raiz "managed\data\offline-saves\$($p.Id)\profile.sqlite" }
function PonerPartida([bool]$todo) {
  $p = $script:Partidas2[[int]$todo]; $bd = BaseDe $p; $j = LeerLib
  if (-not (Test-Path -LiteralPath $bd)) {
    [void](New-Item -ItemType Directory -Path (Split-Path -Parent $bd) -Force)
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot "partida\$($p.Base)") -Destination $bd
  }
  if (-not @($j.saves | Where-Object { $_.id -eq $p.Id }).Count) {
    $vieja = @($j.saves | Where-Object { $_.id -eq $j.selected_save })[0]
    if (-not $vieja) { throw 'no encontre una partida de Ember para copiar' }
    $n = $vieja | ConvertTo-Json -Depth 30 | ConvertFrom-Json
    $n.id = $p.Id; $n.name = $p.Nombre; $n.save_root = Split-Path -Parent $bd
    if ($n.summary -and $n.summary.summary) {
      $q = $n.summary.summary; $q.character_id = 545; $q.experience = 0; $q.rank = $p.Nivel; $q.prestige = 0; $q.inventory_count = $p.Objetos; $q.nickname = $null; $q.wallets = @(@(1, 518715), @(2, 448924))
    }
    $j.saves = @($j.saves) + $n
  }
  $j.selected_save = $p.Id; EscribirLib $j; Nota "Partida: $($p.Nombre)."
  return $bd
}
# El juego siempre abre a pantalla completa, con la resolucion del monitor.
function PantallaCompleta {
  $j = LeerLib; $v = @($j.saves | Where-Object { $_.id -eq $j.selected_save })[0]
  if (-not $v -or @($script:Partidas2 | Where-Object { $_.Id -eq $v.id }).Count -eq 0) { return }
  if ($v.display -and $v.display.mode -eq 'borderless' -and $null -eq $v.display.resolution) { return }
  if ($v.display) { $v.display.mode = 'borderless'; $v.display.resolution = $null } else { $v | Add-Member -NotePropertyName display -NotePropertyValue ([pscustomobject]@{ mode = 'borderless'; resolution = $null }) -Force }
  EscribirLib $j; Nota 'Pantalla: completa.'
}
function DatosPC {
  try {
    $g = @(Get-CimInstance Win32_VideoController | Sort-Object { [double]$_.AdapterRAM } -Descending)
    $m = @($g | Where-Object { $_.CurrentHorizontalResolution })[0]
    $ram = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
    $t = "$($g[0].Name)  -  $ram GB"; if ($m) { $t += "  -  $($m.CurrentHorizontalResolution)x$($m.CurrentVerticalResolution)" }
    return $t
  } catch { return 'No pude leer los datos' }
}
# --- Crear perfil: la primera vez pide el nombre del jugador y si quiere el tutorial ---
function BaseLista {
  if ('Hist.Db' -as [type]) { return }
  Add-Type -TypeDefinition @"
using System; using System.Text; using System.Runtime.InteropServices;
namespace Hist { public static class Db {
  const string L = "winsqlite3.dll";
  [DllImport(L)] static extern int sqlite3_open_v2(byte[] f, out IntPtr d, int fl, IntPtr v);
  [DllImport(L)] static extern int sqlite3_close(IntPtr d);
  [DllImport(L)] static extern int sqlite3_busy_timeout(IntPtr d, int ms);
  [DllImport(L)] static extern int sqlite3_prepare_v2(IntPtr d, byte[] q, int n, out IntPtr s, IntPtr t);
  [DllImport(L)] static extern int sqlite3_step(IntPtr s);
  [DllImport(L)] static extern int sqlite3_column_int(IntPtr s, int i);
  [DllImport(L)] static extern IntPtr sqlite3_column_text(IntPtr s, int i);
  public static string Texto = "";
  [DllImport(L)] static extern int sqlite3_finalize(IntPtr s);
  static byte[] U(string x) { return Encoding.UTF8.GetBytes(x + "\0"); }
  public static int Run(string path, string[] sql) {
    IntPtr d; int r = sqlite3_open_v2(U(path), out d, 2, IntPtr.Zero);
    try {
      if (r != 0) throw new Exception("abrir " + r);
      sqlite3_busy_timeout(d, 3000); int v = 0;
      foreach (string q in sql) {
        IntPtr s; r = sqlite3_prepare_v2(d, U(q), -1, out s, IntPtr.Zero); if (r != 0) throw new Exception("preparar " + r);
        r = sqlite3_step(s); if (r == 100) { IntPtr x = sqlite3_column_text(s, 0); Texto = x == IntPtr.Zero ? "" : Marshal.PtrToStringAnsi(x); v = sqlite3_column_int(s, 0); } sqlite3_finalize(s); if (r != 100 && r != 101) throw new Exception("ejecutar " + r);
      }
      return v;
    } finally { sqlite3_close(d); }
  } } }
"@
}
function GuardarPerfil($bd, $nombre, [bool]$tutorial) {
  if ($nombre -notmatch '^[A-Za-z0-9_\-]{3,15}$') { throw 'nombre no valido' }
  $q = @('BEGIN IMMEDIATE',
    "INSERT OR REPLACE INTO player_files(account_id,build_id,context_key,filename,revision,content,updated_at_unix_seconds) SELECT account_id,'1604220',CAST('local-profile' AS BLOB),'display-name',1,CAST('$nombre' AS BLOB),CAST(strftime('%s','now') AS INTEGER) FROM local_profile WHERE slot=1")
  if ($tutorial) { $q += 'UPDATE player_lobby_state SET tutorial_flags=0,tutorial_experience_choice=0' } else { $q += 'UPDATE player_lobby_state SET tutorial_flags=15,tutorial_experience_choice=2' }
  [void][Hist.Db]::Run($bd, [string[]]($q + 'COMMIT'))
}
# Devuelve $false si el jugador elige SALIR.
function CrearPerfil {
  $marca = Join-Path $PSScriptRoot 'partida\perfil_listo.txt'
  if (Test-Path -LiteralPath $marca) { return $true }
  BaseLista
  if (-not ('Hist.Perfil' -as [type])) { Add-Type -Path (Join-Path $PSScriptRoot 'perfil.cs') -ReferencedAssemblies System.Windows.Forms, System.Drawing }
  $nombre = ''; $todo = $false
  $antes = @($script:Partidas2 | Where-Object { $_.Id -eq (LeerLib).selected_save })[0]
  if ($antes -and (Test-Path -LiteralPath (BaseDe $antes))) {
    $todo = $antes.Nivel -eq 70; [Hist.Db]::Texto = ''
    try { [void][Hist.Db]::Run((BaseDe $antes), [string[]]@("SELECT CAST(content AS TEXT) FROM player_files WHERE filename='display-name'")); $nombre = [Hist.Db]::Texto } catch { }
  }
  $pc = DatosPC; Nota "PC: $pc"
  QuitarCartel
  $f = New-Object Hist.Perfil((Join-Path $PSScriptRoot 'logo.png'), $nombre, $todo, $pc)
  $ok = $f.ShowDialog(); $nombre = $f.Nombre; $todo = $f.Todo; $tut = $f.Tutorial; $f.Dispose()
  if ($ok -ne 'OK') { return $false }
  Cartel 'CARGANDO...'
  $bd = PonerPartida $todo
  GuardarPerfil $bd $nombre $tut
  Set-Content -LiteralPath $marca -Value ('modo=' + [int]$todo) -Encoding ASCII
  Nota "Perfil: listo (todo desbloqueado: $todo, tutorial: $tut)."
  return $true
}
# Codigo de error si Ember aviso que el juego no arranco despues de apretar el boton.
function FalloEmber {
  $f = Join-Path $Raiz 'managed\data\launcher-logs\last-failure.json'
  if (-not (Test-Path -LiteralPath $f) -or (Get-Item -LiteralPath $f).LastWriteTime -le $script:apretado) { return '' }
  try { $j = [IO.File]::ReadAllText($f) | ConvertFrom-Json; if ($j.ok -eq $false) { return "$($j.code)" } } catch { }
  return ''
}
function PasoDirecto {
  if ($script:cartel) { $script:puntos = ($script:puntos + 1) % 5; Cartel ('CARGANDO' + ('.' * $script:puntos)) }
  $j = Get-Process -Name 'codol1649370-compatible' -ErrorAction SilentlyContinue | Select-Object -First 1
  $v = VentanaEmber
  if ($j) {
    $script:sinJuego = $null
    if (-not $script:juegoVisto) { $script:juegoVisto = $true; Nota 'Directo: juego abierto.' }
    if ($j.MainWindowHandle -ne 0) { QuitarCartel }
    if ($v -and -not $script:rendido) { EsconderEmber $v.MainWindowHandle }
    return
  }
  if ($script:juegoVisto) {
    if (-not $script:sinJuego) { $script:sinJuego = Get-Date }
    $s = ((Get-Date) - $script:sinJuego).TotalSeconds
    if ($s -ge 8 -and $v -and -not $script:cierre) { $script:cierre = Get-Date; Nota 'Directo: juego cerrado, cierro Ember.'; [void][Hist.Win]::PostMessage($v.MainWindowHandle, 0x10, [IntPtr]::Zero, [IntPtr]::Zero) }
    if ($script:cierre -and $v -and -not $script:rendido -and ((Get-Date) - $script:cierre).TotalSeconds -ge 25) { $script:rendido = $true; Nota 'Directo: Ember pide algo para cerrar, muestro su ventana.'; MostrarEmber $v.MainWindowHandle }
    return
  }
  if ($script:rendido -or -not $v) { return }
  EsconderEmber $v.MainWindowHandle
  $t = ((Get-Date) - $script:inicio).TotalSeconds
  if (-not $script:apretado) {
    try { if ((Apretar $v.MainWindowHandle) -eq 'jugar') { $script:apretado = Get-Date; Nota 'Directo: boton de iniciar apretado.'; if ($script:cartel) { $script:cartel.Controls['permiso'].Visible = $true }; [void][Hist.Win]::SetForegroundWindow($v.MainWindowHandle) } } catch { if (-not $script:anotado['error']) { $script:anotado['error'] = $true; Nota "Directo: $($_.Exception.Message)" } }
  }
  if ($script:apretado) {
    $fallo = FalloEmber
    if ($fallo) {
      Nota "Directo: Ember no abrio el juego ($($fallo.Split(':')[0]))."; QuitarCartel
      if ($fallo -like 'ORIGINAL_UAC_CANCELLED*') {
        $otra = [Windows.Forms.MessageBox]::Show(('Windows pidio permiso para abrir el juego y no se acepto.' + [Environment]::NewLine + [Environment]::NewLine + 'Dale a Reintentar y, cuando Windows pregunte, elige S' + [char]0xED + '.'), 'CODOL', 'RetryCancel', 'Information')
        if ($otra -eq 'Retry') { $script:apretado = $null; $script:ayudante = $null; $script:inicio = Get-Date; Cartel 'CARGANDO...' }
        else { $script:rendido = $true; [void][Hist.Win]::PostMessage($v.MainWindowHandle, 0x10, [IntPtr]::Zero, [IntPtr]::Zero) }
      } else { $script:rendido = $true; MostrarEmber $v.MainWindowHandle; Aviso 'El juego no abrio. Te muestro la ventana de Ember con el motivo.' }
      return
    }
  }
  if ((-not $script:apretado -and $t -gt 75) -or ($script:apretado -and ((Get-Date) - $script:apretado).TotalSeconds -gt 150)) {
    $script:rendido = $true; Nota 'Directo: no pude abrir el juego solo, muestro la ventana de Ember.'; MostrarEmber $v.MainWindowHandle
    Aviso 'No pude abrir el juego solo. Te muestro la ventana de Ember: inicia el juego desde ahi.'
  }
}

$visto = $false; $rev = Get-Date; $puesto = $false; $error1 = $false; $hora = Get-Date
if ($Directo) {
  $video = Join-Path $PSScriptRoot 'intro.mp4'
  if ((Test-Path -LiteralPath $video) -and -not (Get-Process -Name 'codol1649370-compatible' -ErrorAction SilentlyContinue)) {
    try { $v = Start-Process -FilePath (Get-Process -Id $PID).Path -WindowStyle Hidden -PassThru -ArgumentList ('-NoProfile -STA -ExecutionPolicy Bypass -File "' + (Join-Path $PSScriptRoot 'intro.ps1') + '"'); if (-not $v.WaitForExit(60000)) { $v.Kill() } } catch { Nota "Video: no pude mostrarlo ($($_.Exception.Message))" }
  }
  Cartel 'CARGANDO...'; LimpiarAnterior
}
$script:candado = New-Object Threading.Mutex($false, 'Local\CodolHistoriaPrueba')
try { $libre = $script:candado.WaitOne(0) } catch [Threading.AbandonedMutexException] { $libre = $true }
if (-not $libre) { Write-Host 'CODOL ya esta abierto.'; Aviso 'CODOL ya esta abierto. Cierra el juego y espera unos segundos.'; exit 1 }
$paso = Get-Date
Nota '--- Inicio ---'
if (-not (Restaurar)) { Nota 'No pude dejar los guiones originales. Cierra Ember y vuelve a intentar.'; exit 1 }
try {
  MenuOriginal
  MenuCampana
  $corre = @(Get-Process -Name 'codol-launcher' -ErrorAction SilentlyContinue | Where-Object { $_.Path -and $_.Path.StartsWith($Raiz + '\', [StringComparison]::OrdinalIgnoreCase) }).Count
  $seguir = $true
  if ($corre) { Nota 'Partida: Ember ya estaba abierto, lo dejo para la proxima vez.' } else {
    try {
      if ($Directo) { $seguir = CrearPerfil } elseif (@($script:Partidas2 | Where-Object { $_.Id -eq (LeerLib).selected_save }).Count -eq 0) { [void](PonerPartida $false) }
      if ($seguir) { PantallaCompleta }
    } catch { Nota "Perfil: no pude prepararlo ($($_.Exception.Message))"; Cartel2 }
  }
  if (-not $seguir) { Nota 'Salir: no se abrio el juego.'; return }
  $script:inicio = Get-Date
  if (-not $SinEmber) {
    Start-Process -FilePath (Join-Path $Raiz 'managed\program\codol-launcher.exe') -WorkingDirectory (Join-Path $Raiz 'managed\program')
    Nota 'Ember abierto. No cierres esta ventana mientras juegas.'
  }
  $fin = if ($Segundos) { (Get-Date).AddSeconds($Segundos) } else { [datetime]::MaxValue }
  while ((Get-Date) -lt $fin) {
    $hay = (Partidas).Count -gt 0
    if ($hay -and -not $puesto -and -not $error1) {
      try { Poner $nuev; $puesto = $true; $hora = Get-Date; Nota 'Partida detectada: guion de prueba puesto.' }
      catch { $error1 = $true; Nota "No pude poner el guion: $($_.Exception.Message)"; [void](Restaurar) }
    }
    if (-not $hay) {
      if ($puesto) { if (Restaurar) { Nota 'Partida terminada: guiones originales de vuelta.'; $puesto = $false; Start-Sleep -Seconds 2; try { Resultado $hora } catch { Nota 'RESULTADO: no pude leer el registro.' } } else { Nota 'Aviso: no pude restaurar, reintento.' } }
      $error1 = $false
    }
    if (-not $SinEmber -and ((Get-Date) - $rev).TotalSeconds -ge 3) {
      $rev = Get-Date
      $abierto = @(Get-Process -Name 'codol-launcher','codol1649370-compatible' -ErrorAction SilentlyContinue).Count
      if ($abierto) { $visto = $true } elseif ($visto -and -not $puesto) { Nota 'Ember cerrado.'; break }
    }
    if ($Directo -and ((Get-Date) - $paso).TotalMilliseconds -ge 300) { $paso = Get-Date; PasoDirecto }
    Start-Sleep -Milliseconds 10
  }
} finally {
  if ($script:ayudante -and -not $script:ayudante.HasExited) { try { $script:ayudante.Kill() } catch { } }
  QuitarCartel
  MenuOriginal
  if (Restaurar) { Nota 'Guiones originales de vuelta.' } else { Nota 'AVISO: vuelve a abrir este boton para restaurar los guiones.' }
}
