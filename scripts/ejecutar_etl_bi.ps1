param(
    [Parameter(Mandatory)][string]$DirectorioEvidencia,
    [Parameter(Mandatory)][ValidatePattern('^[A-Za-z0-9_-]{1,40}$')][string]$IdCorrida,
    [ValidatePattern('^\d{4}-\d{2}-\d{2}$')][string]$Corte='2026-10-23'
)
$ErrorActionPreference='Stop'
[void][datetime]::ParseExact($Corte,'yyyy-MM-dd',[Globalization.CultureInfo]::InvariantCulture)
$d=New-Item -ItemType Directory -Force $DirectorioEvidencia
$sql=Join-Path $PSScriptRoot '../sql/bi/25_ejecutar_etl_laboratorio.sql'
$catalogo=[ordered]@{
    corrida=$IdCorrida; corte=$Corte; inicio_utc=[DateTime]::UtcNow.ToString('o')
    ejecucion='Automatizacion SQL del procedimiento recuperado usp_ETL_Cargar_Todo'
}
$log=Join-Path $d.FullName "etl_$IdCorrida.log"
$detalle=Join-Path $d.FullName "etl_$IdCorrida.json"
if((Test-Path -LiteralPath $log) -or (Test-Path -LiteralPath $detalle)){throw 'El identificador de corrida ya existe.'}
$t=[Diagnostics.Stopwatch]::StartNew()
try{
    & sqlcmd -S '(localdb)\FarmaciaEF2025' -d 'Farmacia_EF_ETL' -E -C -l 20 -b -W -s '|' -f 65001 -i $sql -v "Corte=$Corte" -o $log
    $code=$LASTEXITCODE
} catch {
    $code=1
    $catalogo.error='Fallo al invocar sqlcmd. Revisar bitácora local.'
} finally {
    $t.Stop()
    $catalogo.fin_utc=[DateTime]::UtcNow.ToString('o')
    $catalogo.segundos=[math]::Round($t.Elapsed.TotalSeconds,4)
    $catalogo.codigo_salida=$code
    $catalogo | ConvertTo-Json | Set-Content -LiteralPath $detalle -Encoding utf8
}
exit $code
