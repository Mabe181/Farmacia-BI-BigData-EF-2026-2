[CmdletBinding()]
param([Parameter(Mandatory)][string]$Setup)

$ErrorActionPreference = 'Stop'
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = [Security.Principal.WindowsPrincipal]::new($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Abra PowerShell como administrador para ejecutar Microsoft SQL Server Setup.'
}

$setupFile = Get-Item -LiteralPath $Setup
$signature = Get-AuthenticodeSignature -LiteralPath $setupFile.FullName
if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch 'CN=Microsoft Corporation(?:,|$)') {
    throw 'La firma de Microsoft de setup.exe no pudo verificarse.'
}

$instance = 'EFBI2025'
$instanceRoot = 'HKLM:\SOFTWARE\Microsoft\Microsoft SQL Server\Instance Names'
foreach ($feature in 'SQL', 'OLAP') {
    $existing = Get-ItemProperty -LiteralPath "$instanceRoot\$feature" -ErrorAction SilentlyContinue
    if ($null -ne $existing -and $existing.PSObject.Properties.Name -contains $instance) {
        throw "Ya existe $feature en $instance. Revise el estado de la instancia antes de continuar."
    }
}

$account = $identity.Name
$setupArgs = @(
    '/ACTION=Install'
    '/FEATURES=SQLENGINE,AS,IS'
    "/INSTANCENAME=$instance"
    '/ASSERVERMODE=MULTIDIMENSIONAL'
    '/SQLSVCACCOUNT="NT Service\MSSQL$EFBI2025"'
    '/ASSVCACCOUNT="NT Service\MSOLAP$EFBI2025"'
    '/ISSVCACCOUNT="NT Service\MsDtsServer170"'
    "/SQLSYSADMINACCOUNTS=`"$account`""
    "/ASSYSADMINACCOUNTS=`"$account`""
    '/SQLSVCSTARTUPTYPE=Automatic'
    '/ASSVCSTARTUPTYPE=Automatic'
    '/ISSVCSTARTUPTYPE=Automatic'
    '/AGTSVCSTARTUPTYPE=Disabled'
    '/BROWSERSVCSTARTUPTYPE=Manual'
    '/TCPENABLED=0'
    '/NPENABLED=0'
    '/ENU'
    '/Q'
    '/IACCEPTSQLSERVERLICENSETERMS'
    '/SUPPRESSPRIVACYSTATEMENTNOTICE'
    '/INDICATEPROGRESS'
)

$log = Join-Path $PSScriptRoot 'instalacion_sql.log'
$process = Start-Process -FilePath $setupFile.FullName -WorkingDirectory $setupFile.DirectoryName `
    -ArgumentList $setupArgs -WindowStyle Hidden -Wait -PassThru `
    -RedirectStandardOutput $log -RedirectStandardError (Join-Path $PSScriptRoot 'instalacion_sql_error.log')
Set-Content -LiteralPath (Join-Path $PSScriptRoot 'instalacion_sql.codigo') -Value $process.ExitCode
if ($process.ExitCode -eq 3010) { throw 'Microsoft SQL Server Setup requiere reiniciar Windows.' }
if ($process.ExitCode -ne 0) { throw "Microsoft SQL Server Setup terminó con código $($process.ExitCode). Consulte instalacion_sql.log." }

$browser = Get-Service -Name SQLBrowser
if ($browser.Status -ne 'Running') { Start-Service -Name SQLBrowser }
Get-Service -Name 'MSSQL$EFBI2025', 'MSOLAP$EFBI2025', 'MsDtsServer170', 'SQLBrowser' |
    Select-Object Name, Status | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $PSScriptRoot 'servicios_sql.json')
