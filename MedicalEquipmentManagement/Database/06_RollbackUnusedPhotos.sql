-- Chỉ chạy sau khi xác minh backup pre-06. Nếu đã có ảnh, phục hồi sang database mới để đối chiếu.
SET XACT_ABORT ON;
IF DB_NAME()<>N'MedicalEquipmentDB_StoreDev' OR @@SERVICENAME<>N'SQLEXPRESS'
    THROW 51000,N'Sai database.',1;
BEGIN TRY
    BEGIN TRANSACTION;
    IF EXISTS (SELECT 1 FROM dbo.StoreProducts WITH (TABLOCKX,HOLDLOCK) WHERE ImageKey=N'PHOTO')
        OR EXISTS (SELECT 1 FROM dbo.StoreProductPhotos WITH (TABLOCKX,HOLDLOCK))
        THROW 51000,N'Có dữ liệu ảnh. Dừng rollback.',1;
    DROP TABLE dbo.StoreProductPhotos;
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK;
    THROW;
END CATCH;
