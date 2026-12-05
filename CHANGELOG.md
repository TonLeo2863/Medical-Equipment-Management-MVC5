# Nhật ký thay đổi

## 05/12/2026 · Danh mục cửa hàng trình diễn

- Bổ sung script nhập 40 SKU theo tám danh mục trên StoreDev, có backup xác minh và bảo toàn SKU hiện hữu. Gom tám liên kết vào menu nhóm thiết bị trên giao diện Gemini, hiển thị số lượng theo nhóm, sản phẩm nổi bật và nhãn báo giá trong kho bán. [Danh sách sản phẩm](Docs/DATABASE/STORE_DEMO_CATALOG.md) · [Nghiệm thu](Docs/QA/STORE_CATALOG_ACCEPTANCE.md)

## 04/12/2026 · Bàn giao bán hàng trên StoreDev

- Cho phép quản trị tải ảnh PNG/JPEG riêng cho SKU, lưu cùng dữ liệu sản phẩm trong SQL. Bổ sung ca mua và xử lý đơn trực tiếp qua ba phiên Edge, kiểm tra biểu mẫu ở bảy kích thước và ảnh bàn giao desktop/mobile. [Kết quả](Docs/QA/MODULE5_ACCEPTANCE.md)

## 04/12/2026 · Module 5, nền SQL và hồi quy

- Bổ sung khách hàng độc lập, danh mục/giỏ SQL, đơn, tồn giữ, báo giá và dashboard bán hàng trên Gemini. ADMIN/MANAGER cấp quyền và giao đơn cho STAFF. Kiểm chứng cạnh tranh tồn, rollback, idempotency, phân quyền, hai kích thước màn hình giao dịch và hồi quy trên StoreDev. [Log](Docs/QA/Module5-integration.txt)

- Kiểm thử chọn lọc PR #7 với fixture và Edge. Tạo bản sao StoreDev, migration riêng, ERD và rollback schema trống. [Tiến độ](Docs/FINAL_PROGRESS.md)

## 04/12/2026 · Develop – rà soát PR #7

- Tích hợp có chọn lọc ý tưởng loại tài sản xóa mềm khỏi số đếm và danh sách mẫu thiết bị; vẫn giữ khóa ngoại, lịch sử và chặn xóa mẫu có bất kỳ tài sản tham chiếu nào.
- Chưa chạy kiểm thử Windows/IIS/SQL cho thay đổi này. Xem kế hoạch nghiệm thu tại [QA](Docs/QA/MODULE2_SOFT_DELETE_REVIEW.md). Backend bán hàng chưa triển khai trong checkpoint này.

## 03/12/2026 · Tích hợp Gemini

- Gắn bảng màu và bố cục ngang vào Razor, chuyển màn đăng nhập sang thẻ Gemini, bổ sung tab CRUD và tiến độ phiếu từ dữ liệu thật.
- Đồng bộ thống kê kho và danh sách tra cứu với cờ xóa mềm. Bổ sung hồi quy bằng tài sản fixture trên BetaTest.
- Sửa bộ lọc Chưa phân bổ theo khoa của tài sản. Bảng thiết bị giữ mã và giá mua dễ đọc khi cuộn ngang.
- Dashboard lấy dữ liệu theo quyền, khoa, năm và hạn cảnh báo. Khách vào cửa hàng với danh mục mẫu và giỏ theo phiên, có xác nhận đặt thử và báo giá.
- Mở rộng kiểm tra Edge WebView2 cho cửa hàng, điều hướng bàn phím và tài nguyên cục bộ. Bộ QA đối chiếu số dòng và checksum của 16 bảng BetaTest sau khi dọn fixture.
- Lượt bàn giao đạt 308 PASS, 0 FAIL. Đã lưu log và 21 ảnh từ IIS để nghiệm thu. [Kết quả và các mục NOT RUN thủ công](Docs/QA/GEMINI_REGRESSION_REPORT.md)

## Navbar cổ điển · fix/rc-classic-ui

- Khôi phục Navbar ngang, nền sáng, màu xanh dương, khung nội dung 1120 px và minh họa đăng nhập theo giao diện `793e386`. Nhóm Danh mục và Kho có nút mở riêng. Thanh điều hướng thu gọn thành nút Menu trên màn hình hẹp.
- Dropdown neo theo mép phải, có thể mở bằng bàn phím và đóng bằng Escape. Select và nhãn dropdown dùng chung mũi tên SVG cục bộ. Biểu mẫu, thông báo và vùng cuộn bảng kế thừa bản sửa nghiệm thu `dde840f`.
- Mở rộng kiểm thử Edge WebView2 đến 1366 px và kiểm tra vị trí từng bảng chọn. Workflow Windows chạy cả trên nhánh Navbar. Bản cập nhật giao diện dùng schema hiện có.

## Sửa nghiệm thu RC

- Sửa RC-005–007 khi MVC nhận mật khẩu chứa ký tự giống HTML. Bổ sung xác nhận mật khẩu, lỗi tiếng Việt theo trường và nút hiện/ẩn.
- Sửa RC-008–011 với Sidebar, ngăn di động, SVG cho select và thông báo tập trung. Sửa tràn ngang ở trang Import, Điều chuyển và Chi tiết thiết bị trên viewport 360 px.
- Bổ sung fixture Excel, SQL chỉ đọc, hướng dẫn nghiệm thu, quy chuẩn phát triển và workflow build Windows. Schema giữ nguyên.

## Nhánh phát hành đang kiểm thử

- Bổ sung quản lý tài khoản, đổi mật khẩu và đăng xuất POST. Tái xác nhận quyền và trạng thái tài khoản từ SQL Server.
- Chuyển dẫn xuất hash PBKDF2-SHA256 sang Windows CNG, giữ nguyên định dạng và tham số Beta.
- Tách người báo, kỹ sư được phân công và người hoàn thành phiếu. Lưu kết quả kỹ thuật và ánh xạ phiếu bảo trì.
- Ghi hiệu chuẩn, chỉ xét lịch gần nhất khi cảnh báo, bổ sung Dashboard và biểu đồ chạy ngoại tuyến.
- Đồng bộ quy tắc xóa mềm và đổi vị trí tài sản giữa MVC và API. Tăng kiểm tra role, đầu vào Excel và dữ liệu mã vạch.
- Thêm script nâng cấp BetaTest, cột tác nhân và khóa ngoại cho workflow, giữ dữ liệu lịch sử.
- Cập nhật chú thích kỹ thuật, hướng dẫn vận hành và tài liệu bảo vệ đồ án bằng tiếng Việt.

## Beta tích hợp

- Tích hợp ba module tài khoản, danh mục, phòng ban và kỹ thuật.
- Bổ sung Web API thiết bị với Session, antiforgery và handler cho PUT/DELETE.
- Sửa dữ liệu seed để chạy lặp và bổ sung báo cáo thử nghiệm Beta.
