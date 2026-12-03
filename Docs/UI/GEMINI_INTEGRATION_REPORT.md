# Bàn giao giao diện Gemini cho MVC5

Khách mở trang gốc sẽ vào cửa hàng. Người dùng có phiên nội bộ hợp lệ tiếp tục vào Dashboard theo vai trò. Nhánh tích hợp kế thừa Classic tại `de4fdb25b18c004209ceddc48da1e8a23b0043f0`. Đã fetch toàn bộ nhánh của origin trước khi chọn nền. Commit `4615402` thuộc nhánh thành viên và thay đổi cả mô hình kỹ thuật.

## Màn hình và nguồn dữ liệu

| Khu vực | Trang và thao tác có thể nghiệm thu | Nguồn |
|---|---|---|
| Tài khoản và khung chung | Đăng nhập, đăng xuất, danh sách, thêm/sửa, gán vai trò, kích hoạt, đặt lại/đổi mật khẩu, thông báo và trang 403/404/500. | Session gắn với tài khoản SQL. Form Razor, token, ModelState và xử lý PBKDF2 hiện hữu. |
| Danh mục và thiết bị | Danh mục, nhà cung cấp, mẫu máy, phòng ban, danh sách tài sản, form, chi tiết, xác nhận xóa, lịch sử, tìm kiếm, lọc, sắp xếp và phân trang theo controller tương ứng. | EF6. Giá mua, mã tài sản, Serial và quan hệ khoa/model do server đọc, kiểm tra và lưu. |
| Nhập và nhận diện | Tải mẫu .xlsx, nhập, kết quả và lỗi từng dòng, QR và Code 128. | Bộ xử lý Excel và tạo mã thật. Giữ trần 2 MiB và 2.000 dòng dữ liệu. |
| Kho và kỹ thuật | Phân bổ theo khoa, lọc kho trung tâm, điều chuyển, lịch sử. Báo hỏng, phân công, bắt đầu sửa, kết quả, hoàn thành/hủy phiếu. Bảo trì, hiệu chuẩn, lịch sử và hạn 15/30 ngày. | Dữ liệu SQL, transaction và khóa hiện hữu. Giữ riêng người báo, kỹ sư và người kết thúc phiếu. |
| Dashboard và API | Tổng tài sản và trạng thái, phiếu trong phạm vi, phân bổ, cảnh báo và chi phí theo năm/tháng. Bộ lọc khoa, thời gian và ngưỡng ngày. | HomeController và DashboardViewModel. Chart.js cục bộ. Web API 2 tiếp tục dùng Session và token đối với thao tác ghi. |
| Cửa hàng | Trang chủ, danh mục, tìm/lọc, chi tiết, giỏ, đặt thử, báo giá, đăng ký/đăng nhập khách, hồ sơ, đơn hàng mẫu, giới thiệu, liên hệ, bảo hành/bảo trì. ADMIN có trang xem trước bán hàng. | 10 sản phẩm thuộc 4 nhóm từ danh mục thương mại mẫu. Giỏ tách theo phiên. Nội dung tài khoản, liên hệ, đơn và báo giá có nhãn minh họa. |

[Bảng đối chiếu 22 HTML với controller/action/view/model](GEMINI_INTEGRATION_MAP.md) · [Kế hoạch backend cửa hàng](../PLANNING/CUSTOMER_STORE_BACKEND_PLAN.md)

## Đối chiếu bản HTML và trang chạy trên IIS

- Cửa hàng giữ navbar hai tầng, banner navy, lưới nhóm hàng, thẻ và minh họa SVG. Hai số liệu trên banner phản ánh danh mục demo. Chọn lọc và sắp xếp gửi GET để có URL chia sẻ được. Trang chi tiết dùng một minh họa chính trên mỗi SKU. Các góc nhìn dựng lại từ cùng một hình trong mẫu được lược bỏ.
- Navbar nội bộ vẫn nằm ngang. Nhãn vai trò lấy từ Session. Các nhóm lệnh tương ứng quyền thật trong MVC. Bảng tài khoản dùng toàn chiều rộng, có nhãn trạng thái và role. Các form CRUD là những trang riêng để giữ redirect, lỗi kiểm tra và thao tác quay lại.
- Dashboard giữ các thẻ có viền màu, icon và biểu đồ. Trường khoa, năm và thời hạn cảnh báo hiển thị cùng bộ lọc. Số thẻ và dữ liệu biểu đồ theo ViewModel hiện hành. Trạng thái máy dùng biểu đồ vành khuyên, phân bổ khoa và chi phí dùng Chart.js với dữ liệu SQL.
- Màn đăng nhập nội bộ dùng thẻ giữa trang của Gemini. Đăng ký/đăng nhập của khách có hồ sơ chỉ đọc. Checkout và liên hệ dùng dữ liệu minh họa sẵn để tránh thu thập thông tin cá nhân thật.
- Tên và định danh cá nhân trong một số cột được che khi lưu ảnh QA. Ảnh Dashboard được chụp trong lúc fixture còn tồn tại, nên số liệu có thể khác sau khi dọn.

[Ảnh trang chủ](../QA/Screenshots/GeminiIntegration/store-Index.png) · [Danh mục mua hàng](../QA/Screenshots/GeminiIntegration/store-Products.png) · [Dashboard ADMIN](../QA/Screenshots/GeminiIntegration/gemini-1366-dashboard.png) · [Dashboard STAFF](../QA/Screenshots/GeminiIntegration/BanGiao/dashboard-staff.png) · [Menu mobile](../QA/Screenshots/GeminiIntegration/gemini-360-menu.png)

## Quyết định về mã nguồn và dữ liệu

Giữ ứng dụng MVC5 hiện hữu, tách ba layout dựa trên nhu cầu tải CSS và xác thực. Controller mới duy nhất là StoreController cho khu vực khách hàng. Khách truy cập thẳng các trang cửa hàng, còn Home.Index điều hướng theo Session. Các thay đổi truy vấn nghiệp vụ giới hạn ở Inventory.Index. Chi tiết xem [báo cáo lỗi](../QA/GEMINI_BUG_REPORT.md).

NuGet, code thư viện, schema, connection string, migration và seed giữ phiên bản Classic. Mọi thao tác QA dùng BetaTest và fixture riêng. Bốn vai trò nội bộ tiếp tục được xác minh phía server. Thư mục MedicalEquipment-UI nguồn được giữ tại máy và thêm vào .gitignore. Project ghi rõ tài nguyên cần build/publish trong csproj.

## Mở lại và nghiệm thu

Đã chạy lại cả bốn module trên bản Release ngày 03/12/2026. Bộ hồi quy ghi 308 PASS gồm đối chiếu 16 bảng sau khi dọn dữ liệu kiểm thử. WebView2 đã chụp 21 ảnh từ IIS. [Log thực thi](../QA/Logs/gemini-handoff.log) · [Ảnh bàn giao và các mục chờ nghiệm thu thủ công](../QA/GEMINI_REGRESSION_REPORT.md)

Mở solution bằng Visual Studio 2022, restore theo packages.config, build và chạy IIS Express với BetaTest đã có. Kiểm tra liên kết **Đăng nhập quản trị** từ cửa hàng hoặc vào `/Account/Login`. Nhánh Classic giữ tại SHA nền để chạy đối chiếu. Lịch sử commit theo giai đoạn có trong [tiến độ](../FINAL_PROGRESS.md).

Đủ màn hình trong phạm vi giao diện đã giao. Thanh toán, đơn hàng bền vững, xác thực khách và tồn bán cần một đợt backend riêng. Kết quả tự động và các mục nghiệm thu người dùng được ghi ở [báo cáo hồi quy](../QA/GEMINI_REGRESSION_REPORT.md) và [checklist](../QA/MANUAL_ACCEPTANCE_GUIDE.md).
