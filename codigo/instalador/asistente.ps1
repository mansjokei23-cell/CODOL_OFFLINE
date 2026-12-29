param([string]$Modo = 'copia', [string]$Origen)
$ErrorActionPreference = 'Stop'
$Origen = [IO.Path]::GetFullPath($Origen).TrimEnd('\')
$reg = Join-Path $Origen 'instalador_registro.txt'
if ($Modo -eq 'quitar') { $reg = Join-Path $env:TEMP 'codol_desinstalar.txt' }
function Nota($t) { try { [IO.File]::AppendAllText($reg, (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + "  $t`r`n") } catch { } }
try {
  Write-Host ''; Write-Host '  Abriendo el asistente de Call of Duty Online...'; Write-Host '  No cierres esta ventana negra hasta terminar.'
  Nota "Inicio $Modo, PowerShell $($PSVersionTable.PSVersion), $($ExecutionContext.SessionState.LanguageMode)"
  Add-Type -AssemblyName System.Windows.Forms, System.Drawing
  Add-Type -Path (Join-Path $PSScriptRoot 'Instalar.cs') -ReferencedAssemblies System.Windows.Forms, System.Drawing -IgnoreWarnings
  Nota 'Compilado.'
  [Asistente]::Base = $PSScriptRoot; [Asistente]::Reg = $reg
  [Asistente]::Abrir($Modo, $Origen)
  Nota 'Cerrado.'
} catch {
  Nota "ERROR: $($_ | Out-String)"
  Write-Host ''; Write-Host '  NO SE PUDO ABRIR:' -ForegroundColor Red; Write-Host "  $($_.Exception.Message)"
  Write-Host ''; [void](Read-Host '  Saca una captura y pulsa Enter para cerrar')
}
