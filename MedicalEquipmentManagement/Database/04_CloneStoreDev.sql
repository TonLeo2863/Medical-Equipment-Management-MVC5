-- Chạy từ BetaTest trước khi tạo fixture hoặc thay đổi schema.
SET NOCOUNT ON;
IF DB_NAME() <> N'MedicalEquipmentDB_BetaTest' OR @@SERVICENAME <> N'SQLEXPRESS'
    THROW 51000, N'Sai nguồn backup.', 1;
IF DB_ID(N'MedicalEquipmentDB_StoreDev') IS NOT NULL
    THROW 51000, N'StoreDev đã tồn tại.', 1;
IF (SELECT COUNT(*) FROM sys.database_files) <> 2
    THROW 51000, N'Cần rà lại danh sách tệp nguồn.', 1;
DECLARE @backup nvarchar(4000) = CONVERT(nvarchar(3800),SERVERPROPERTY('InstanceDefaultBackupPath')) + N'\StoreDev_' + CONVERT(nvarchar(36),NEWID()) + N'.bak',
        @data nvarchar(4000) = CONVERT(nvarchar(3800),SERVERPROPERTY('InstanceDefaultDataPath')) + N'MedicalEquipmentDB_StoreDev.mdf',
        @log nvarchar(4000) = CONVERT(nvarchar(3800),SERVERPROPERTY('InstanceDefaultLogPath')) + N'MedicalEquipmentDB_StoreDev_log.ldf',
        @dataName sysname = (SELECT name FROM sys.database_files WHERE type = 0),
        @logName sysname = (SELECT name FROM sys.database_files WHERE type = 1);
BACKUP DATABASE MedicalEquipmentDB_BetaTest TO DISK=@backup WITH COPY_ONLY,CHECKSUM;
RESTORE VERIFYONLY FROM DISK=@backup WITH CHECKSUM;
IF DB_NAME() <> N'MedicalEquipmentDB_BetaTest' OR DB_ID(N'MedicalEquipmentDB_StoreDev') IS NOT NULL
    THROW 51000, N'Đích restore không an toàn.', 1;
RESTORE DATABASE MedicalEquipmentDB_StoreDev FROM DISK=@backup WITH CHECKSUM,
    MOVE @dataName TO @data, MOVE @logName TO @log, RECOVERY;
PRINT @backup;
