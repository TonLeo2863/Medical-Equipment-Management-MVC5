# Nghiệm thu danh mục trình diễn · 05/12/2026

## SQL Server

Website dùng Windows Authentication vào `.\SQLEXPRESS`, database `MedicalEquipmentDB_StoreDev`. Checkpoint trước khi nạp là `c4113b6`. Bản sao lưu `StoreDev_before_catalog_3939A3F6-B3AE-436C-B277-1BFFA665A1FF.bak` nằm trong thư mục backup mặc định của instance. SQL Server ghi nhận `is_copy_only=1`, `has_backup_checksums=1`, hoàn tất lúc 12:04:41 giờ máy. RESTORE VERIFYONLY WITH CHECKSUM xác nhận bộ backup hợp lệ.

| Đối chiếu tại StoreDev | Trước nạp | Sau nạp |
| --- | ---: | ---: |
| Sản phẩm / số dư kho | 1 / 1 | 40 / 40 |
| Danh mục đang bán | 1 | 8 |
| Ảnh riêng trong SQL | 1 | 1 |
| Dòng giỏ / đơn hàng / báo giá | 1 / 0 / 0 | 1 / 0 / 0 |
| MED-001 giá / tồn / giữ | 850.000 / 20 / 0 | 850.000 / 20 / 0 |

Hai lần thực thi liên tiếp trả về **39** rồi **0** SKU mới. Truy vấn kiểm tra 39/39 SKU mới có thương hiệu, mô tả, khóa ảnh Gemini, trạng thái đang bán và số giữ bằng 0. Đã đối chiếu tên, SKU, danh mục, thương hiệu, giá, hình, hình thức bán và tồn khả dụng của 40 dòng SQL với bảng bàn giao. Có bốn SKU bán trực tiếp hết hàng. [Bảng chi tiết theo nhóm](../DATABASE/STORE_DEMO_CATALOG.md)

Số dòng và SHA-256 tính trên dữ liệu sắp theo khóa chính đã được so trước và sau khi nạp cho 27 bảng. Với StoreProducts và SalesInventory, dấu so sánh tính riêng trên MED-001. 25 bảng khác so toàn bộ dòng, gồm ảnh, tài khoản, giỏ và 16 bảng của hệ thống quản lý thiết bị. Hai thay đổi số dòng đúng bằng 39 sản phẩm và 39 số dư kho. Mô tả ngắn, mô tả chi tiết và thông số minh họa dùng chung trường Description. Script chỉ tham chiếu ảnh cục bộ theo ImageKey.

## Kết quả kiểm thử

**PASS** — Debug, Release và Razor Precompile trên .NET Framework 4.8. Hồi quy IIS Express/SQL/Edge ghi 388 PASS, gồm tám ca xóa mềm Module 2, luồng bán hàng qua các vai trò, chống đặt trùng, đặt đồng thời, hủy/hoàn giữ, báo giá hết hạn và chuyển báo giá thành đơn. ADMIN và MANAGER lần lượt tải hai ảnh khác nhau cho đúng SKU fixture, trang chi tiết trả ảnh đúng kích thước sau mỗi lần lưu. [Log hồi quy](StoreCatalog-regression.txt)

**PASS** — 50 kết quả từ lượt đối chiếu cửa hàng với SQL trên Edge. Đã vào từng nhóm và mở một sản phẩm mỗi nhóm ở cả 360/1366 px. Kiểm tra menu, số lượng nhóm, mục nổi bật, tìm theo tên/SKU, lọc theo nhóm/thương hiệu/giá/tồn, hai chiều sắp xếp tên và giá, toàn bộ bảy trang, định dạng đồng, thao tác báo giá và danh sách quản trị. Lượt đầu dừng do bộ chọn bảng trong script Playwright sai cú pháp XPath. Sau khi sửa bộ chọn, lượt hoàn chỉnh exit 0. [Log trình duyệt](StoreCatalog-browser.txt)

**PASS** — lượt bán hàng bổ sung đạt 90 PASS. Khách fixture thêm DEMO-CD02, SQL ghi đúng một ống nghe rồi khách bỏ khỏi giỏ. Máy chủ trả 409 khi yêu cầu mua trực tiếp DEMO-PB04 đã hết và DEMO-CD05 chỉ bán qua báo giá. Sau khi thu hồi fixture, số dòng và dấu đối chiếu của 27 bảng khớp mốc sau nạp. Bản xuất 40 SKU còn nguyên giá, hình thức bán, tham chiếu ảnh, tồn và giữ chỗ. Giỏ hiện hữu còn một dòng và hệ thống có 0 đơn hàng, 0 yêu cầu báo giá. [Log lượt bán hàng](StoreCatalog-sales.txt)

| Ảnh từ Edge | Desktop 1366 px | Mobile 360 px |
| --- | --- | --- |
| Trang chủ | [Mở ảnh](Screenshots/StoreCatalog/home-1366.png) | [Mở ảnh](Screenshots/StoreCatalog/home-360.png) |
| Danh mục theo dõi bệnh nhân | [Mở ảnh](Screenshots/StoreCatalog/category-1366.png) | [Mở ảnh](Screenshots/StoreCatalog/category-360.png) |
| Chi tiết DEMO-TD01 | [Mở ảnh](Screenshots/StoreCatalog/detail-1366.png) | [Mở ảnh](Screenshots/StoreCatalog/detail-360.png) |
| Kho bán của MANAGER | [Mở ảnh](Screenshots/StoreCatalog/sales-1366.png) | [Mở ảnh](Screenshots/StoreCatalog/sales-360.png) |

## Lệnh nghiệm thu

1. Nạp danh mục trên bản sao theo [hướng dẫn vận hành](../STORE_OPERATIONS.md). Chạy `Docs/QA/Run-FinalSmoke.ps1` theo hướng dẫn QA để kiểm tra bốn module, fixture đơn và báo giá.
2. Với bộ danh mục ở trạng thái bàn giao, đặt `MEDICAL_QA_PLAYWRIGHT_PYTHON` tới Python có Playwright cho Edge. Chạy `Docs/QA/Test-StoreCatalog.ps1 -CredentialFile <tệp-DPAPI> -ScreenshotDirectory <thư-mục-ảnh>`. Script khởi chạy IIS Express riêng, đối chiếu giao diện với SQL và chụp phần kho bán bằng tài khoản MANAGER.
3. Đặt `MEDICAL_QA_DEMO_CART=1` và chạy lại `Docs/QA/Run-FinalSmoke.ps1 -SalesOnly` để kiểm tra các thao tác giỏ với SKU trình diễn. Ca này cần DEMO-CD02 còn hàng, DEMO-PB04 hết hàng và DEMO-CD05 đang bán qua báo giá. Tất cả thao tác giỏ dùng khách fixture riêng.
