[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$ModeloCompilado,
    [Parameter(Mandatory)][string]$FuenteCubo,
    [Parameter(Mandatory)][string]$Salida,
    [switch]$SoloPreparar
)

$ErrorActionPreference = 'Stop'
$database = 'Cubo_Farmacia_EF'
$engine = 'http://schemas.microsoft.com/analysisservices/2003/engine'
$connectionString = 'Provider=MSOLEDBSQL.1;Data Source=lpc:.\EFBI2025;Initial Catalog=Farmacia_EF_SSIS;Integrated Security=SSPI;Trust Server Certificate=True;'
$model = [xml](Get-Content -LiteralPath $ModeloCompilado -Raw -Encoding UTF8)
$source = [xml](Get-Content -LiteralPath $FuenteCubo -Raw -Encoding UTF8)
$root = $model.DocumentElement
$ns = [System.Xml.XmlNamespaceManager]::new($model.NameTable)
$ns.AddNamespace('a', $engine)
$root.SelectSingleNode('a:ID', $ns).InnerText = $database
$root.SelectSingleNode('a:Name', $ns).InnerText = $database
$dataSource = $root.SelectSingleNode('a:DataSources/a:DataSource[a:ID="DM Farmacia"]', $ns)
$dataSource.SelectSingleNode('a:ConnectionString', $ns).InnerText = $connectionString
$identity = $dataSource.SelectSingleNode('a:ImpersonationInfo', $ns)
$identity.RemoveAll()
$mode = $model.CreateElement('ImpersonationMode', $engine)
$mode.InnerText = 'ImpersonateServiceAccount'
[void]$identity.AppendChild($mode)

$oldCommands = $root.SelectSingleNode('a:Cubes/a:Cube/a:MdxScripts/a:MdxScript/a:Commands', $ns)
$newCommands = $source.DocumentElement.SelectSingleNode('a:MdxScripts/a:MdxScript/a:Commands', $ns)
if ($null -eq $oldCommands -or $null -eq $newCommands) { throw 'Falta el script MDX del cubo.' }
[void]$oldCommands.ParentNode.ReplaceChild($model.ImportNode($newCommands, $true), $oldCommands)

# SSDT keeps server-managed metadata in its build output. XMLA Create expects the editable definition.
foreach ($property in 'CreatedTimestamp', 'LastSchemaUpdate', 'LastProcessed', 'LastUpdate', 'State') {
    foreach ($node in @($root.SelectNodes(".//a:$property", $ns))) {
        [void]$node.ParentNode.RemoveChild($node)
    }
}

$catalogXml = $root.OuterXml
$createXml = "<Create xmlns='$engine' AllowOverwrite='false'><ObjectDefinition>$catalogXml</ObjectDefinition></Create>"
$processXml = "<Process xmlns='$engine'><Object><DatabaseID>$database</DatabaseID></Object><Type>ProcessFull</Type></Process>"
$out = New-Item -ItemType Directory -Path $Salida -Force
$createXml | Set-Content -LiteralPath (Join-Path $out.FullName 'crear_cubo.xmla') -Encoding UTF8
$processXml | Set-Content -LiteralPath (Join-Path $out.FullName 'procesar_cubo.xmla') -Encoding UTF8
if ($SoloPreparar) { return }

$ssms = Join-Path $env:ProgramFiles 'Microsoft SQL Server Management Studio 22\Release\Common7\IDE'
foreach ($assembly in 'Microsoft.AnalysisServices.Core.dll', 'Microsoft.AnalysisServices.dll', 'Microsoft.AnalysisServices.AdomdClient.dll') {
    $assemblyPath = Join-Path $ssms $assembly
    if (Test-Path -LiteralPath $assemblyPath) { [void][Reflection.Assembly]::LoadFrom($assemblyPath) }
}
$server = [Microsoft.AnalysisServices.Server]::new()
$server.Connect('Data Source=localhost\EFBI2025;Integrated Security=SSPI;')
try {
    if ([string]$server.ServerMode -ne 'Multidimensional') { throw "Modo SSAS inesperado: $($server.ServerMode)" }
    if ($server.Databases.Contains($database)) { throw 'Ya existe el catálogo de prueba SSAS.' }
    $clock = [Diagnostics.Stopwatch]::StartNew()
    foreach ($step in @(@{ nombre = 'despliegue'; xmla = $createXml }, @{ nombre = 'proceso'; xmla = $processXml })) {
        $results = $server.Execute([string]$step.xmla)
        $messages = @($results | ForEach-Object { $_.Messages } | ForEach-Object { $_.Description })
        @("Resultados XMLA: $($results.Count)", "Errores: $($results.ContainsErrors)") + $messages |
            Set-Content -LiteralPath (Join-Path $out.FullName ('ssas_' + $step.nombre + '.log')) -Encoding UTF8
        if ($results.ContainsErrors) { throw ($messages -join [Environment]::NewLine) }
    }
    $server.Refresh()
    $deployed = $server.Databases.Find($database)
    if ($null -eq $deployed -or [string]$deployed.State -ne 'Processed') { throw 'El catálogo SSAS no se verificó como procesado.' }
    [ordered]@{ instancia = 'EFBI2025'; version = $server.Version; modo = [string]$server.ServerMode; catalogo = $database; estado = [string]$deployed.State; ultimo_proceso_utc = $deployed.LastProcessed.ToUniversalTime().ToString('o'); segundos = [Math]::Round($clock.Elapsed.TotalSeconds, 3) } |
        ConvertTo-Json | Set-Content -LiteralPath (Join-Path $out.FullName 'ssas_procesado.json') -Encoding UTF8
} finally { $server.Disconnect() }
