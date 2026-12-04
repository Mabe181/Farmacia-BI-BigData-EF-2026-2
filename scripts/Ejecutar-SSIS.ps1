[CmdletBinding()]
param([Parameter(Mandatory)][string]$Paquete, [Parameter(Mandatory)][string]$Salida)

$ErrorActionPreference = 'Stop'
$runtime = Join-Path $env:ProgramFiles 'Microsoft SQL Server\170\DTS\Binn\DTExec.exe'
if (-not (Test-Path -LiteralPath $runtime)) { throw 'Falta el runtime de servidor SSIS 17.x.' }

$guard = @'
IF CONVERT(nvarchar(128), SERVERPROPERTY('InstanceName')) <> N'EFBI2025'
   OR DB_NAME() <> N'Farmacia_EF_SSIS'
   OR NOT EXISTS (SELECT 1 FROM sys.databases WHERE name=N'Farmacia_DB' AND is_read_only=1)
   OR NOT EXISTS (SELECT 1 FROM sys.databases WHERE name=DB_NAME() AND is_read_only=0)
    THROW 51000, 'Revise las bases aisladas del laboratorio antes de ejecutar SSIS.', 1;
SET NOCOUNT ON;
SELECT CAST(SERVERPROPERTY('Edition') AS nvarchar(100)) AS edicion;
'@
& sqlcmd -S 'lpc:.\EFBI2025' -d Farmacia_EF_SSIS -E -C -b -Q $guard
if ($LASTEXITCODE -ne 0) { throw 'La instancia o las bases de prueba no están listas.' }

$output = New-Item -Path $Salida -ItemType Directory -Force
if (Test-Path -LiteralPath (Join-Path $output.FullName 'ssis_ejecucion_1.json')) {
    throw 'El directorio ya contiene una corrida. Elija otro directorio para conservar la evidencia.'
}
$copy = Join-Path $output.FullName 'Package_EFBI2025.dtsx'
$xml = [xml](Get-Content -LiteralPath $Paquete -Raw -Encoding UTF8)
$connections = $xml.SelectNodes("//@*[local-name()='ConnectionString']")
if ($connections.Count -ne 2) { throw 'Se esperaban dos conexiones en el paquete.' }
$expected = @('Farmacia_DB', 'Farmacia_EF_SSIS')
foreach ($connection in $connections) {
    $builder = [System.Data.Common.DbConnectionStringBuilder]::new()
    $builder.set_ConnectionString($connection.Value)
    $catalog = [string]$builder['Initial Catalog']
    if ($catalog -notin $expected -or $builder['Integrated Security'] -ne 'SSPI') {
        throw 'La conexión del paquete está fuera del ámbito del laboratorio.'
    }
    $expected = @($expected | Where-Object { $_ -ne $catalog })
    $builder['Data Source'] = 'lpc:.\EFBI2025'
    $builder['Trust Server Certificate'] = 'True'
    $connection.Value = $builder.get_ConnectionString()
}
$xml.Save($copy)

foreach ($run in 1, 2) {
    $start = [datetime]::UtcNow
    $log = Join-Path $output.FullName "ssis_ejecucion_${run}.log"
    & $runtime /FILE $copy /REPORTING V *> $log
    $exitCode = $LASTEXITCODE
    [ordered]@{ corrida = $run; inicio_utc = $start.ToString('o'); fin_utc = [datetime]::UtcNow.ToString('o'); codigo = $exitCode; instancia = 'EFBI2025' } |
        ConvertTo-Json | Set-Content -LiteralPath (Join-Path $output.FullName "ssis_ejecucion_${run}.json") -Encoding UTF8
    if ($exitCode -ne 0) { throw "DTExec terminó con código $exitCode. Consulte $log." }

    & sqlcmd -S 'lpc:.\EFBI2025' -d Farmacia_EF_SSIS -E -C -b -s ',' -W -Q @'
SET NOCOUNT ON;
SELECT COUNT_BIG(*) AS lineas, SUM(CONVERT(decimal(19,2),importe)) AS importe_soles,
       SUM(CONVERT(decimal(19,2),utilidad)) AS utilidad_soles
FROM dbo.FactVentas;
'@ -o (Join-Path $output.FullName "ssis_ventas_${run}.csv")
    if ($LASTEXITCODE -ne 0) { throw 'No se pudo consultar la evidencia de ventas del paquete.' }
}
