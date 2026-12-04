[CmdletBinding()]
param([Parameter(Mandatory)][string]$Copias, [Parameter(Mandatory)][string]$Evidencia)

$ErrorActionPreference = 'Stop'
$connection = [System.Data.SqlClient.SqlConnection]::new(
    'Server=lpc:.\EFBI2025;Database=master;Integrated Security=True;TrustServerCertificate=True;Connect Timeout=15')

function Invoke-DatabaseTable([string]$Statement) {
    $command = $connection.CreateCommand()
    $command.CommandText = $Statement
    $command.CommandTimeout = 300
    try {
        $reader = $command.ExecuteReader()
        try {
            $table = [System.Data.DataTable]::new()
            $table.Load($reader)
            return ,$table
        } finally { $reader.Dispose() }
    } finally { $command.Dispose() }
}

function Invoke-DatabaseAction([string]$Statement) {
    $command = $connection.CreateCommand()
    $command.CommandText = $Statement
    $command.CommandTimeout = 300
    try { [void]$command.ExecuteNonQuery() } finally { $command.Dispose() }
}

function ConvertTo-SqlLiteral([string]$Value) { "N'" + $Value.Replace("'", "''") + "'" }

$plan = [ordered]@{ Farmacia_DB = 'Farmacia_DB'; Farmacia_EF_SSIS = 'DM_Farmacia' }
$connection.Open()
try {
    $server = (Invoke-DatabaseTable @'
SELECT CONVERT(nvarchar(128), SERVERPROPERTY('InstanceName')) AS instancia,
       CONVERT(nvarchar(128), SERVERPROPERTY('Edition')) AS edicion,
       CONVERT(nvarchar(128), SERVERPROPERTY('ProductVersion')) AS version,
       CONVERT(nvarchar(260), SERVERPROPERTY('InstanceDefaultDataPath')) AS datos,
       CONVERT(nvarchar(260), SERVERPROPERTY('InstanceDefaultLogPath')) AS logs;
'@).Rows[0]
    if ($server.instancia -ne 'EFBI2025' -or $server.version -notlike '17.*' -or $server.edicion -notmatch 'Developer') {
        throw 'La conexión no corresponde a la instancia Developer 17.x EFBI2025.'
    }

    $present = (Invoke-DatabaseTable "SELECT name FROM sys.databases WHERE name IN ('Farmacia_DB','Farmacia_EF_SSIS');").Rows
    if ($present.Count) { throw 'Ya existe una base objetivo en EFBI2025. Se detuvo la restauración.' }

    $evidenceParent = Split-Path -Parent ([IO.Path]::GetFullPath($Evidencia))
    $stagingFolder = Join-Path $evidenceParent ('copias_locales_' + [guid]::NewGuid().ToString('N'))
    New-Item -Path $stagingFolder -ItemType Directory | Out-Null
    & icacls.exe $stagingFolder /grant 'NT SERVICE\MSSQL$EFBI2025:(OI)(CI)RX' | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'No se pudo conceder lectura al servicio SQL para las copias de laboratorio.' }
    $restoreOptions = [ordered]@{}
    foreach ($database in $plan.Keys) {
        $backup = $plan[$database]
        $filename = "$backup.bak"
        $source = Get-Item -LiteralPath (Join-Path $Copias $filename)
        $staged = Join-Path $stagingFolder $filename
        Copy-Item -LiteralPath $source.FullName -Destination $staged -ErrorAction Stop
        $disk = ConvertTo-SqlLiteral $staged
        $header = (Invoke-DatabaseTable "RESTORE HEADERONLY FROM DISK = $disk;").Rows[0]
        if ($header.DatabaseName -ne $backup -or $header.BackupType -ne 1 -or $header.Position -ne 1 -or $header.IsDamaged) {
            throw "El encabezado del respaldo de $database no coincide con la copia esperada."
        }
        $files = (Invoke-DatabaseTable "RESTORE FILELISTONLY FROM DISK = $disk WITH FILE = 1;").Rows
        $index = 0
        $moves = foreach ($file in $files) {
            $index++
            switch ($file.Type) {
                'D' { $target = Join-Path $server.datos ("EFBI_${database}_${index}.mdf") }
                'L' { $target = Join-Path $server.logs ("EFBI_${database}_${index}.ldf") }
                default { throw "Tipo de archivo inesperado en $database." }
            }
            if (Test-Path -LiteralPath $target) { throw "El archivo de destino para $database ya existe." }
            'MOVE ' + (ConvertTo-SqlLiteral $file.LogicalName) + ' TO ' + (ConvertTo-SqlLiteral $target)
        }
        $options = 'FILE = 1, ' + ($moves -join ', ')
        Invoke-DatabaseAction "RESTORE VERIFYONLY FROM DISK = $disk WITH $options;"
        $restoreOptions[$database] = @{ Disk = $disk; Options = $options; Backup = $backup }
    }

    $restored = foreach ($database in $restoreOptions.Keys) {
        $item = $restoreOptions[$database]
        if ((Invoke-DatabaseTable "SELECT DB_ID(N'$database') AS id;").Rows[0].id -ne [DBNull]::Value) {
            throw "La base $database ya existe."
        }
        Invoke-DatabaseAction "RESTORE DATABASE [$database] FROM DISK = $($item.Disk) WITH $($item.Options), RECOVERY;"
        Invoke-DatabaseAction "DBCC CHECKDB ([$database]) WITH NO_INFOMSGS, ALL_ERRORMSGS;"
        if ($database -eq 'Farmacia_DB') { Invoke-DatabaseAction 'ALTER DATABASE [Farmacia_DB] SET READ_ONLY;' }
        $state = (Invoke-DatabaseTable "SELECT state_desc,is_read_only FROM sys.databases WHERE name=N'$database';").Rows[0]
        [ordered]@{ base = $database; respaldo = $item.Backup; verifyonly = 'correcto'; checkdb = 'sin errores reportados'; estado = $state.state_desc; solo_lectura = [bool]$state.is_read_only }
    }

    Invoke-DatabaseAction @'
IF SUSER_ID(N'NT SERVICE\MSOLAP$EFBI2025') IS NULL CREATE LOGIN [NT SERVICE\MSOLAP$EFBI2025] FROM WINDOWS;
USE [Farmacia_EF_SSIS];
IF USER_ID(N'NT SERVICE\MSOLAP$EFBI2025') IS NULL CREATE USER [NT SERVICE\MSOLAP$EFBI2025] FOR LOGIN [NT SERVICE\MSOLAP$EFBI2025];
ALTER ROLE [db_datareader] ADD MEMBER [NT SERVICE\MSOLAP$EFBI2025];
'@
    [ordered]@{ instancia = 'EFBI2025'; edicion = $server.edicion; version = $server.version; restauraciones = @($restored); utc = [datetime]::UtcNow.ToString('o') } |
        ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $Evidencia -Encoding UTF8
} finally { $connection.Dispose() }
