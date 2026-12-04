# Vận hành cửa hàng trên StoreDev

## Mở ứng dụng

Trên máy QA, mở MedicalEquipmentManagement.sln bằng Visual Studio với workload ASP.NET và targeting pack .NET Framework 4.8. Chọn dự án web, chạy IIS Express. Trang `/Store` dành cho khách, `/Account/Login` dành cho người dùng nội bộ. Cấu hình tích hợp dùng Windows Authentication và database MedicalEquipmentDB_StoreDev trên SQL Express cục bộ. Bản sao chứa dữ liệu của bốn module tại thời điểm backup. [ERD, script tạo database và phương án rollback](DATABASE/STORE_SCHEMA.md)

## Nghiệm thu bằng dữ liệu tổng hợp

1. Đăng nhập nội bộ bằng ADMIN hoặc MANAGER. Mở **Tài khoản → Quản lý bán hàng**. Chọn **Thêm sản phẩm**, nhập SKU mới, danh mục, thương hiệu, giá VND, chọn hình và nhập tồn đầu kỳ vào ô điều chỉnh tồn. SKU phải duy nhất. Với sản phẩm ngừng bán, bỏ chọn **Đang kinh doanh**. Chỉ xóa vật lý SKU chưa sử dụng và đã hết tồn.
2. Đăng nhập khách tại `/Store/Login` hoặc đăng ký qua `/Store/Register`. Vào **Tài khoản** để nhập người nhận, điện thoại và địa chỉ QA. Mở một trình duyệt riêng cho nhân viên để theo dõi trạng thái hai bên.
3. Tìm SKU, thêm vào giỏ, chọn **Đặt hàng**, chọn địa chỉ rồi xác nhận. Mở **Đơn hàng của tôi** để xem mã DH, địa chỉ, sản phẩm và đơn giá đã chốt. Khách có thể hủy khi đơn còn chờ xác nhận.
4. Trong quản trị bán hàng, ADMIN hoặc MANAGER duyệt đơn rồi phân công STAFF có quyền bán. Quyền này được cấp hoặc thu hồi ở cuối trang. STAFF được giao mở chi tiết đơn, chọn **Bắt đầu chuẩn bị → Xuất kho giao hàng → Hoàn tất**. Lúc xuất kho hệ thống trừ tồn và giữ chỗ. Lúc hoàn tất tổng đơn được tính vào doanh thu. Kiểm tra lịch sử trạng thái ở phía khách.
5. Với báo giá, khách chọn SKU và số lượng ở `/Store/Quote`. ADMIN hoặc MANAGER duyệt đơn giá và số ngày hiệu lực. Khách xác nhận mua, chọn địa chỉ giao. Giá duyệt được chốt trên đơn, hàng được giữ cùng giao dịch. Mỗi yêu cầu báo giá áp dụng cho một SKU.
6. Giỏ và đơn lưu SQL theo khách. Mỗi SKU có một số dư kho bán. Hình ảnh được chọn từ 10 hình Gemini cục bộ. Thông báo đơn mới thể hiện qua số đơn chờ và danh sách đơn của quản trị. Khách theo dõi các lần đổi trạng thái trong chi tiết đơn. Mốc này xử lý thanh toán ngoài hệ thống.

## Tài khoản nghiệm thu

Bộ nghiệm thu có sáu thông tin đăng nhập riêng gồm ADMIN, MANAGER, ENGINEER, STAFF thường, STAFF có quyền bán và CUSTOMER. Đăng nhập nội bộ bằng username, khách bằng email. Tệp `storeqa_*.clixml` trong `%LOCALAPPDATA%\MedicalEquipmentQA` được bảo vệ bằng Windows DPAPI của người dùng tạo. Đọc bằng PowerShell trong cùng tài khoản Windows. Lệnh dưới đây hiển thị tên đăng nhập để chọn đúng vai trò.

```powershell
$qaFile = Get-ChildItem "$env:LOCALAPPDATA\MedicalEquipmentQA\storeqa_*.clixml" |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
$accounts = Import-Clixml -LiteralPath $qaFile.FullName
$accounts | Select-Object UserName
```

Muốn lấy mật khẩu cho biểu mẫu đăng nhập trên máy QA, chọn đối tượng tương ứng trong `$accounts` và dùng phương thức `GetNetworkCredential().Password` trong phiên riêng. Để cấp bộ tài khoản mới có tên ngẫu nhiên, chạy `Docs/QA/New-StoreAcceptanceAccounts.ps1` sau khi build. Script kiểm tra DB_NAME, dùng transaction và chỉ thêm tài khoản.

## Chạy lại kiểm thử

Từ thư mục repo, dùng PowerShell 5.1. Build theo `.github/workflows/build.yml`, sau đó chạy `powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File Docs/QA/Run-FinalSmoke.ps1`. Thêm `-SalesOnly` để kiểm tra riêng Module 5. Harness yêu cầu cấu hình ứng dụng và kết nối QA cùng trỏ tới StoreDev. Fixture được tạo với tiền tố ngẫu nhiên, được thu hồi sau lượt chạy.

- `MEDICAL_QA_BARCODE_DECODER` trỏ đến zxing.dll net48.
- `MEDICAL_QA_WEBVIEW_EXECUTABLE` trỏ đến bản biên dịch hiện tại của Verify-Responsive.cs, cùng thư mục DLL WinForms/Core và WebView2Loader của WebView2.
- `MEDICAL_QA_PLAYWRIGHT_PYTHON` trỏ đến Python có Playwright chạy Edge. Đặt `MEDICAL_QA_STORE_SCREENSHOTS` thành thư mục ảnh cho lượt kiểm thử màn hình đơn, sản phẩm và hồ sơ ở 360/1366 px.
