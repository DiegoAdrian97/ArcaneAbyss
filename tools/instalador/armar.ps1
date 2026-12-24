# Une las @N@ partes de Arcane: Abyss @V@, comprueba que esten sanas y abre el instalador.
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$partes = @(Get-ChildItem 'ArcaneAbyss_@V@.part??' | Sort-Object Name)
if ($partes.Count -ne @N@) { Write-Host "Faltan partes: hay $($partes.Count) de @N@ en esta carpeta." -ForegroundColor Red; exit 1 }
if (Get-Process ArcaneAbyss -ErrorAction SilentlyContinue) { Write-Host 'Cerra el juego y volve a probar.' -ForegroundColor Red; exit 1 }
$destino = Join-Path $PSScriptRoot 'ArcaneAbyss_Setup.exe'
Write-Host 'Uniendo...'
$salida = [IO.File]::Create($destino)
try {
  foreach ($p in $partes) {
    $entrada = [IO.File]::OpenRead($p.FullName)
    try { $entrada.CopyTo($salida) } finally { $entrada.Dispose() }
  }
} finally { $salida.Dispose() }
Write-Host 'Comprobando...'
if ((Get-FileHash $destino -Algorithm SHA256).Hash -ne '@H@') {
  Write-Host 'ERROR: alguna parte bajo mal. Volve a descargarlas. No borre nada.' -ForegroundColor Red
  exit 1
}
Remove-Item $partes.FullName
Write-Host 'Listo. Abriendo el instalador.' -ForegroundColor Green
Start-Process $destino
