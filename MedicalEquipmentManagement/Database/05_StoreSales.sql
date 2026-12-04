-- Áp dụng thủ công một lần trên bản sao. Mọi DDL dưới đây dùng cùng database và transaction.
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
IF DB_NAME() <> N'MedicalEquipmentDB_StoreDev' OR @@SERVICENAME <> N'SQLEXPRESS'
    THROW 51000, N'Sai database bán hàng.', 1;
IF OBJECT_ID(N'dbo.SalesOrders') IS NOT NULL
    THROW 51000, N'Schema bán hàng đã tồn tại. Kiểm tra phiên bản trước khi tiếp tục.', 1;
DECLARE @backup nvarchar(4000) = CONVERT(nvarchar(3800),SERVERPROPERTY('InstanceDefaultBackupPath')) + N'\StoreDev_before05_' + CONVERT(nvarchar(36),NEWID()) + N'.bak';
BACKUP DATABASE MedicalEquipmentDB_StoreDev TO DISK=@backup WITH COPY_ONLY,CHECKSUM;
RESTORE VERIFYONLY FROM DISK=@backup WITH CHECKSUM;
PRINT @backup;
BEGIN TRY
    BEGIN TRANSACTION;
    IF DB_NAME() <> N'MedicalEquipmentDB_StoreDev' THROW 51000, N'Sai database.', 1;

    CREATE TABLE dbo.Customers (
        CustomerId int IDENTITY PRIMARY KEY,
        Email nvarchar(254) NOT NULL UNIQUE,
        FullName nvarchar(120) NOT NULL CHECK (LEN(FullName)>0),
        PasswordHash nvarchar(160) NOT NULL,
        IsActive bit NOT NULL DEFAULT 1,
        SecurityStamp uniqueidentifier NOT NULL DEFAULT NEWID(),
        CHECK (LEN(Email)>3 AND Email LIKE N'%_@_%._%')
    );
    CREATE TABLE dbo.CustomerAddresses (
        AddressId int IDENTITY PRIMARY KEY,
        CustomerId int NOT NULL REFERENCES dbo.Customers(CustomerId),
        Recipient nvarchar(120) NOT NULL CHECK (LEN(Recipient)>0),
        Phone nvarchar(30) NOT NULL CHECK (LEN(Phone)>0),
        Street nvarchar(400) NOT NULL CHECK (LEN(Street)>0)
    );
    CREATE INDEX IX_CustomerAddresses_Customer ON dbo.CustomerAddresses(CustomerId);
    CREATE TABLE dbo.StoreProducts (
        ProductId int IDENTITY PRIMARY KEY,
        Sku nvarchar(50) NOT NULL UNIQUE CHECK (LEN(Sku)>0),
        Name nvarchar(180) NOT NULL CHECK (LEN(Name)>0),
        Category nvarchar(80) NOT NULL CHECK (LEN(Category)>0),
        Brand nvarchar(80) NOT NULL,
        Description nvarchar(1200) NULL,
        ImageKey nvarchar(60) NOT NULL,
        Price decimal(18,2) NOT NULL CHECK (Price BETWEEN 0 AND 999999999999),
        IsQuoteOnly bit NOT NULL,
        IsActive bit NOT NULL,
        CHECK (Price>0 OR IsQuoteOnly=1)
    );
    CREATE TABLE dbo.SalesInventory (
        ProductId int PRIMARY KEY REFERENCES dbo.StoreProducts(ProductId),
        OnHand int NOT NULL CHECK (OnHand>=0),
        Reserved int NOT NULL DEFAULT 0 CHECK (Reserved>=0),
        CHECK (Reserved<=OnHand)
    );
    CREATE TABLE dbo.CartItems (
        CustomerId int NOT NULL REFERENCES dbo.Customers(CustomerId),
        ProductId int NOT NULL REFERENCES dbo.StoreProducts(ProductId),
        Quantity int NOT NULL CHECK (Quantity BETWEEN 1 AND 99),
        PRIMARY KEY(CustomerId,ProductId)
    );
    CREATE TABLE dbo.SalesStaff (
        UserId int PRIMARY KEY REFERENCES dbo.Users(UserId)
    );
    CREATE TABLE dbo.QuoteRequests (
        QuoteId int IDENTITY PRIMARY KEY,
        CustomerId int NOT NULL REFERENCES dbo.Customers(CustomerId),
        ProductId int NOT NULL REFERENCES dbo.StoreProducts(ProductId),
        Quantity int NOT NULL CHECK (Quantity BETWEEN 1 AND 99),
        Status varchar(16) NOT NULL CHECK(Status IN ('Requested','Approved','Converted')),
        UnitPrice decimal(18,2) NULL CHECK (UnitPrice>0 AND UnitPrice<=999999999999),
        ExpiresUtc datetime2 NULL,
        ApprovedBy int NULL REFERENCES dbo.Users(UserId),
        CreatedUtc datetime2 NOT NULL DEFAULT SYSUTCDATETIME(),
        UNIQUE(QuoteId,CustomerId),
        CHECK ((Status='Requested' AND UnitPrice IS NULL AND ExpiresUtc IS NULL AND ApprovedBy IS NULL)
            OR (Status IN ('Approved','Converted') AND UnitPrice IS NOT NULL AND ExpiresUtc IS NOT NULL AND ApprovedBy IS NOT NULL))
    );
    CREATE TABLE dbo.SalesOrders (
        OrderId int IDENTITY PRIMARY KEY,
        CustomerId int NOT NULL REFERENCES dbo.Customers(CustomerId),
        RequestKey uniqueidentifier NOT NULL,
        QuoteId int NULL,
        AssignedTo int NULL REFERENCES dbo.Users(UserId),
        Status varchar(16) NOT NULL CHECK(Status IN ('Pending','Confirmed','Preparing','Shipping','Completed','Cancelled')),
        Recipient nvarchar(120) NOT NULL, Phone nvarchar(30) NOT NULL, Street nvarchar(400) NOT NULL,
        Total decimal(18,2) NOT NULL CHECK(Total>=0),
        CreatedUtc datetime2 NOT NULL DEFAULT SYSUTCDATETIME(),
        UNIQUE(CustomerId,RequestKey),
        FOREIGN KEY(QuoteId,CustomerId) REFERENCES dbo.QuoteRequests(QuoteId,CustomerId)
    );
    CREATE UNIQUE INDEX UX_SalesOrders_Quote ON dbo.SalesOrders(QuoteId) WHERE QuoteId IS NOT NULL;
    CREATE INDEX IX_SalesOrders_AssignedTo ON dbo.SalesOrders(AssignedTo,Status);
    CREATE TABLE dbo.SalesOrderItems (
        OrderId int NOT NULL REFERENCES dbo.SalesOrders(OrderId),
        ProductId int NOT NULL REFERENCES dbo.StoreProducts(ProductId),
        Sku nvarchar(50) NOT NULL, Name nvarchar(180) NOT NULL,
        UnitPrice decimal(18,2) NOT NULL CHECK(UnitPrice>0),
        Quantity int NOT NULL CHECK(Quantity BETWEEN 1 AND 99),
        PRIMARY KEY(OrderId,ProductId)
    );
    CREATE TABLE dbo.OrderStatusHistory (
        HistoryId int IDENTITY PRIMARY KEY,
        OrderId int NOT NULL REFERENCES dbo.SalesOrders(OrderId),
        CustomerId int NULL REFERENCES dbo.Customers(CustomerId),
        UserId int NULL REFERENCES dbo.Users(UserId),
        Status varchar(16) NOT NULL CHECK(Status IN ('Pending','Confirmed','Preparing','Shipping','Completed','Cancelled')),
        CreatedUtc datetime2 NOT NULL DEFAULT SYSUTCDATETIME(),
        CHECK ((CustomerId IS NULL AND UserId IS NOT NULL) OR (CustomerId IS NOT NULL AND UserId IS NULL))
    );
    CREATE INDEX IX_OrderStatusHistory_Order ON dbo.OrderStatusHistory(OrderId,HistoryId);
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK;
    THROW;
END CATCH;
