param(
    [int]$Port = 51638,
    [Parameter(Mandatory=$true)][string]$CredentialFile,
    [Parameter(Mandatory=$true)][string]$ScreenshotDirectory,
    [string]$Python = $env:MEDICAL_QA_PLAYWRIGHT_PYTHON
)

# Đối chiếu bộ trình diễn nguyên bản sau khi fixture hồi quy đã được thu hồi.
$ErrorActionPreference = 'Stop'
$app = (Resolve-Path (Join-Path $PSScriptRoot '../../MedicalEquipmentManagement')).Path
$config = [xml](Get-Content -LiteralPath (Join-Path $app 'Web.config') -Raw)
$setting = $config.configuration.connectionStrings.add | Where-Object name -eq 'MedicalEquipmentConnection'
$builder = [Data.SqlClient.SqlConnectionStringBuilder]::new($setting.connectionString)
if (!$builder.IntegratedSecurity -or $builder.DataSource -notin @('.\SQLEXPRESS','localhost\SQLEXPRESS') -or $builder.InitialCatalog -ne 'MedicalEquipmentDB_StoreDev') {
    throw 'Web.config phải trỏ đến StoreDev trên SQL Express cục bộ.'
}
$manager = @(Import-Clixml -LiteralPath $CredentialFile | ForEach-Object { $_ } | Where-Object UserName -like '*_MANAGER')
if ($manager.Count -ne 1) { throw 'Cần đúng một tài khoản MANAGER trong tệp nghiệm thu DPAPI.' }
$sqlFile = [IO.Path]::GetTempFileName()
$cn = [Data.SqlClient.SqlConnection]::new($builder.ConnectionString)
try {
    $cn.Open()
    $cmd = $cn.CreateCommand()
    $cmd.CommandText = @'
IF DB_NAME() <> N'MedicalEquipmentDB_StoreDev' THROW 51000,N'Sai database',1;
SELECT p.ProductId,p.Sku,p.Name,p.Category,p.Brand,p.Price,p.IsQuoteOnly,i.OnHand-i.Reserved AS Available
FROM dbo.StoreProducts p JOIN dbo.SalesInventory i ON i.ProductId=p.ProductId
WHERE p.IsActive=1 ORDER BY p.Sku FOR JSON PATH;
'@
    $reader = $cmd.ExecuteReader()
    $json = while ($reader.Read()) { $reader.GetString(0) }
    ($json -join '') | Set-Content -LiteralPath $sqlFile -Encoding UTF8
    $cn.Close()
    $iis = Start-Process "$env:ProgramFiles\IIS Express\iisexpress.exe" -ArgumentList @("/path:`"$app`"", "/port:$Port", '/clr:v4.0') -WindowStyle Hidden -PassThru
    for ($attempt=0; $attempt -lt 40; $attempt++) {
        if ($iis.HasExited) { throw 'IIS Express đã dừng.' }
        try {
            $null = Invoke-WebRequest -UseBasicParsing "http://localhost:$Port/Store" -TimeoutSec 15
            break
        } catch {
            if ($attempt -eq 39) { throw }
            Start-Sleep -Milliseconds 500
        }
    }
    $env:MEDICAL_CATALOG_QA_USER = $manager[0].UserName
    $env:MEDICAL_CATALOG_QA_PASSWORD = $manager[0].GetNetworkCredential().Password
    & $Python (Join-Path $PSScriptRoot 'Verify-StoreCatalog.py') $Port $sqlFile $ScreenshotDirectory
    if ($LASTEXITCODE) { throw 'Đối chiếu giao diện danh mục thất bại.' }
} finally {
    Remove-Item Env:MEDICAL_CATALOG_QA_USER,Env:MEDICAL_CATALOG_QA_PASSWORD -ErrorAction SilentlyContinue
    if ($iis -and !$iis.HasExited) { $iis.Kill(); $iis.WaitForExit() }
    $cn.Dispose()
    Remove-Item -LiteralPath $sqlFile
}
