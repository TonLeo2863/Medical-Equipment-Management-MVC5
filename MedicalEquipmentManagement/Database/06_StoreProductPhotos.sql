-- Bổ sung ảnh chụp cho SKU. Ảnh đi cùng bản backup của database bán hàng.
SET XACT_ABORT ON;
SET NOCOUNT ON;
IF DB_NAME()<>N'MedicalEquipmentDB_StoreDev' OR @@SERVICENAME<>N'SQLEXPRESS'
    THROW 51000, N'Sai database đích.',1;
IF OBJECT_ID('dbo.StoreProducts','U') IS NULL OR OBJECT_ID('dbo.StoreProductPhotos','U') IS NOT NULL
    THROW 51001, N'Cần schema 05 và bảng ảnh chưa tồn tại.',1;
DECLARE @backup nvarchar(4000)=CONVERT(nvarchar(3800),SERVERPROPERTY('InstanceDefaultBackupPath'))
    + N'\StoreDev_before06_' + CONVERT(nvarchar(36),NEWID()) + N'.bak';
BACKUP DATABASE MedicalEquipmentDB_StoreDev TO DISK=@backup WITH COPY_ONLY,CHECKSUM;
RESTORE VERIFYONLY FROM DISK=@backup WITH CHECKSUM;
PRINT @backup;
BEGIN TRY
    BEGIN TRANSACTION;
    IF DB_NAME()<>N'MedicalEquipmentDB_StoreDev' THROW 51000,N'Sai database đích.',1;
    CREATE TABLE dbo.StoreProductPhotos(
        ProductId int PRIMARY KEY REFERENCES dbo.StoreProducts(ProductId),
        Photo varbinary(max) NOT NULL CHECK(DATALENGTH(Photo) BETWEEN 1 AND 2097152)
    );
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK;
    THROW;
END CATCH;
