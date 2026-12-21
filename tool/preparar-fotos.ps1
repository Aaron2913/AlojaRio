# PowerShell 7 en Windows. Solo prepara copias locales y SQL para revisión.
[CmdletBinding()]
param([string]$Origen = (Join-Path $PSScriptRoot '../assets/imagenes/barrios'))

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$archivos = @(Get-ChildItem -LiteralPath $Origen -File | Sort-Object Name)
if ($archivos.Count -eq 0) { throw 'Faltan fotos en el directorio de origen.' }
$lote = Join-Path $PSScriptRoot ('../build/fotos-' + [guid]::NewGuid().ToString('N'))
$destino = Join-Path $lote 'alojario-barrios'
$null = New-Item -ItemType Directory -Path $destino
$sentencias = foreach ($archivo in $archivos) {
    if ($archivo.Name -cnotmatch '^[a-z0-9_]+\.jpg$' -or
        $archivo.Length -lt 5 -or $archivo.Length -gt 1048576) {
        throw "Revisa nombre o tamaño de $($archivo.Name). Usa barrio.jpg y máximo 1 MiB."
    }
    $bytes = [IO.File]::ReadAllBytes($archivo.FullName)
    if ($bytes[0] -ne 255 -or $bytes[1] -ne 216 -or $bytes[2] -ne 255 -or
        $bytes[-2] -ne 255 -or $bytes[-1] -ne 217) {
        throw "JPEG incompleto o inválido en $($archivo.Name)"
    }
    $flujo = [IO.MemoryStream]::new($bytes, $false)
    try {
        $imagen = [Drawing.Image]::FromStream($flujo, $false, $true)
        try {
            if ($imagen.RawFormat.Guid -ne [Drawing.Imaging.ImageFormat]::Jpeg.Guid -or
                $imagen.Width -gt 2048 -or $imagen.Height -gt 2048) {
                throw "Usa JPEG de hasta 2048 por 2048 píxeles en $($archivo.Name)"
            }
        } finally { $imagen.Dispose() }
    } finally { $flujo.Dispose() }
    $hash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes)).ToLowerInvariant()
    $ruta = "$($archivo.BaseName)-$hash.jpg"
    [IO.File]::WriteAllBytes((Join-Path $destino $ruta), $bytes)
    "select alojario_private.publicar_foto('$($archivo.BaseName)','$ruta');"
}
$sql = @('begin;') + @($sentencias) + @('commit;', 'select * from alojario_private.revisar_fotos;')
Set-Content -LiteralPath (Join-Path $lote 'publicar.sql') -Value $sql -Encoding utf8
Write-Output "Preparadas $($archivos.Count) fotos. Nada se ha enviado a Storage."
Write-Output (Resolve-Path -LiteralPath $lote).Path
