param(
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$dir         = $PSScriptRoot
$tmpEsperado = Join-Path (Join-Path $env:LOCALAPPDATA 'Temp') 'IXP000.TMP'
$fuente      = Join-Path $dir 'data.win'
$respaldo    = Join-Path $dir 'data.win.orig'
$esperaCarp  = 120
$esperaCopia = 30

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

$lnkJuego = Get-ChildItem -LiteralPath $dir -Filter 'UNDERTALE*.lnk' -File -ErrorAction SilentlyContinue | Select-Object -First 1
$lnkTmp   = Get-ChildItem -LiteralPath $dir -Filter 'IXP000*.lnk'    -File -ErrorAction SilentlyContinue | Select-Object -First 1

if (-not $lnkJuego) { Fallar "No se encontro el acceso directo del juego (UNDERTALE*.lnk) en $dir" }
if (-not $lnkTmp)   { Fallar "No se encontro el acceso directo de IXP000.TMP (IXP000*.lnk) en $dir" }
if (-not (Test-Path -LiteralPath $fuente)) { Fallar "No se encontro el data.win traducido en $fuente" }

$shell = New-Object -ComObject WScript.Shell
$objeto = $shell.CreateShortcut($lnkTmp.FullName)
$tmpDir = $objeto.TargetPath

if (-not $tmpDir) { Fallar "El acceso directo '$($lnkTmp.Name)' no tiene destino definido" }

$tmpDir     = $tmpDir.TrimEnd('\')
$tmpEsperado = $tmpEsperado.TrimEnd('\')

Write-Host "Acceso directo IXP000.TMP -> $tmpDir"
Write-Host "Ruta esperada             -> $tmpEsperado"
Write-Host ''

if ($tmpDir -ine $tmpEsperado) {
    if ($tmpDir -match '(?i)\\Users\\([^\\]+)\\') { $usuarioMal = $Matches[1] }
    else { $usuarioMal = Split-Path -Leaf (Split-Path -Parent $tmpDir) }
    Write-Host 'El acceso directo de IXP000.TMP NO corresponde a este usuario.' -ForegroundColor Yellow
    Write-Host "  Apunta al usuario : $usuarioMal"
    Write-Host "  Usuario actual    : $env:USERNAME"
    Write-Host ''
    if (-not $Force) {
        Fallar ("Recreate el acceso directo para que apunte a: $tmpEsperado" + [Environment]::NewLine +
                "     (o ejecuta este script con -Force para ignorar la comprobacion)")
    }
    Write-Host 'Continuando por -Force: se usara la ruta del acceso directo.' -ForegroundColor Yellow
    Write-Host ''
}
else {
    Write-Host 'Acceso directo correcto para este usuario.' -ForegroundColor Green
    Write-Host ''
}

$reloj = [System.Diagnostics.Stopwatch]::StartNew()

Write-Host 'Lanzando el juego...' -ForegroundColor Cyan
Start-Process -FilePath $lnkJuego.FullName
Write-Host ''

while (-not (Test-Path -LiteralPath $tmpDir)) {
    if ($reloj.Elapsed.TotalSeconds -gt $esperaCarp) {
        Fallar "El juego no creo la carpeta $tmpDir en $esperaCarp s. El juego se lanzo?"
    }
    Start-Sleep -Milliseconds 200
}
Write-Host ("Carpeta creada en {0:N1} s" -f $reloj.Elapsed.TotalSeconds) -ForegroundColor Green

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

if (-not (Test-Path -LiteralPath $respaldo)) {
    try {
        [System.IO.File]::Copy($destino, $respaldo, $false)
        Write-Host "Copia de seguridad del original: $respaldo" -ForegroundColor Green
    } catch {
        Write-Host "No se pudo guardar la copia de seguridad: $($_.Exception.Message)" -ForegroundColor Yellow
    }
} else {
    Write-Host "Copia de seguridad ya existente: $respaldo" -ForegroundColor DarkGray
}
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
