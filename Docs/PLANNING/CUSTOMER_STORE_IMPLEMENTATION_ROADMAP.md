# Lộ trình triển khai backend bán hàng trên develop

Lộ trình được lập tại checkpoint 16114c4, khi cửa hàng còn dùng danh mục JSON và giỏ Session. Tiến độ triển khai trên develop và bằng chứng nghiệm thu được cập nhật tại [tiến độ](../FINAL_PROGRESS.md) và [báo cáo Module 5](../QA/MODULE5_ACCEPTANCE.md).

## Mốc A – chuẩn bị và bảo toàn hệ thống
- Kiểm thử lại M2-SD và 308 ca lịch sử, bật CI cho develop nếu có quyền sửa workflow.
- Dùng bản sao database QA cô lập, backup CHECKSUM, RESTORE VERIFYONLY; cập nhật quy tắc database trước khi ghi vào bản sao. Không thao tác database gốc hoặc BetaTest dùng chung.
- Script DDL riêng có guard tên database, transaction, XACT_ABORT, FK, UNIQUE, CHECK và phương án rollback. Không tự migrate ở startup. Giữ nguyên toàn bộ bảng hiện hữu.

## Mốc B – danh mục và tài khoản khách
- StoreProducts: SKU duy nhất, giá bán VND decimal, trạng thái bán, ảnh hợp lệ, sản phẩm cần báo giá; không lấy PurchasePrice làm giá bán. Dùng danh mục bán riêng.
- Customers: định danh riêng Users nội bộ, email chuẩn hóa duy nhất, hash bằng helper mật khẩu hiện có, CSRF, xác thực phía server, đổi mật khẩu và thu hồi phiên; tránh lộ thông tin tồn tại tài khoản, giới hạn đăng nhập. Chỉ thu dữ liệu cần cho giao nhận, không lưu bí mật trong Git.
- Trang Razor Gemini giữ layout hiện có; chỉ bỏ nhãn demo khi tính năng thực sự hoạt động.

## Mốc C – đặt hàng xuyên suốt (ưu tiên MVP)
- Giỏ hàng theo khách; khách vãng lai có thể xem và chuẩn bị giỏ, cần xác thực trước xác nhận. Server đọc giá và tồn từ SQL, không tin giá gửi từ client.
- SalesOrders, SalesOrderItems: mã đơn duy nhất, khách sở hữu, địa chỉ snapshot, SKU/tên/giá/số lượng snapshot, khóa idempotency duy nhất theo khách, tổng tiền server tính.
- SalesInventory, StockReservations: tồn bán riêng EquipmentAssets; giữ hàng cùng transaction tạo đơn; chống vượt tồn bằng khóa hoặc cập nhật có điều kiện; hủy hoàn giữ chỗ đúng một lần; xuất hàng trừ tồn đúng một lần.
- OrderStatusHistory ghi tác nhân, thời điểm, chuyển trạng thái. Chờ xác nhận -> Đã xác nhận -> Đang chuẩn bị -> Đã giao; hủy theo chính sách trước khi xuất hàng. Không thanh toán trực tuyến ở mốc này.
- ADMIN/MANAGER xem và xác nhận đơn; STAFF chỉ xử lý đơn được giao khi có quyền bán hàng riêng, ENGINEER không có quyền. Khách chỉ xem và hủy đơn của mình theo trạng thái. Không cho client tự chọn chủ đơn hoặc tác nhân.

## Mốc D – báo giá và báo cáo
- QuoteRequests/QuoteItems, trạng thái, giá và thời hạn snapshot; chỉ chuyển báo giá được duyệt, còn hiệu lực, được khách xác nhận thành đơn; chống chuyển trùng.
- Dashboard bán hàng tách khỏi thống kê bệnh viện; doanh thu chỉ ghi nhận theo đơn hoàn tất theo định nghĩa đã công bố, không coi đơn chờ là tiền thực thu.
- Thông báo trạng thái trong ứng dụng, không gửi email/SMS thật nếu chưa cấu hình và duyệt.

## Điều kiện bàn giao
- Debug/Release/Razor, hồi quy 4 module, smoke IIS/SQL/Edge; đăng ký/đăng nhập khách, đặt hàng -> quản lý thấy đơn -> duyệt -> giao -> khách xem trạng thái.
- Test quyền truy cập URL/POST, IDOR giữa hai khách, CSRF, giả giá, gửi trùng, hai khách tranh hàng cuối, hủy/hoàn giữ chỗ, báo giá hết hạn, lỗi transaction và rollback. Kiểm tra tài sản bệnh viện không thay đổi.
- Commit tiếng Việt UTF-8 theo từng mốc; cập nhật changelog, schema, tài liệu và PASS/FAIL/BLOCKED/NOT RUN có bằng chứng. Chỉ push develop; không merge main hoặc đóng PR #7 khi chưa review.
