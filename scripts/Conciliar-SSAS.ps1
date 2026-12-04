[CmdletBinding()]
param([Parameter(Mandatory)][string]$Salida)

$ErrorActionPreference = 'Stop'
$ssms = Join-Path $env:ProgramFiles 'Microsoft SQL Server Management Studio 22\Release\Common7\IDE'
[void][Reflection.Assembly]::LoadFrom((Join-Path $ssms 'Microsoft.AnalysisServices.AdomdClient.dll'))
$ssas = [Microsoft.AnalysisServices.AdomdClient.AdomdConnection]::new(
    'Data Source=localhost\EFBI2025;Initial Catalog=Cubo_Farmacia_EF;Integrated Security=SSPI;')
$sql = [System.Data.SqlClient.SqlConnection]::new(
    'Server=lpc:.\EFBI2025;Database=Farmacia_EF_SSIS;Integrated Security=True;TrustServerCertificate=True;')
$folder = New-Item -ItemType Directory -Path $Salida -Force
$culture = [System.Globalization.CultureInfo]::InvariantCulture

function ConvertTo-Amount($Value) {
    if ($Value -eq [DBNull]::Value -or $null -eq $Value) { return $null }
    return [Math]::Round([Convert]::ToDecimal($Value, $culture), 2, [MidpointRounding]::AwayFromZero)
}

function Invoke-Measure([string]$Mdx) {
    $command = $ssas.CreateCommand()
    $command.CommandText = $Mdx
    try { return (ConvertTo-Amount ($command.ExecuteCellSet().Cells[0].Value)) } finally { $command.Dispose() }
}

function Invoke-SqlAmount([string]$Start, [string]$End) {
    $command = $sql.CreateCommand()
    try {
        $command.CommandText = @'
SELECT SUM(CONVERT(decimal(19,2),f.importe))
FROM dbo.FactVentas AS f
JOIN dbo.DimTiempo AS t ON t.tiempo_key = f.tiempo_key
WHERE (@desde IS NULL OR t.fecha >= @desde) AND (@hasta IS NULL OR t.fecha <= @hasta);
'@
        $startParam = $command.Parameters.Add('@desde', [System.Data.SqlDbType]::Date)
        $endParam = $command.Parameters.Add('@hasta', [System.Data.SqlDbType]::Date)
        $startParam.Value = if ($Start) { [datetime]::ParseExact($Start, 'yyyy-MM-dd', $culture) } else { [DBNull]::Value }
        $endParam.Value = if ($End) { [datetime]::ParseExact($End, 'yyyy-MM-dd', $culture) } else { [DBNull]::Value }
        return (ConvertTo-Amount ($command.ExecuteScalar()))
    } finally { $command.Dispose() }
}

try {
    $ssas.Open()
    $sql.Open()
    $restrictions = [Microsoft.AnalysisServices.AdomdClient.AdomdRestrictionCollection]::new()
    [void]$restrictions.Add('CUBE_NAME', 'DM Farmacia')
    [void]$restrictions.Add('HIERARCHY_UNIQUE_NAME', '[Dim Tiempo].[Fecha]')
    $members = $ssas.GetSchemaDataSet('MDSCHEMA_MEMBERS', $restrictions).Tables[0]
    $windows = @(
        @{ periodo = 'Total'; desde = ''; hasta = '' }
        @{ periodo = '2025'; desde = '2025-10-01'; hasta = '2025-10-08' }
        @{ periodo = '2026'; desde = '2026-10-01'; hasta = '2026-10-08' }
    )
    $rows = foreach ($window in $windows) {
        $mdx = 'SELECT {[Measures].[Importe - Fact Ventas]} ON 0 FROM [DM Farmacia]'
        if ($window.desde) {
            $from = @($members.Select().MEMBER_UNIQUE_NAME | Where-Object { $_ -match ('&\[' + $window.desde + '(T[^\]]+)?\]$') })
            $to = @($members.Select().MEMBER_UNIQUE_NAME | Where-Object { $_ -match ('&\[' + $window.hasta + '(T[^\]]+)?\]$') })
            if ($from.Count -ne 1 -or $to.Count -ne 1) { throw "No se identificaron los miembros de fecha para $($window.periodo)." }
            $mdx += " WHERE ( {$($from[0]) : $($to[0])} )"
        }
        $mdx + ';' | Set-Content -LiteralPath (Join-Path $folder.FullName ('ventas_' + $window.periodo + '.mdx')) -Encoding UTF8
        $relational = Invoke-SqlAmount $window.desde $window.hasta
        $olap = Invoke-Measure $mdx
        [pscustomobject][ordered]@{ periodo = $window.periodo; desde = $window.desde; hasta = $window.hasta; sql_soles = $relational; ssas_soles = $olap; iguales = ($null -ne $relational -and $relational -eq $olap) }
    }
    $rows | Export-Csv -LiteralPath (Join-Path $folder.FullName 'conciliacion_sql_ssas.csv') -Encoding UTF8 -NoTypeInformation
    if ($rows.iguales -contains $false) { throw 'Se encontraron diferencias entre SQL Server y SSAS.' }
    $rows | Format-Table -AutoSize
} finally { $sql.Dispose(); $ssas.Dispose() }
