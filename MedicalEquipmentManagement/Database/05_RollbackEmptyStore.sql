-- Chỉ dùng khi schema Module 5 còn hoàn toàn trống. Giữ backup pre-05 đã VERIFYONLY.
SET XACT_ABORT ON;
IF DB_NAME() <> N'MedicalEquipmentDB_StoreDev' OR @@SERVICENAME <> N'SQLEXPRESS'
    THROW 51000, N'Sai database.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    IF EXISTS (SELECT 1 FROM dbo.Customers WITH (TABLOCKX,HOLDLOCK))
        OR EXISTS (SELECT 1 FROM dbo.StoreProducts WITH (TABLOCKX,HOLDLOCK))
        OR EXISTS (SELECT 1 FROM dbo.SalesStaff WITH (TABLOCKX,HOLDLOCK))
        THROW 51001, N'Có dữ liệu bán hàng. Dừng rollback và phục hồi sang bản sao riêng.', 1;
    -- Các bảng con có khóa ngoại bắt buộc tới sản phẩm, khách hoặc đơn.
    DROP TABLE dbo.OrderStatusHistory, dbo.SalesOrderItems, dbo.SalesOrders, dbo.QuoteRequests,
        dbo.CartItems, dbo.SalesStaff, dbo.SalesInventory, dbo.CustomerAddresses, dbo.StoreProducts, dbo.Customers;
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK;
    THROW;
END CATCH;
