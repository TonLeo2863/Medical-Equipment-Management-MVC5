# Module 5 · dữ liệu bán hàng

Ứng dụng tích hợp dùng một connection string tới StoreDev. Nhờ đó tài khoản nội bộ, quyền bán và phân công đều tham chiếu cùng UserId. Khách đăng ký trong Customers. Kho bán có một số dư cho mỗi SKU. Tồn khả dụng bằng OnHand trừ Reserved.

```mermaid
erDiagram
    Customers ||--o{ CustomerAddresses : "địa chỉ nhận"
    Customers ||--o{ CartItems : "giỏ hiện tại"
    StoreProducts ||--|| SalesInventory : "tồn vật lý và giữ chỗ"
    StoreProducts ||--o| StoreProductPhotos : "ảnh riêng JPEG"
    StoreProducts ||--o{ CartItems : "số lượng"
    Customers ||--o{ QuoteRequests : "yêu cầu"
    StoreProducts ||--o{ QuoteRequests : "một SKU mỗi báo giá"
    Customers ||--o{ SalesOrders : "sở hữu"
    QuoteRequests o|--o| SalesOrders : "chuyển một lần"
    SalesOrders ||--|{ SalesOrderItems : "snapshot"
    StoreProducts ||--o{ SalesOrderItems : "SKU nguồn"
    SalesOrders ||--|{ OrderStatusHistory : "thông báo tiến độ"
    Users ||--o| SalesStaff : "quyền bán của STAFF"
    Users o|--o{ SalesOrders : "được giao"
    Users o|--o{ OrderStatusHistory : "tác nhân nội bộ"
    Customers o|--o{ OrderStatusHistory : "tác nhân khách"
```

Mỗi khách có tối đa một dòng giỏ cho mỗi sản phẩm. Một đơn giữ khóa (CustomerId, RequestKey) duy nhất. SalesOrderItems lưu SKU, tên, đơn giá và số lượng. SalesOrders lưu người nhận, điện thoại, địa chỉ và tổng tiền khi tạo. Mã hiển thị dùng tiền tố DH và khóa chính duy nhất.

Giữ chỗ theo từng dòng đơn ở Pending, Confirmed và Preparing. Chuyển sang Shipping trừ OnHand và Reserved. Hủy trước khi xuất chỉ trừ Reserved. Doanh thu tính theo tổng đơn Completed. Báo giá áp dụng cho một SKU và số lượng đã yêu cầu, giá VND, thời hạn UTC. Phân quyền bán hàng dùng Users, Roles và SalesStaff. Không liên kết sản phẩm bán với EquipmentAssets.

## Cài đặt và khôi phục

1. Trên SQL Express cục bộ, chạy `sqlcmd -S .\SQLEXPRESS -E -b -f 65001 -d MedicalEquipmentDB_BetaTest -i MedicalEquipmentManagement/Database/04_CloneStoreDev.sql` khi chưa có StoreDev. Script ghi tệp backup mới vào thư mục SQL và xác minh trước khi restore.
2. Chạy `sqlcmd -S .\SQLEXPRESS -E -b -f 65001 -d MedicalEquipmentDB_StoreDev -i MedicalEquipmentManagement/Database/05_StoreSales.sql`. Script tạo backup riêng trước DDL, in đường dẫn và áp dụng một transaction. Khi chạy lại trên schema đã có, script dừng trước backup và DDL.
3. Chạy tiếp `sqlcmd -S .\SQLEXPRESS -E -b -f 65001 -d MedicalEquipmentDB_StoreDev -i MedicalEquipmentManagement/Database/06_StoreProductPhotos.sql`. Bước này backup và VERIFYONLY riêng trước khi thêm bảng ảnh. SKU cũ tiếp tục dùng ảnh Gemini theo ImageKey. SKU tải ảnh riêng dùng một bản JPEG chuẩn hóa trong SQL. Ảnh, giá và thay đổi tồn cùng commit trong thao tác lưu sản phẩm.
4. Dừng ghi nếu cần rollback. Với schema trống, sau khi kiểm tra backup, chạy 06_RollbackUnusedPhotos.sql rồi 05_RollbackEmptyStore.sql. Với dữ liệu đã phát sinh, giữ StoreDev và log, restore backup pre-06 hoặc pre-05 sang **tên và tệp mới** để đối chiếu, bàn giao dữ liệu phát sinh trước khi chuyển ứng dụng về phiên bản trước.
