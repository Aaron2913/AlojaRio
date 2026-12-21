# Comprueba la salida JS de "flutter build web --release" en modo conectado.
# Solo lee el archivo compilado. Nunca muestra su contenido ni las claves.
[CmdletBinding()]
param([string]$Directorio = 'build/web')

$ErrorActionPreference = 'Stop'
$archivo = Join-Path $Directorio 'main.dart.js'
$codigo = Get-Content -LiteralPath $archivo -Raw -Encoding utf8
foreach ($rpc in @('alojario_game_catalog','alojario_league','alojario_purchase_at_price','alojario_player_state','alojario_save_exploration',
    'alojario_rename_player','alojario_unequip_accessory','alojario_save_checked_progress','alojario_pending_games','alojario_discard_progress')) {
    if (!$codigo.Contains($rpc)) {
        throw "Falta $rpc en la salida JS. Verifica que la compilación esté configurada para Supabase."
    }
}
foreach ($texto in @('Detectives del barrio','Palabras cortas horizontales','Los puentes de Loja','Podio ilustrativo de Figma','Valentina')) {
    if ($codigo.Contains($texto)) {
        throw 'La salida JS conserva contenido local de demostración o el podio anterior.'
    }
}
if (!$codigo.Contains('alojario-barrios')) { throw 'Falta el bucket de fotos en la salida JS.' }
Write-Output 'OK cliente web con las diez RPC y el bucket de fotos, sin los textos de demostración buscados.'
