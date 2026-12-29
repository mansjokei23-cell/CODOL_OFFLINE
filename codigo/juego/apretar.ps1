param([long]$Ventana)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
$visto = @{}; $pagina = $false; $fin = (Get-Date).AddSeconds(17)
$registro = Join-Path $PSScriptRoot 'ventana_ember.txt'
Set-Content -LiteralPath $registro -Encoding UTF8 -Value ('Intento ' + (Get-Date -Format 'HH:mm:ss'))
$jugar = '^(Iniciar juego|Jugar|Start game|Launch game|Play|' + (-join [char[]](0x5F00, 0x59CB, 0x6E38, 0x620F)) + '|' + (-join [char[]](0x542F, 0x52A8, 0x6E38, 0x620F)) + ')$'
$ir = '^(Sin conexi.n|Offline|' + (-join [char[]](0x79BB, 0x7EBF)) + '.{0,2})$'
$esBoton = New-Object Windows.Automation.PropertyCondition([Windows.Automation.AutomationElement]::ControlTypeProperty, [Windows.Automation.ControlType]::Button)
while ((Get-Date) -lt $fin) {
  try {
    $r = [Windows.Automation.AutomationElement]::FromHandle([IntPtr]$Ventana)
    $ini = $null; $nav = $null
    foreach ($e in $r.FindAll([Windows.Automation.TreeScope]::Descendants, $esBoton)) {
      $n = $e.Current.Name; if (-not $n) { continue }
      $a = $e.Current.IsEnabled; $c = $n -replace '^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$', ''
      if ($visto[$c] -ne "$a") { $visto[$c] = "$a"; Add-Content -LiteralPath $registro -Encoding UTF8 -Value "activo=$a  $n" }
      if ($c -match $jugar) { $ini = $e } elseif ($c -match $ir) { $nav = $e }
    }
    if ($ini) {
      if ($ini.Current.IsEnabled) { $ini.GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke(); Add-Content -LiteralPath $registro -Encoding UTF8 -Value 'APRETADO'; exit 10 }
    } elseif ($nav -and -not $pagina -and $nav.Current.IsEnabled) { $pagina = $true; $nav.GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke() }
  } catch { Add-Content -LiteralPath $registro -Encoding UTF8 -Value ('error: ' + $_.Exception.Message) }
  Start-Sleep -Milliseconds 500
}
exit 0
