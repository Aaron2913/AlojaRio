# Requiere PowerShell 7 y los binarios de PostgreSQL. Nunca usa una instancia existente.
[CmdletBinding()]
param([string]$PgBin = (Split-Path (Get-Command initdb -ErrorAction Stop).Source),
      [switch]$ExportarContrato)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$work = Join-Path $root 'build/fase-3'
$null = New-Item -ItemType Directory -Path $work -Force
$dir = Join-Path $work ('pg-' + [guid]::NewGuid().ToString('N'))
$data = Join-Path $dir 'data'
$null = New-Item -ItemType Directory -Path $dir
$init = Join-Path $PgBin 'initdb.exe'
$ctl = Join-Path $PgBin 'pg_ctl.exe'
$psql = Join-Path $PgBin 'psql.exe'
$oldEnv = @{}
foreach ($name in @('PGPASSWORD','PGCLIENTENCODING','PGSERVICE','PGHOSTADDR','PGOPTIONS','PGSSLMODE')) {
    $oldEnv[$name] = [Environment]::GetEnvironmentVariable($name)
    Remove-Item -LiteralPath "Env:$name" -ErrorAction SilentlyContinue
}
$env:PGPASSWORD = [Convert]::ToHexString([Security.Cryptography.RandomNumberGenerator]::GetBytes(32))
$env:PGCLIENTENCODING = 'UTF8'
$env:PGSSLMODE = 'disable'
$listener = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, 0)
$listener.Start()
$port = $listener.LocalEndpoint.Port
$listener.Stop()
$options = @('-X', '-qAt', '-v', 'ON_ERROR_STOP=1', '-w', '-h', '127.0.0.1', '-p', "$port", '-U', 'alojario_test', '-d', 'postgres')
function Invoke-TestSql {
    param([string]$Query, [string]$File)
    if ($File) { & $psql @options -f $File }
    else { & $psql @options -c $Query }
    if ($LASTEXITCODE -ne 0) { throw "Error de psql en $File" }
}

$started = $false
try {
    $passFile = Join-Path $dir 'init.pw'
    Set-Content -LiteralPath $passFile -Value $env:PGPASSWORD -Encoding ascii
    & $init -U alojario_test -A scram-sha-256 "--pwfile=$passFile" --no-locale -E UTF8 -N -D $data | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'No se pudo crear el clúster de prueba.' }
    Remove-Item -LiteralPath $passFile
    & $ctl -D $data -l (Join-Path $dir 'postgres.log') -o "-h 127.0.0.1 -p $port -F" -w start
    if ($LASTEXITCODE -ne 0) { throw "No se pudo iniciar PostgreSQL. Revisar $dir" }
    $started = $true
    Invoke-TestSql -Query 'select version()'
    Invoke-TestSql -File (Join-Path $PSScriptRoot 'fixtures/local.sql')
    $files = @(Get-ChildItem -LiteralPath (Join-Path $root 'supabase/migrations') -File -Filter '*.sql' |
        Sort-Object Name)
    if ($files.Count -ne 13) { throw 'Se esperaban trece migraciones. Revisa el orden de aplicación.' }
    foreach ($file in $files) {
        if ($file.Name -like '202612180001_*') {
            Invoke-TestSql -File (Join-Path $PSScriptRoot 'fixtures/historial.sql')
        }
        if ($file.Name -like '202612190003_*') {
            $conflicts = Invoke-TestSql -File (Join-Path $root 'supabase/revisar_antes_de_10.sql')
            if ($conflicts) { throw "Incompatibilidades con el historial: $conflicts" }
        }
        Invoke-TestSql -File $file.FullName
        Write-Output "OK $($file.Name)"
    }
    Invoke-TestSql -File (Join-Path $root 'supabase/verificar_esquema.sql')
    Invoke-TestSql -File (Join-Path $PSScriptRoot 'contratos.sql') | Where-Object { $_ }
    Invoke-TestSql -File (Join-Path $PSScriptRoot 'catalogo.sql') | Where-Object { $_ }
    $resumen = Invoke-TestSql -File (Join-Path $root 'supabase/resumen_administrativo.sql') | ConvertFrom-Json
    # Tras revertir los escenarios solo quedan los datos sintéticos de fixtures/historial.sql.
    if ($resumen.perfiles -ne 1 -or $resumen.revision_publicada -ne 1 -or
        $resumen.barrios_por_zona.'1' -ne 4 -or $resumen.barrios_por_zona.'2' -ne 3 -or
        $resumen.barrios_por_zona.'3' -ne 6 -or $resumen.fotos_publicadas -ne 0 -or
        $resumen.precios_en_gotitas.sombrero -ne 65 -or $resumen.articulos_sin_precio_historico -ne 2 -or
        $resumen.gotitas_pagadas_con_precio_conocido -ne 0) {
        throw 'El resumen administrativo no coincide con el historial de prueba.'
    }
    Write-Output 'OK resumen de administración, precios, inventario histórico y barrios'
    if ($ExportarContrato) {
        $contrato = Invoke-TestSql -File (Join-Path $PSScriptRoot 'contrato_flutter.sql')
        $null = $contrato | ConvertFrom-Json -AsHashtable
        Set-Content -LiteralPath (Join-Path $root 'build/contrato-postgres.json') -Value $contrato -Encoding utf8
        Write-Output 'OK respuestas locales en build/contrato-postgres.json'
    }
    . (Join-Path $PSScriptRoot 'concurrencia.ps1')
    Test-PostgresConcurrency
} finally {
    foreach ($name in $oldEnv.Keys) {
        if ($null -eq $oldEnv[$name]) {
            Remove-Item -LiteralPath "Env:$name" -ErrorAction SilentlyContinue
        } else {
            [Environment]::SetEnvironmentVariable($name, $oldEnv[$name])
        }
    }
    if ($started) {
        & $ctl -D $data -m fast -w stop
        if ($LASTEXITCODE -ne 0) { throw "Revisar el servidor temporal en $dir" }
    }
    # Solo se elimina el clúster desechable creado por esta ejecución.
    $resolved = (Resolve-Path -LiteralPath $dir).Path
    if ((Split-Path $resolved -Parent) -eq (Resolve-Path -LiteralPath $work).Path -and
        (Split-Path $resolved -Leaf) -match '^pg-[a-f0-9]{32}$' -and
        !(Test-Path -LiteralPath (Join-Path $data 'postmaster.pid'))) {
        Remove-Item -LiteralPath $resolved -Recurse -Force
    }
}
