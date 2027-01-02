$ErrorActionPreference = "Stop"

$lock = Join-Path $env:APPDATA "ArcaneAbyss\map_baker\capture.lock"
$owner = Join-Path $lock "owner.txt"

if (-not (Test-Path -LiteralPath $lock)) {
    Write-Host "No existe ningun bloqueo cartografico." -ForegroundColor Green
    exit 0
}

$running = Get-Process | Where-Object {
    $_.ProcessName -match "Godot|ArcaneAbyss"
}

if ($running) {
    Write-Host "Cierra todas las instancias de Godot y Arcane Abyss." -ForegroundColor Red
    $running | Select-Object Id, ProcessName
    exit 1
}

if (Test-Path -LiteralPath $owner) {
    $ownerPid = 0
    $content = (Get-Content -LiteralPath $owner -Raw).Trim()

    if ([int]::TryParse($content, [ref]$ownerPid)) {
        if ($ownerPid -gt 0) {
            if (Get-Process -Id $ownerPid -ErrorAction SilentlyContinue) {
                Write-Host "El PID propietario sigue activo." -ForegroundColor Red
                exit 1
            }
        }
    }
}

$unexpected = Get-ChildItem -LiteralPath $lock -Force |
    Where-Object { $_.Name -ne "owner.txt" -or $_.PSIsContainer }

if ($unexpected) {
    Write-Host "El bloqueo contiene archivos inesperados." -ForegroundColor Red
    exit 1
}

Write-Host "Posible bloqueo abandonado: $lock" -ForegroundColor Yellow

$confirmation = Read-Host "Confirma que no hay capturas activas escribiendo RECUPERAR"

if ($confirmation -cne "RECUPERAR") {
    Write-Host "Operacion cancelada."
    exit 1
}

if (Test-Path -LiteralPath $owner) {
    Remove-Item -LiteralPath $owner
}

Remove-Item -LiteralPath $lock

Write-Host "Bloqueo recuperado correctamente." -ForegroundColor Green
exit 0
