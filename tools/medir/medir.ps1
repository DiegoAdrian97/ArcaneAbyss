# Abre el juego en modo medicion y le suma al informe la RAM y VRAM reales (el juego no puede leer su propia RAM).
# detalle.log guarda cuanto tarda cada parte del dibujo en esta placa.
$dir = (Get-ItemProperty 'HKCU:\Software\ArcaneAbyss' -ErrorAction SilentlyContinue).InstallDir
if (-not $dir) { $dir = "$env:LOCALAPPDATA\Programs\Arcane Abyss" }
$exe = Join-Path $dir 'ArcaneAbyss.exe'
if (-not (Test-Path $exe)) { Write-Host 'Primero instala el juego.'; exit 1 }
if (Get-Process ArcaneAbyss -ErrorAction SilentlyContinue) { Write-Host 'Cerra el juego y volve a probar.'; exit 1 }
$informe = Join-Path $PSScriptRoot 'rendimiento.txt'
$detalle = Join-Path $PSScriptRoot 'detalle.log'
# El informe anterior se guarda con su fecha: el juego compara contra el de la version anterior.
if (Test-Path $informe) { Move-Item $informe (Join-Path $PSScriptRoot ('rendimiento_{0:yyyyMMdd-HHmmss}.txt' -f (Get-Item $informe).LastWriteTime)) -Force }
Remove-Item $detalle -ErrorAction SilentlyContinue
Add-Type -AssemblyName Microsoft.VisualBasic
$pc = New-Object Microsoft.VisualBasic.Devices.ComputerInfo
$MB = 1MB

function Leer-Gpu {
  # usada, total (MB), temperatura, uso (%)
  try { return @((& nvidia-smi '--query-gpu=memory.used,memory.total,temperature.gpu,utilization.gpu' '--format=csv,noheader,nounits' | Select-Object -First 1) -split ',' | ForEach-Object { [int]$_.Trim() }) }
  catch { return @(0, 0, 0, 0) }
}

$gpu0 = Leer-Gpu
$libre0 = $pc.AvailablePhysicalMemory
$ram = [long]0; $priv = [long]0; $libre = $libre0; $vram = $gpu0[0]; $temp = $gpu0[2]
Write-Host 'Midiendo. Tarda unos 10 minutos y el juego se cierra solo. No toques la PC.'
$p = Start-Process $exe -ArgumentList "--gpu-profile --log-file `"$detalle`" -- `"--medir=$informe`"" -PassThru
while (-not $p.HasExited) {
  Start-Sleep -Seconds 4
  $p.Refresh()
  if ($p.HasExited) { break }
  $g = Leer-Gpu
  $ram = [Math]::Max($ram, $p.WorkingSet64)
  $priv = [Math]::Max($priv, $p.PrivateMemorySize64)
  $libre = [Math]::Min($libre, $pc.AvailablePhysicalMemory)
  $vram = [Math]::Max($vram, $g[0])
  $temp = [Math]::Max($temp, $g[2])
}
if (-not (Test-Path $informe)) { Write-Host 'El juego se cerro sin dejar informe. Avisale a Claude.'; exit 1 }
Add-Content $informe -Encoding UTF8 -Value @(
  '', '== memoria real (medida por Windows)',
  ('RAM del juego, pico: {0:N0} MB (reservada {1:N0} MB)' -f ($ram / $MB), ($priv / $MB)),
  ('RAM libre: antes {0:N0} MB, minimo {1:N0} MB, total {2:N0} MB' -f ($libre0 / $MB), ($libre / $MB), ($pc.TotalPhysicalMemory / $MB)),
  ('VRAM usada en total: antes {0} MB, pico {1} MB de {2} MB' -f $gpu0[0], $vram, $gpu0[1]),
  ('Temperatura maxima de la GPU: {0} C' -f $temp))
Get-Content $informe -Encoding UTF8
Write-Host "`nInforme guardado en $informe"
