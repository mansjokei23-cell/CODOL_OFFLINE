# Muestra intro.mp4 a pantalla completa. Cualquier tecla o clic lo salta.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
$w = New-Object Windows.Window
$w.Title = 'CODOL'; $w.WindowStyle = 'None'; $w.ResizeMode = 'NoResize'; $w.WindowState = 'Maximized'; $w.Topmost = $true; $w.ShowInTaskbar = $false; $w.Background = [Windows.Media.Brushes]::Black; $w.Cursor = [Windows.Input.Cursors]::None
$g = New-Object Windows.Controls.Grid
$m = New-Object Windows.Controls.MediaElement; $m.LoadedBehavior = 'Manual'; $m.UnloadedBehavior = 'Close'; $m.Stretch = 'Uniform'; $m.Volume = 0.8
$m.Source = New-Object Uri((Join-Path $PSScriptRoot 'intro.mp4'))
$t = New-Object Windows.Controls.TextBlock; $t.Text = 'Pulsa una tecla para saltar'; $t.Foreground = [Windows.Media.Brushes]::White; $t.Opacity = 0.55; $t.FontSize = 16; $t.HorizontalAlignment = 'Right'; $t.VerticalAlignment = 'Bottom'; $t.Margin = New-Object Windows.Thickness(0, 0, 30, 24)
[void]$g.Children.Add($m); [void]$g.Children.Add($t); $w.Content = $g
$script:abrio = $false; $desde = Get-Date
$m.Add_MediaOpened({ $script:abrio = $true })
$m.Add_MediaEnded({ $w.Close() }); $m.Add_MediaFailed({ $w.Close() })
$w.Add_KeyDown({ $w.Close() }); $w.Add_MouseDown({ if (((Get-Date) - $desde).TotalSeconds -gt 1) { $w.Close() } })
$r = New-Object Windows.Threading.DispatcherTimer; $r.Interval = [TimeSpan]::FromSeconds(1)
$r.Add_Tick({ $s = ((Get-Date) - $desde).TotalSeconds; if ((-not $script:abrio -and $s -gt 8) -or $s -gt 50) { $w.Close() } })
$w.Add_Loaded({ $m.Play(); $r.Start(); [void]$w.Activate(); [void]$w.Focus() })
[void]$w.ShowDialog()
