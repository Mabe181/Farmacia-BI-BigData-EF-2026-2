param(
    [Parameter(Mandatory)][string]$DirectorioRespaldos,
    [Parameter(Mandatory)][string]$DirectorioLaboratorio,
    [switch]$SoloSSIS
)
$ErrorActionPreference='Stop'
$root=(New-Item -ItemType Directory -Force $DirectorioLaboratorio).FullName
$zona=(Resolve-Path -LiteralPath $DirectorioRespaldos).Path
$data=Join-Path $root 'ejecucion/sql_data'
New-Item -ItemType Directory -Force $data | Out-Null
$cs='Server=(localdb)\FarmaciaEF2025;Database=master;Integrated Security=True;Connect Timeout=20;TrustServerCertificate=True'
$cn=[System.Data.SqlClient.SqlConnection]::new($cs)
$cn.Open()
function SqlTable([string]$text){
    $cc=$cn.CreateCommand()
    $cc.CommandTimeout=120
    $cc.CommandText=$text
    $reader=$cc.ExecuteReader()
    $t=[System.Data.DataTable]::new()
    $t.Load($reader)
    $reader.Close()
    return ,$t
}
function SqlAction([string]$text){
    $cc=$cn.CreateCommand()
    $cc.CommandTimeout=180
    $cc.CommandText=$text
    [void]$cc.ExecuteNonQuery()
}
function Quoted([string]$s){return "N'"+$s.Replace("'","''")+"'"}
function Identifier([string]$s){return '['+$s.Replace(']',']]')+']'}
$plan=@(@{Backup='Farmacia_DB';Database='Farmacia_DB'},@{Backup='DM_Farmacia';Database='DM_Farmacia'},@{Backup='DM_Farmacia';Database='Farmacia_EF_ETL'})
if($SoloSSIS){$plan=@(@{Backup="DM_Farmacia";Database="Farmacia_EF_SSIS"})}
$backups=[ordered]@{}
$restore=[Collections.Generic.List[object]]::new()
try {
    $motor=(SqlTable "SELECT CAST(SERVERPROPERTY('ProductVersion') AS nvarchar(40)) AS version, CAST(SERVERPROPERTY('Edition') AS nvarchar(100)) AS edition, @@VERSION AS descripcion;").Rows[0]
    if(-not $motor.version.StartsWith('17.')) {throw "Se esperaba LocalDB 17.0. Se obtuvo $($motor.version)."}
    foreach($unit in $plan){
        $name=$unit.Database
        $archivo=Join-Path $zona ($unit.Backup+'.bak')
        $disk=Quoted $archivo
        if(-not $backups.Contains($unit.Backup)){
            $head=(SqlTable "RESTORE HEADERONLY FROM DISK=$disk;").Rows[0]
            $files=(SqlTable "RESTORE FILELISTONLY FROM DISK=$disk WITH FILE=1;").Rows
            if($head.DatabaseName -ne $unit.Backup -or $head.BackupType -ne 1 -or $head.Position -ne 1) {throw "Backup inesperado para $name."}
            $backups[$unit.Backup]=[ordered]@{
              nombre=$head.DatabaseName; version_interna=$head.DatabaseVersion;
              version_sql="$($head.SoftwareVersionMajor).$($head.SoftwareVersionMinor).$($head.SoftwareVersionBuild)";
              fecha_backup_local=$head.BackupStartDate.ToString('yyyy-MM-dd HH:mm:ss');
              checksum_backup=[bool]$head.HasBackupChecksums; marca_danado=[bool]$head.IsDamaged;
              archivos=@(foreach($file in $files){[ordered]@{logico=$file.LogicalName;tipo=$file.Type;bytes=$file.Size}})
            }
        }
        $db=Identifier $name
        if((SqlTable "SELECT CASE WHEN DB_ID($(Quoted $name)) IS NULL THEN 0 ELSE 1 END AS existe;").Rows[0].existe -ne 0) {
            throw "Ya existe $name en la instancia de laboratorio. Se detiene sin sobrescribir."
        }
        $moves=@()
        $index=0
        foreach($f in $backups[$unit.Backup].archivos){
            ++$index
            $ext=switch($f.tipo){'D'{'mdf'} 'L'{'ldf'} default{throw 'Tipo de archivo no contemplado.'}}
            $dest=Join-Path $data ($name+'_'+$index+'.'+$ext)
            if(Test-Path -LiteralPath $dest){throw "El archivo de destino ya existe para $name."}
            $moves+="MOVE $(Quoted $f.logico) TO $(Quoted $dest)"
        }
        $options=$moves -join ', '
        $t=[Diagnostics.Stopwatch]::StartNew()
        SqlAction "RESTORE VERIFYONLY FROM DISK=$disk WITH FILE=1, $options;"
        SqlAction "RESTORE DATABASE $db FROM DISK=$disk WITH FILE=1, $options, RECOVERY;"
        SqlAction "DBCC CHECKDB ($db) WITH NO_INFOMSGS, ALL_ERRORMSGS;"
        if($name -in @('Farmacia_DB','DM_Farmacia')){SqlAction "ALTER DATABASE $db SET READ_ONLY;"}
        $t.Stop()
        $estado=(SqlTable "SELECT state_desc,is_read_only FROM sys.databases WHERE name=$(Quoted $name);").Rows[0]
        $restore.Add([ordered]@{base=$name; origen_backup=$unit.Backup; verifyonly='correcto'; checkdb='sin errores reportados'; estado=$estado.state_desc; solo_lectura=[bool]$estado.is_read_only; segundos=[math]::Round($t.Elapsed.TotalSeconds,4)})
        "$($name): ONLINE"
    }
    [ordered]@{motor=$motor.version;edicion=$motor.edition;modalidad='SQL Server 2025 LocalDB aislado';backup=$backups;restauraciones=$restore;utc=[datetime]::UtcNow.ToString('o')} | ConvertTo-Json -Depth 8 | Set-Content -Encoding utf8 (Join-Path $root $(if($SoloSSIS){"ejecucion/restauracion_ssis.json"}else{"ejecucion/restauracion.json"}))
} finally {$cn.Dispose()}



