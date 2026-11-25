param(
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$dir         = $PSScriptRoot
$tmpEsperado = Join-Path (Join-Path $env:LOCALAPPDATA 'Temp') 'IXP000.TMP'
$fuente      = Join-Path $dir 'data.win'
$esperaCarp  = 120
$esperaCopia = 30
$appId       = $null

function Fallar($mensaje) {
    Write-Host ''
    Write-Host "ERROR: $mensaje" -ForegroundColor Red
    exit 1
}

Write-Host '==============================================' -ForegroundColor Cyan
Write-Host '  Undertale 1.1 - inicio con data.win traducido' -ForegroundColor Cyan
Write-Host '==============================================' -ForegroundColor Cyan
Write-Host "Carpeta      : $dir"
Write-Host "Usuario      : $env:USERNAME"
Write-Host "Temp usuario : $env:TEMP"
Write-Host ''

if (-not (Test-Path -LiteralPath $fuente)) { Fallar "No se encontro el data.win traducido en $fuente" }

$todasApps = @(Get-StartApps -ErrorAction SilentlyContinue)
$app = $todasApps | Where-Object { $_.Name -ieq 'UNDERTALE' } | Select-Object -First 1
if (-not $app) { $app = $todasApps | Where-Object { $_.Name -match '(?i)undertale' } | Select-Object -First 1 }
if ($app) {
    $appId = $app.AppID
} else {
    $paquete = @(Get-AppxPackage -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '(?i)undertale' }) | Select-Object -First 1
    if ($paquete) { $appId = $paquete.PackageFamilyName + '!App' }
}
if (-not $appId) { $appId = '8-4Ltd.Undertale-Windows10_c74r4999cqbdr!App' }

Write-Host "Aplicacion : $appId"
Write-Host "Temp IXP   : $tmpEsperado"
Write-Host ''

$raicesTemp = @()
foreach ($raiz in @($env:LOCALAPPDATA, $env:TEMP, (Join-Path $env:SystemRoot 'Temp'))) {
    if ($raiz -and (Test-Path -LiteralPath $raiz)) {
        $raicesTemp += (Resolve-Path -LiteralPath $raiz).Path
    }
}
$raicesTemp = @($raicesTemp | Select-Object -Unique)

function Obtener-CarpetasIXP {
    $carpetas = @()
    foreach ($raiz in $raicesTemp) {
        Get-ChildItem -LiteralPath $raiz -Directory -Filter 'IXP*.TMP' -ErrorAction SilentlyContinue | ForEach-Object {
            if ($_.Name -match '(?i)^IXP\d{3}\.TMP$') { $carpetas += $_ }
        }
    }
    $unicas = @{}
    foreach ($c in $carpetas) { $unicas[$c.FullName] = $c }
    return @($unicas.Values)
}

function Obtener-Marca($carpeta) {
    $datos = Join-Path $carpeta.FullName 'data.win'
    if (Test-Path -LiteralPath $datos) { return (Get-Item -LiteralPath $datos).LastWriteTimeUtc }
    return $carpeta.LastWriteTimeUtc
}

$rutasIXP = @($tmpEsperado)
if ($env:TEMP) { $rutasIXP += Join-Path $env:TEMP 'IXP000.TMP' }
$rutasIXP = @($rutasIXP | Select-Object -Unique)

foreach ($rutaIXP in $rutasIXP) {
    if (Test-Path -LiteralPath $rutaIXP) {
        try {
            Remove-Item -LiteralPath $rutaIXP -Recurse -Force -ErrorAction Stop
            Write-Host "Carpeta IXP eliminada: $rutaIXP" -ForegroundColor Yellow
        } catch {
            Fallar "No se pudo eliminar $rutaIXP : $($_.Exception.Message)"
        }
    }
}

$lineaBase = @{}
foreach ($c in (Obtener-CarpetasIXP)) { $lineaBase[$c.FullName] = Obtener-Marca $c }

$inicioUtc = [DateTime]::UtcNow
$reloj = [System.Diagnostics.Stopwatch]::StartNew()

Write-Host 'Lanzando UNDERTALE con la aplicacion de Microsoft/Xbox...' -ForegroundColor Cyan
try {
    Start-Process -FilePath "shell:AppsFolder\$appId"
} catch {
    try {
        Start-Process -FilePath 'msgamelaunch://shortcutLaunch/?ProductId=9N046HWGQ4J2&Exe=App'
    } catch {
        Fallar "No se pudo lanzar UNDERTALE: $($_.Exception.Message)"
    }
}
Write-Host ''

$tmpDir = $null
while (-not $tmpDir) {
    $candidatas = @()
    foreach ($c in (Obtener-CarpetasIXP)) {
        $marca = Obtener-Marca $c
        $nueva = -not $lineaBase.ContainsKey($c.FullName)
        $cambio = $lineaBase.ContainsKey($c.FullName) -and $marca -gt $lineaBase[$c.FullName]
        $reciente = $marca -ge $inicioUtc.AddSeconds(-2)
        if (-not ($nueva -or $cambio -or $reciente)) { continue }
        $datos = Join-Path $c.FullName 'data.win'
        $candidatas += [pscustomobject]@{
            Ruta       = $c.FullName
            Marca      = $marca
            TieneDatos = (Test-Path -LiteralPath $datos)
            Esperada   = ($c.FullName -ieq $tmpEsperado)
        }
    }
    if ($candidatas.Count -gt 1 -and -not $Force) {
        Write-Host 'Se detectaron varias carpetas IXP; se usara la mas reciente:' -ForegroundColor Yellow
        $candidatas | ForEach-Object { Write-Host "  $($_.Ruta)" -ForegroundColor DarkGray }
    }
    if ($candidatas.Count -gt 0) {
        $elegida = $candidatas | Sort-Object -Property Esperada, TieneDatos, Marca -Descending | Select-Object -First 1
        $tmpDir = $elegida.Ruta
    }
    if (-not $tmpDir -and $reloj.Elapsed.TotalSeconds -gt $esperaCarp) {
        Fallar "No se detecto ninguna carpeta IXP*.TMP nueva en $esperaCarp s."
    }
    if (-not $tmpDir) { Start-Sleep -Milliseconds 200 }
}
Write-Host ("Carpeta IXP detectada en {0:N1} s: {1}" -f $reloj.Elapsed.TotalSeconds, $tmpDir) -ForegroundColor Green

$destino = Join-Path $tmpDir 'data.win'
$reloj.Restart()

while ($true) {
    if (Test-Path -LiteralPath $destino) {
        $abierto = $false
        try {
            $manejador = [System.IO.File]::Open($destino, 'Open', 'ReadWrite', 'None')
            $manejador.Close()
            $abierto = $true
        } catch { }
        if ($abierto) { break }
    }
    if ($reloj.Elapsed.TotalSeconds -gt $esperaCopia) {
        Fallar "El juego creo $tmpDir pero data.win nunca quedo disponible."
    }
    Start-Sleep -Milliseconds 100
}
Write-Host ("data.win disponible en {0:N1} s" -f $reloj.Elapsed.TotalSeconds) -ForegroundColor Green
Write-Host ''

$reloj.Restart()
$longitud = (Get-Item -LiteralPath $fuente).Length
$copiado = $false

while ($reloj.Elapsed.TotalSeconds -le $esperaCopia) {
    try {
        [System.IO.File]::Copy($fuente, $destino, $true)
        if ((Get-Item -LiteralPath $destino).Length -eq $longitud) {
            $copiado = $true
            break
        }
    } catch { }
    Start-Sleep -Milliseconds 500
}

if (-not $copiado) {
    Fallar "No se pudo reemplazar $destino en $esperaCopia s. El juego lo mantiene bloqueado."
}

Write-Host ("data.win traducido copiado en {0:N1} s ({1:N0} bytes)" -f $reloj.Elapsed.TotalSeconds, $longitud) -ForegroundColor Green
Write-Host ''
Write-Host 'Listo. Si la partida sigue en ingles, cerrala y volve a abrirla.' -ForegroundColor Cyan
Write-Host ''
exit 0
