-- Đối chiếu sau khi thu hồi fixture, trước khi cấp bộ tài khoản nghiệm thu riêng.
SET NOCOUNT ON;
IF DB_NAME() <> N'MedicalEquipmentDB_StoreDev' OR @@SERVICENAME <> N'SQLEXPRESS'
    THROW 51000, N'Sai database đích.', 1;
DECLARE @tables TABLE (Name sysname PRIMARY KEY);
INSERT @tables VALUES ('AssetTransfers'),('CalibrationLogs'),('Contracts'),('Departments'),
    ('EquipmentAssets'),('EquipmentCategories'),('EquipmentModels'),('InventoryTransactions'),
    ('Maintenance_SpareParts'),('MaintenanceRecords'),('Roles'),('SpareParts'),('Suppliers'),
    ('UsageLogs'),('Users'),('WorkOrders');
DECLARE @name sysname, @sql nvarchar(max), @same bit;
DECLARE tables_cursor CURSOR LOCAL FAST_FORWARD FOR SELECT Name FROM @tables ORDER BY Name;
OPEN tables_cursor;
FETCH NEXT FROM tables_cursor INTO @name;
WHILE @@FETCH_STATUS=0
BEGIN
    SET @sql = N'SELECT @ok = CASE WHEN EXISTS (
        SELECT COUNT_BIG(*),CHECKSUM_AGG(BINARY_CHECKSUM(*)) FROM dbo.'+QUOTENAME(@name)+N'
        EXCEPT SELECT COUNT_BIG(*),CHECKSUM_AGG(BINARY_CHECKSUM(*)) FROM MedicalEquipmentDB_BetaTest.dbo.'+QUOTENAME(@name)+N'
    ) THEN 0 ELSE 1 END';
    EXEC sp_executesql @sql, N'@ok bit OUTPUT', @ok=@same OUTPUT;
    IF @same=0 THROW 51002, N'Số dòng hoặc checksum bản sao khác với BetaTest. Kiểm tra thay đổi hợp lệ giữa hai thời điểm.',1;
    PRINT 'PASS '+@name;
    FETCH NEXT FROM tables_cursor INTO @name;
END;
CLOSE tables_cursor;
DEALLOCATE tables_cursor;
IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE is_disabled=1 OR is_not_trusted=1)
    THROW 51003, N'Có khóa ngoại bị tắt hoặc chưa được tin cậy.',1;
PRINT 'PASS FK';
