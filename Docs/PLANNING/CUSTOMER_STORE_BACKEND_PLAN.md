# Kế hoạch backend cửa hàng sau đợt tích hợp giao diện

## Ranh giới dữ liệu

Đợt giao diện sử dụng danh mục mẫu và giỏ tạm riêng của phiên xem thử. Các nghiệp vụ dưới đây cần được duyệt riêng trước khi thiết kế migration. Tài sản bệnh viện được nhận diện theo từng số serial, còn tồn bán hàng được quản lý theo SKU, lô và địa điểm. Giá niêm yết, thuế và chiết khấu thuộc miền bán hàng. Giá mua tài sản tiếp tục phục vụ quản lý nội bộ.

| Thực thể đề xuất | Quan hệ và quy tắc |
|---|---|
| StoreProducts | SKU duy nhất, tên thương mại, thông số, ảnh có nguồn, danh mục, giá bán và tiền tệ, trạng thái kinh doanh, chế độ báo giá. Cho phép ngừng bán trong khi giữ lịch sử đơn. |
| Customers | ID khách độc lập, thông tin liên hệ đã xác minh, địa chỉ theo mục đích giao hàng. Chính sách mật khẩu, khóa tài khoản và thời hạn lưu cần duyệt trước khi thu thập dữ liệu. |
| ShoppingCart và CartItems | Một giỏ mở theo khách hoặc phiên khách vãng lai. Dòng hàng duy nhất theo giỏ và SKU. Server tính lại giá, khả dụng và số lượng khi xác nhận. |
| SalesOrders | Chủ đơn, địa chỉ giao nhận tại thời điểm đặt, mã đơn duy nhất, trạng thái và tổng tiền. Khóa idempotency cho thao tác xác nhận. |
| SalesOrderItems | Khóa ngoại đơn, sản phẩm và bản chụp SKU, tên, giá, thuế, số lượng tại thời điểm đặt. |
| QuoteRequests và QuoteItems | Khách, thiết bị, số lượng, cấu hình và thời hạn báo giá. Lưu lịch sử báo giá đã gửi và người duyệt. |
| SalesInventory và StockReservations | Số tồn thực, giữ chỗ, thời hạn và kho bán. Khóa phiên bản hoặc transaction khi giữ chỗ, xuất hàng và hoàn tồn. |

## Quy trình và quyền

1. Khách xem danh mục, chọn số lượng và gửi yêu cầu đặt hàng. Server đối chiếu bảng giá và tồn bán, tạo đơn và giữ chỗ trong cùng giao dịch.
2. Nhân viên bán hàng phụ trách xem xét, xác nhận, giao hàng hoặc hủy. Mọi chuyển trạng thái cần ghi người thao tác và thời điểm. Khi hủy chỉ hoàn tồn một lần.
3. Khách cần cấu hình riêng gửi yêu cầu báo giá. Chỉ chuyển báo giá còn hiệu lực thành đơn sau khi khách xác nhận.
4. Xác thực khách có định danh, cookie và phạm vi riêng. Chỉ chủ đơn được xem đơn hoặc báo giá của mình. Người vận hành sử dụng quyền xử lý bán hàng được cấp phía server. Việc đăng ký khách hàng không tạo người dùng trong bảng Users nội bộ.

## Điều kiện triển khai

Cần thống nhất danh mục bán, nguồn giá, nghiệp vụ kho, quy tắc hủy, đồng ý xử lý dữ liệu và trách nhiệm hỗ trợ. Thiết kế DTO tránh trả giá vốn và dữ liệu nội bộ. Kiểm thử quyền sở hữu bản ghi, chống gửi trùng, giữ hàng đồng thời, hoàn tồn, đối soát tiền, sao lưu và rollback trên cơ sở dữ liệu thử nghiệm riêng. Thanh toán là một hạng mục độc lập cần thẩm định sau.
