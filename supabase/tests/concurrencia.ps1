# Dos clientes esperan el mismo perfil. El tercero no libera el bloqueo hasta
# que pg_stat_activity confirma la espera real de ambos.
function Start-TestClient([string]$ClientName, [string]$Sql, [switch]$Hold) {
    $info = [Diagnostics.ProcessStartInfo]::new($psql)
    $info.CreateNoWindow = $true
    $info.UseShellExecute = $false
    $info.RedirectStandardInput = $true
    $info.RedirectStandardOutput = $true
    $info.RedirectStandardError = $true
    $info.StandardInputEncoding = [Text.UTF8Encoding]::new($false)
    $info.Environment['PGAPPNAME'] = $ClientName
    foreach ($arg in $options) { $info.ArgumentList.Add($arg) }
    $process = [Diagnostics.Process]::Start($info)
    $process.StandardInput.WriteLine($Sql)
    $process.StandardInput.Flush()
    if (!$Hold) { $process.StandardInput.Close() }
    return $process
}

function Wait-TestClients([string]$Filter, [int]$Count) {
    $limit = [datetime]::UtcNow.AddSeconds(20)
    do {
        $waiting = Invoke-TestSql -Query "select count(*) from pg_stat_activity where $Filter"
        if ([int]$waiting -eq $Count) { return }
        Start-Sleep -Milliseconds 100
    } while ([datetime]::UtcNow -lt $limit)
    throw "No se pudo verificar la concurrencia: $Filter"
}

function Invoke-TestRace([string]$Left, [string]$Right, [string[]]$Expected) {
    $id = '00000000-0000-0000-0000-000000000001'
    $auth = "set role authenticated; set request.jwt.claim.sub='$id';"
    $lock = Start-TestClient 'test_lock' "begin; select 1 from public.player_profiles where user_id='$id' for update;" -Hold
    $clients = @()
    try {
        Wait-TestClients "application_name='test_lock' and state='idle in transaction'" 1
        $clients += Start-TestClient 'test_a' "$auth $Left"
        $clients += Start-TestClient 'test_b' "$auth $Right"
        Wait-TestClients "application_name in ('test_a','test_b') and wait_event_type='Lock'" 2
    } finally {
        $lock.StandardInput.WriteLine('commit;')
        $lock.StandardInput.Close()
        if (!$lock.WaitForExit(10000) -or $lock.ExitCode -ne 0) { throw 'Error al liberar el bloqueo' }
        $lock.Dispose()
    }
    $results = foreach ($client in $clients) {
        if (!$client.WaitForExit(10000)) { throw 'Tiempo de espera agotado' }
        if ($client.ExitCode -ne 0) { throw $client.StandardError.ReadToEnd() }
        $client.StandardOutput.ReadToEnd().Trim()
        $client.Dispose()
    }
    if ((($results | Sort-Object) -join ',') -ne (($Expected | Sort-Object) -join ',')) {
        throw "Resultados concurrentes inesperados: $results"
    }
    Write-Output "OK sesiones simultáneas ($results)"
}

function Test-PostgresConcurrency {
    $id = '00000000-0000-0000-0000-000000000001'
    Invoke-TestSql -Query "insert into public.player_profiles(user_id,display_name,mascot,drop_balance)
        values('$id','Sol','Goti',145)"
    $award = "select public.alojario_complete_activity('limpia_rio_nivel_1')->>'reward';"
    Invoke-TestRace $award $award @('0','10')
    $purchase = "select public.alojario_purchase_accessory('sombrero');"
    Invoke-TestRace $purchase $purchase @('comprado','ya_comprado')
    Invoke-TestRace "select public.alojario_purchase_accessory('gorro');" "select public.alojario_purchase_accessory('corona');" @('comprado','saldo_insuficiente')
    $valid = Invoke-TestSql -Query "select (league_points=10 and stars=1 and
       (select count(*) from public.player_activities where user_id='$id')=1 and
       (select count(*) from public.player_inventory where user_id='$id')=2 and
       ((equipped_accessory='gorro' and drop_balance=10) or
        (equipped_accessory='corona' and drop_balance=0)))
       from public.player_profiles where user_id='$id'"
    if ($valid -ne 't') { throw 'Saldo, estrellas o inventario incoherentes' }
    Write-Output 'OK saldo, inventario y estrellas tras tres carreras'
    Invoke-TestRace "select public.alojario_rename_player('Sol','Río');" "select public.alojario_rename_player('Sol','Luz');" @('t','f')
    $marca = Invoke-TestSql -Query "set role authenticated; set request.jwt.claim.sub='$id';
        do 'begin perform public.alojario_save_exploration(''reto_album'',0,1); end;';
        select public.alojario_pending_games()->>'reto_album';"
    if ($marca -notmatch '^[0-9T:Z.+-]+$') { throw 'Marca de avance inválida' }
    $descartar = "select public.alojario_discard_progress('reto_album','$marca');"
    Invoke-TestRace $descartar $descartar @('t','f')
    Write-Output 'OK edición y descarte simultáneos'
}
