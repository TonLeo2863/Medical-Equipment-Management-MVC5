-- Danh mục trình diễn lâu dài. Chạy thủ công bằng sqlcmd -b -f 65001 trên StoreDev.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'MedicalEquipmentDB_StoreDev' OR @@SERVICENAME <> N'SQLEXPRESS'
    THROW 51000, N'Chỉ nạp danh mục vào MedicalEquipmentDB_StoreDev trên SQLEXPRESS.', 1;

DECLARE @catalog TABLE (
    Sku nvarchar(50) PRIMARY KEY, Name nvarchar(180), Category nvarchar(80),
    Brand nvarchar(80), Description nvarchar(1200), ImageKey nvarchar(60),
    Price decimal(18,2) NOT NULL, OnHand int NOT NULL
);
INSERT @catalog (Sku, Name, Category, Brand, Description, ImageKey, Price, OnHand)
VALUES
    (N'MED-001', N'Máy đo huyết áp điện tử', N'Thiết bị chẩn đoán', N'Omron', N'Máy đo bắp tay dùng tại nhà. Bộ thiết bị gồm máy và vòng bít tháo rời. Thông số minh họa: Màn hình LCD, nguồn 4 pin AA.', N'PRD-04', 850000, 20),
    (N'DEMO-CD02', N'Ống nghe y tế', N'Thiết bị chẩn đoán', N'An Việt Demo', N'Ống nghe hai mặt dành cho phòng khám. Tai nghe có nút mềm thay được. Thông số minh họa: Dây dài 60 cm, hai cỡ nút tai.', N'PRD-04', 320000, 18),
    (N'DEMO-CD03', N'Nhiệt kế điện tử', N'Thiết bị chẩn đoán', N'An Việt Demo', N'Nhiệt kế cầm tay nhỏ gọn. Hộp đựng đi kèm giúp bảo quản đầu đo. Thông số minh họa: Màn hình một dòng, nguồn pin cúc áo.', N'PRD-04', 95000, 35),
    (N'DEMO-CD04', N'Máy điện tim', N'Thiết bị chẩn đoán', N'An Việt Demo', N'Máy ghi điện tim đặt bàn. Có khay giấy và cổng xuất bản ghi để lưu hồ sơ. Thông số minh họa: Màn hình 7 inch, máy in nhiệt tích hợp.', N'PRD-02', 28500000, 2),
    (N'DEMO-CD05', N'Máy siêu âm', N'Thiết bị chẩn đoán', N'An Việt Demo', N'Thiết bị siêu âm trên xe đẩy. Cấu hình đầu dò và phụ kiện được chọn khi lập báo giá. Thông số minh họa: Màn hình 19 inch, bốn bánh có khóa.', N'PRD-02', 0, 1),
    (N'DEMO-TD01', N'Monitor theo dõi bệnh nhân 5 thông số', N'Thiết bị theo dõi bệnh nhân', N'Minh Tâm Demo', N'Monitor đầu giường với màn hình màu. Bộ phụ kiện được sắp theo cổng kết nối. Thông số minh họa: Màn hình 12 inch, năm nhóm thông số.', N'PRD-02', 18900000, 7),
    (N'DEMO-TD02', N'Monitor theo dõi bệnh nhân 7 thông số', N'Thiết bị theo dõi bệnh nhân', N'Minh Tâm Demo', N'Monitor đa thông số cho khu theo dõi. Khách chọn mô-đun mở rộng trong yêu cầu báo giá. Thông số minh họa: Màn hình 15 inch, bảy nhóm thông số.', N'PRD-02', 0, 2),
    (N'DEMO-TD03', N'Máy đo nồng độ oxy trong máu SpO2', N'Thiết bị theo dõi bệnh nhân', N'Minh Tâm Demo', N'Máy đo SpO2 dạng kẹp ngón tay. Màn hình có thể đổi hướng để dễ đọc. Thông số minh họa: Màn hình OLED, nguồn hai pin AAA.', N'PRD-02', 490000, 22),
    (N'DEMO-TD04', N'Máy theo dõi tim thai', N'Thiết bị theo dõi bệnh nhân', N'Minh Tâm Demo', N'Máy theo dõi tim thai đặt bàn. Đi kèm đầu dò và cuộn giấy ghi kết quả. Thông số minh họa: Màn hình 7 inch, khay in nhiệt.', N'PRD-02', 12800000, 0),
    (N'DEMO-TD05', N'Máy Holter điện tim', N'Thiết bị theo dõi bệnh nhân', N'Minh Tâm Demo', N'Bộ ghi điện tim lưu động kèm túi đeo. Dữ liệu phiên ghi được chuyển sang máy tính. Thông số minh họa: Ba kênh ghi, giao tiếp USB.', N'PRD-02', 16700000, 3),
    (N'DEMO-CC01', N'Máy thở', N'Thiết bị hồi sức và cấp cứu', N'Minh Tâm Demo', N'Máy thở trên giá đẩy dành cho danh mục hồi sức. Phụ kiện được xác định theo cấu hình báo giá. Thông số minh họa: Màn hình 12 inch, tay đỡ dây và giỏ phụ kiện.', N'PRD-05', 0, 1),
    (N'DEMO-CC02', N'Máy sốc tim', N'Thiết bị hồi sức và cấp cứu', N'Minh Tâm Demo', N'Máy sốc tim dạng xách tay cho xe cấp cứu. Túi phụ kiện và pin rời nằm trong cấu hình tham khảo. Thông số minh họa: Màn hình 7 inch, tay xách tích hợp.', N'PRD-02', 0, 1),
    (N'DEMO-CC03', N'Máy hút dịch y tế', N'Thiết bị hồi sức và cấp cứu', N'Minh Tâm Demo', N'Máy hút dịch di động với bình thu tháo rời. Thân máy có tay cầm để chuyển vị trí. Thông số minh họa: Một bình dung tích 1 lít, nguồn điện lưới.', N'PRD-05', 2450000, 9),
    (N'DEMO-CC04', N'Máy tạo oxy', N'Thiết bị hồi sức và cấp cứu', N'Minh Tâm Demo', N'Máy tạo oxy đặt sàn có bánh xe. Mặt trước bố trí núm điều khiển và đồng hồ. Thông số minh họa: Bốn bánh xe, màn hình hiển thị giờ vận hành.', N'PRD-05', 7900000, 4),
    (N'DEMO-CC05', N'Bơm tiêm điện', N'Thiết bị hồi sức và cấp cứu', N'Minh Tâm Demo', N'Bơm tiêm điện một kênh gắn cọc. Mặt trước có phím điều khiển và cửa giữ bơm tiêm. Thông số minh họa: Màn hình LCD, một ngàm kẹp cọc.', N'PRD-03', 6800000, 2),
    (N'DEMO-PB01', N'Giường bệnh nhân inox', N'Thiết bị phòng bệnh', N'Hòa An Demo', N'Giường inox nâng đầu bằng tay quay. Lan can hai bên có thể gập xuống. Thông số minh họa: Mặt giường 190 × 90 cm, bốn bánh xe.', N'PRD-01', 4600000, 8),
    (N'DEMO-PB02', N'Giường bệnh điều khiển điện', N'Thiết bị phòng bệnh', N'Hòa An Demo', N'Giường điện điều chỉnh bằng tay bấm có dây. Bảng đầu giường tháo được để vệ sinh. Thông số minh họa: Ba mô-tơ, bốn bánh có phanh.', N'PRD-01', 19500000, 2),
    (N'DEMO-PB03', N'Xe đẩy dụng cụ y tế', N'Thiết bị phòng bệnh', N'Hòa An Demo', N'Xe đẩy inox dùng sắp dụng cụ trong phòng bệnh. Thành chắn bao quanh các khay. Thông số minh họa: Ba tầng, mặt khay 60 × 40 cm.', N'PRD-01', 1850000, 12),
    (N'DEMO-PB04', N'Tủ đầu giường bệnh nhân', N'Thiết bị phòng bệnh', N'Hòa An Demo', N'Tủ cá nhân đặt cạnh giường bệnh. Khoang dưới có cửa và ngăn kéo phía trên. Thông số minh họa: Rộng 45 cm, cao 75 cm.', N'PRD-01', 920000, 0),
    (N'DEMO-PB05', N'Cáng vận chuyển bệnh nhân', N'Thiết bị phòng bệnh', N'Hòa An Demo', N'Cáng có khung đẩy và đệm tháo rời. Lan can bên hỗ trợ bố trí người nằm. Thông số minh họa: Mặt cáng 185 × 55 cm, bốn bánh xe.', N'PRD-01', 3250000, 5),
    (N'DEMO-XN01', N'Máy ly tâm', N'Thiết bị xét nghiệm', N'Lam Sơn Demo', N'Máy ly tâm để bàn có nắp khóa. Rotor tháo được để vệ sinh và sắp ống mẫu. Thông số minh họa: Rotor 8 vị trí, bộ hẹn giờ điện tử.', N'PRD-08', 5600000, 6),
    (N'DEMO-XN02', N'Kính hiển vi', N'Thiết bị xét nghiệm', N'Lam Sơn Demo', N'Kính hiển vi quang học để bàn. Bàn mang mẫu có núm chỉnh vị trí. Thông số minh họa: Hai thị kính, đèn LED và bốn vật kính.', N'PRD-07', 4100000, 4),
    (N'DEMO-XN03', N'Máy xét nghiệm huyết học', N'Thiết bị xét nghiệm', N'Lam Sơn Demo', N'Máy phân tích huyết học đặt bàn. Khay mẫu và bộ phụ kiện tùy cấu hình báo giá. Thông số minh họa: Màn hình cảm ứng 10 inch, cổng USB.', N'PRD-07', 0, 1),
    (N'DEMO-XN04', N'Máy xét nghiệm sinh hóa', N'Thiết bị xét nghiệm', N'Lam Sơn Demo', N'Máy phân tích sinh hóa cho phòng xét nghiệm. Các khay mẫu và thuốc thử có thể tháo lắp. Thông số minh họa: Khay tròn 40 vị trí, kết nối mạng dây.', N'PRD-07', 0, 2),
    (N'DEMO-XN05', N'Máy đo đường huyết', N'Thiết bị xét nghiệm', N'Lam Sơn Demo', N'Máy đo cầm tay kèm hộp bảo quản. Bộ trình diễn gồm thân máy và phụ kiện lấy mẫu. Thông số minh họa: Màn hình LCD, bộ nhớ 200 lần đo.', N'PRD-07', 650000, 17),
    (N'DEMO-PT01', N'Đèn mổ LED', N'Thiết bị phẫu thuật', N'Lam Sơn Demo', N'Đèn chiếu vùng mổ gắn trên giá di động. Tay đòn có thể điều chỉnh vị trí. Thông số minh họa: Một chóa LED, chân đế bốn bánh.', N'PRD-01', 42000000, 2),
    (N'DEMO-PT02', N'Bàn mổ đa năng', N'Thiết bị phẫu thuật', N'Lam Sơn Demo', N'Bàn mổ có các phần mặt bàn điều chỉnh được. Bộ đệm và phụ kiện được chọn khi báo giá. Thông số minh họa: Mặt bàn bốn phần, dài 200 cm.', N'PRD-01', 0, 1),
    (N'DEMO-PT03', N'Dao mổ điện', N'Thiết bị phẫu thuật', N'Lam Sơn Demo', N'Thiết bị phẫu thuật điện dạng để bàn. Bộ trình diễn kèm tay cầm và bàn đạp. Thông số minh họa: Hai cổng phụ kiện, màn hình số.', N'PRD-03', 27000000, 3),
    (N'DEMO-PT04', N'Máy gây mê', N'Thiết bị phẫu thuật', N'Lam Sơn Demo', N'Trạm gây mê trên xe đẩy có ngăn phụ kiện. Cấu hình màn hình và mô-đun được xác định khi báo giá. Thông số minh họa: Màn hình 12 inch, hai ngăn kéo.', N'PRD-05', 0, 1),
    (N'DEMO-PT05', N'Nồi hấp tiệt trùng', N'Thiết bị phẫu thuật', N'Lam Sơn Demo', N'Nồi hấp để bàn có khay dụng cụ rời. Cửa phía trước giúp tiếp cận buồng hấp. Thông số minh họa: Buồng 18 lít, ba khay inox.', N'PRD-08', 15900000, 0),
    (N'DEMO-PH01', N'Xe lăn', N'Thiết bị phục hồi chức năng', N'Hòa An Demo', N'Xe lăn tay khung gấp cho khu phục hồi. Gác chân và đệm ngồi tháo rời được. Thông số minh họa: Rộng ghế 46 cm, hai phanh tay.', N'PRD-10', 2150000, 10),
    (N'DEMO-PH02', N'Khung tập đi', N'Thiết bị phục hồi chức năng', N'Hòa An Demo', N'Khung tập đi gấp gọn có tay nắm đệm. Các chân khung có nấc chỉnh chiều cao. Thông số minh họa: Khung nhôm, sáu nấc điều chỉnh.', N'PRD-10', 740000, 14),
    (N'DEMO-PH03', N'Máy điện trị liệu', N'Thiết bị phục hồi chức năng', N'Hòa An Demo', N'Máy điện trị liệu để bàn kèm dây và túi đựng phụ kiện. Mỗi kênh có bộ điều khiển riêng. Thông số minh họa: Hai kênh, màn hình LCD.', N'PRD-09', 8900000, 2),
    (N'DEMO-PH04', N'Máy siêu âm trị liệu', N'Thiết bị phục hồi chức năng', N'Hòa An Demo', N'Máy siêu âm trị liệu có giá đặt đầu phát. Mặt trước bố trí màn hình và núm điều khiển. Thông số minh họa: Một đầu phát, màn hình 5 inch.', N'PRD-09', 12400000, 3),
    (N'DEMO-PH05', N'Xe đạp tập phục hồi chức năng', N'Thiết bị phục hồi chức năng', N'Hòa An Demo', N'Xe đạp tập cố định có yên điều chỉnh. Đồng hồ phía trước hiển thị thời gian tập. Thông số minh họa: Tám mức kháng lực, bàn đạp có quai.', N'PRD-09', 3900000, 5),
    (N'DEMO-TN01', N'Máy xông khí dung', N'Thiết bị chăm sóc sức khỏe tại nhà', N'An Việt Demo', N'Máy xông khí dung để bàn kèm cốc và mặt nạ. Dây và phụ kiện cất trong túi riêng. Thông số minh họa: Máy nén khí, hai cỡ mặt nạ.', N'PRD-06', 890000, 15),
    (N'DEMO-TN02', N'Cân sức khỏe điện tử', N'Thiết bị chăm sóc sức khỏe tại nhà', N'An Việt Demo', N'Cân điện tử dạng sàn có màn hình số. Bề mặt kính phẳng dễ lau chùi. Thông số minh họa: Mặt cân 28 × 28 cm, nguồn hai pin AAA.', N'PRD-04', 390000, 21),
    (N'DEMO-TN03', N'Máy massage trị liệu', N'Thiết bị chăm sóc sức khỏe tại nhà', N'An Việt Demo', N'Máy massage cầm tay có đầu thay được. Đi kèm hộp để giữ thân máy và phụ kiện. Thông số minh họa: Bốn đầu massage, ba mức tốc độ.', N'PRD-06', 1350000, 0),
    (N'DEMO-TN04', N'Máy trợ thính', N'Thiết bị chăm sóc sức khỏe tại nhà', N'An Việt Demo', N'Thiết bị trợ thính đeo sau tai kèm hộp đựng. Núm tai có nhiều cỡ để lựa chọn. Thông số minh họa: Ba cỡ núm tai, nút chỉnh âm lượng.', N'PRD-06', 3100000, 6),
    (N'DEMO-TN05', N'Máy CPAP', N'Thiết bị chăm sóc sức khỏe tại nhà', N'An Việt Demo', N'Máy CPAP để cạnh giường kèm ống nối và túi vận chuyển. Khay nước tháo rời được. Thông số minh họa: Màn hình màu, một khay nước 300 ml.', N'PRD-05', 14800000, 2);

-- Nếu thiếu số dư kho của SKU cũ, yêu cầu kiểm tra riêng thay vì tự đoán số dư.
IF EXISTS (SELECT 1 FROM @catalog c JOIN dbo.StoreProducts p ON p.Sku=c.Sku
           LEFT JOIN dbo.SalesInventory i ON i.ProductId=p.ProductId WHERE i.ProductId IS NULL)
    THROW 51001, N'SKU hiện hữu thiếu số dư kho. Kiểm tra trước khi nạp.', 1;
IF NOT EXISTS (SELECT 1 FROM @catalog c WHERE NOT EXISTS (SELECT 1 FROM dbo.StoreProducts p WHERE p.Sku=c.Sku))
BEGIN
    SELECT 0 AS InsertedProducts;
    RETURN;
END;

DECLARE @backup nvarchar(4000) = CONVERT(nvarchar(3800),SERVERPROPERTY('InstanceDefaultBackupPath'))
    + N'\StoreDev_before_catalog_' + CONVERT(nvarchar(36),NEWID()) + N'.bak';
BACKUP DATABASE MedicalEquipmentDB_StoreDev TO DISK=@backup WITH COPY_ONLY,CHECKSUM;
RESTORE VERIFYONLY FROM DISK=@backup WITH CHECKSUM;
PRINT @backup;

DECLARE @added TABLE (ProductId int PRIMARY KEY, Sku nvarchar(50) UNIQUE);
BEGIN TRY
    BEGIN TRANSACTION;
    IF DB_NAME() <> N'MedicalEquipmentDB_StoreDev' THROW 51000, N'Sai database.', 1;

    INSERT dbo.StoreProducts (Sku, Name, Category, Brand, Description, ImageKey, Price, IsQuoteOnly, IsActive)
        OUTPUT inserted.ProductId, inserted.Sku INTO @added
        SELECT c.Sku, c.Name, c.Category, c.Brand, c.Description, c.ImageKey, c.Price,
               CASE WHEN c.Price=0 THEN 1 ELSE 0 END, 1
        FROM @catalog c
        WHERE NOT EXISTS (SELECT 1 FROM dbo.StoreProducts p WITH (UPDLOCK,HOLDLOCK) WHERE p.Sku=c.Sku);

    INSERT dbo.SalesInventory (ProductId, OnHand, Reserved)
        SELECT a.ProductId, c.OnHand, 0 FROM @added a JOIN @catalog c ON c.Sku=a.Sku;

    IF EXISTS (SELECT 1 FROM @catalog c JOIN dbo.StoreProducts p ON p.Sku=c.Sku
               LEFT JOIN dbo.SalesInventory i ON i.ProductId=p.ProductId WHERE i.ProductId IS NULL)
        THROW 51001, N'SKU thiếu số dư kho.', 1;
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
SELECT COUNT(*) AS InsertedProducts FROM @added;
