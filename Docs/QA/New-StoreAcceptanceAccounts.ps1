#requires -Version 5.1
$ErrorActionPreference='Stop'
$directory=Join-Path $env:LOCALAPPDATA 'MedicalEquipmentQA'
[void][IO.Directory]::CreateDirectory($directory)
$run='storeqa_'+[guid]::NewGuid().ToString('N').Substring(0,10)
$file=Join-Path $directory ($run+'.clixml')
Add-Type -AssemblyName System.Data
Add-Type -Path (Resolve-Path (Join-Path $PSScriptRoot '../../MedicalEquipmentManagement/bin/MedicalEquipmentManagement.dll'))
$connection=[Data.SqlClient.SqlConnection]::new('Data Source=localhost\SQLEXPRESS;Initial Catalog=MedicalEquipmentDB_StoreDev;Integrated Security=True')
$connection.Open()
$transaction=$connection.BeginTransaction()
function Invoke-AccountSql($query,$values) {
    $cmd=$connection.CreateCommand()
    try {
        $cmd.Transaction=$transaction
        $cmd.CommandText=$query
        foreach($key in $values.Keys){ [void]$cmd.Parameters.AddWithValue('@'+$key,$values[$key]) }
        $cmd.ExecuteScalar()
    } finally { $cmd.Dispose() }
}
try {
    if ((Invoke-AccountSql 'SELECT DB_NAME()' @{}) -ne 'MedicalEquipmentDB_StoreDev'){ throw 'Sai database.' }
    $credentials=@()
    foreach($group in @('ADMIN','MANAGER','ENGINEER','STAFF','SALESSTAFF','CUSTOMER')) {
        $name=$run+'_'+$group
        $secret=[guid]::NewGuid().ToString('N')+[guid]::NewGuid().ToString('N')
        $hash=[MedicalEquipmentManagement.Helpers.PasswordHasher]::Hash($secret)
        if ($group -eq 'CUSTOMER') {
            $name=$name.ToLowerInvariant()+'@example.invalid'
            $null=Invoke-AccountSql "INSERT dbo.Customers(Email,FullName,PasswordHash,IsActive) VALUES(@name,N'Khách nghiệm thu QA',@hash,1)" @{name=$name;hash=$hash}
        } else {
            $role=if($group -eq 'SALESSTAFF'){'STAFF'}else{$group}
            $id=Invoke-AccountSql "INSERT dbo.Users(Username,FullName,RoleId,PasswordHash,IsActive,CreatedAt) OUTPUT inserted.UserId SELECT @name,@name,RoleId,@hash,1,GETDATE() FROM dbo.Roles WHERE RoleCode=@role" @{name=$name;hash=$hash;role=$role}
            if (!$id) {throw 'Thiếu vai trò nghiệm thu.'}
            if ($group -eq 'SALESSTAFF') { $null=Invoke-AccountSql 'INSERT dbo.SalesStaff(UserId) VALUES(@id)' @{id=$id} }
        }
        $credentials+=[pscredential]::new($name,(ConvertTo-SecureString $secret -AsPlainText -Force))
    }
    # Export-Clixml trên Windows dùng DPAPI theo người dùng hiện tại. Ghi thành công trước khi commit.
    $credentials | Export-Clixml -LiteralPath $file -NoClobber
    $saved=@(Import-Clixml -LiteralPath $file)
    if ($saved.Count -ne 6) {throw 'Chưa đọc lại đủ sáu thông tin đăng nhập.'}
    foreach ($account in $saved) {
        $query=if ($account.UserName.EndsWith('@example.invalid')) {
            'SELECT PasswordHash FROM dbo.Customers WHERE Email=@name AND IsActive=1'
        } else {
            'SELECT PasswordHash FROM dbo.Users WHERE Username=@name AND IsActive=1'
        }
        $stored=Invoke-AccountSql $query @{name=$account.UserName}
        if (![MedicalEquipmentManagement.Helpers.PasswordHasher]::Verify($account.GetNetworkCredential().Password,$stored)) {
            throw 'Thông tin đăng nhập mã hóa chưa khớp bản ghi mới.'
        }
    }
    $transaction.Commit()
    Write-Output "PASS 6 tài khoản nghiệm thu riêng. Tệp thông tin đăng nhập cục bộ: $file"
} finally {
    $transaction.Dispose()
    $connection.Dispose()
}
