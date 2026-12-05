# Vận hành cửa hàng trên StoreDev

## Mở ứng dụng

Trên máy QA, mở MedicalEquipmentManagement.sln bằng Visual Studio với workload ASP.NET và targeting pack .NET Framework 4.8. Chọn dự án web, chạy IIS Express. Trang `/Store` dành cho khách, `/Account/Login` dành cho người dùng nội bộ. Cấu hình tích hợp dùng Windows Authentication và database MedicalEquipmentDB_StoreDev trên SQL Express cục bộ. Bản sao chứa dữ liệu của bốn module tại thời điểm backup. [ERD, script tạo database và phương án rollback](DATABASE/STORE_SCHEMA.md)

## Nghiệm thu bằng dữ liệu tổng hợp

Để chuẩn bị danh mục trên máy thành viên, dùng bản sao StoreDev đã áp dụng script 05 và 06, SQL Express và tài khoản Windows có quyền backup, xác minh backup và thêm sản phẩm. Từ thư mục gốc chạy:

```powershell
sqlcmd -S '.\SQLEXPRESS' -E -C -b -f 65001 -d MedicalEquipmentDB_StoreDev -i MedicalEquipmentManagement/Database/Demo_StoreCatalog.sql
```

Script kiểm tra tên database và instance. Khi cần thêm SKU, script tạo backup COPY_ONLY có CHECKSUM trong thư mục backup của SQL Server và chạy RESTORE VERIFYONLY trước transaction. Lỗi trong transaction sẽ hoàn tác các dòng vừa thêm. SQL in đường dẫn backup và số SKU đã thêm. Lần chạy đủ SKU trả về 0. Với máy mới chưa có MED-001, script tạo sản phẩm này bằng ảnh Gemini. Mọi SKU đã tồn tại giữ dữ liệu hiện hành, kể cả giá, ảnh và tồn người dùng đã sửa. SKU hiện hữu thiếu dòng kho sẽ khiến script dừng để người vận hành đối chiếu.

Tiền tố `DEMO-` dành cho danh mục trình diễn lâu dài. Giữ bộ dữ liệu này khi dọn fixture. Danh mục lấy từ trường Category. Trên trang chủ, mục nổi bật chọn tối đa bốn SKU trực tiếp còn hàng thuộc bốn nhóm khác nhau theo thứ tự SKU. Mỗi thẻ danh mục cho biết số sản phẩm đang bán. Liên kết **Xem nhóm** mở toàn bộ nhóm. [Tra cứu 40 SKU, giá và tồn](DATABASE/STORE_DEMO_CATALOG.md)

**Thay ảnh một SKU.** Đăng nhập ADMIN hoặc MANAGER, vào **Tài khoản → Quản lý bán hàng → Kho bán**, mở tên sản phẩm. Trong ô **Thay bằng ảnh riêng**, chọn JPEG/PNG tối đa 2 MB, 8 triệu điểm ảnh. Giữ điều chỉnh tồn bằng 0 nếu chỉ sửa ảnh, rồi chọn **Lưu sản phẩm**. Mở chi tiết SKU trên cửa hàng để xem kết quả. Nhiều SKU có thể dùng chung một hình Gemini. Khi tải ảnh riêng, hệ thống gắn JPEG mới với đúng ProductId. Để đổi lại, chọn **Hình 1…10** trong danh sách và lưu.

1. Đăng nhập nội bộ bằng ADMIN hoặc MANAGER. Mở **Tài khoản → Quản lý bán hàng**. Chọn **Thêm sản phẩm**, nhập SKU mới, danh mục, thương hiệu, giá VND, chọn hình và nhập tồn đầu kỳ vào ô điều chỉnh tồn. SKU phải duy nhất. Với sản phẩm ngừng bán, bỏ chọn **Đang kinh doanh**. Chỉ xóa vật lý SKU chưa sử dụng và đã hết tồn.
2. Đăng nhập khách tại `/Store/Login` hoặc đăng ký qua `/Store/Register`. Vào **Tài khoản** để nhập người nhận, điện thoại và địa chỉ QA. Mở một trình duyệt riêng cho nhân viên để theo dõi trạng thái hai bên.
3. Tìm SKU, thêm vào giỏ, chọn **Đặt hàng**, chọn địa chỉ rồi xác nhận. Mở **Đơn hàng của tôi** để xem mã DH, địa chỉ, sản phẩm và đơn giá đã chốt. Khách có thể hủy khi đơn còn chờ xác nhận.
4. Trong quản trị bán hàng, ADMIN hoặc MANAGER duyệt đơn rồi phân công STAFF có quyền bán. Quyền này được cấp hoặc thu hồi ở cuối trang. STAFF được giao mở chi tiết đơn, chọn **Bắt đầu chuẩn bị → Xuất kho giao hàng → Hoàn tất**. Lúc xuất kho hệ thống trừ tồn và giữ chỗ. Lúc hoàn tất tổng đơn được tính vào doanh thu. Kiểm tra lịch sử trạng thái ở phía khách.
5. Với báo giá, khách chọn SKU và số lượng ở `/Store/Quote`. ADMIN hoặc MANAGER duyệt đơn giá và số ngày hiệu lực. Khách xác nhận mua, chọn địa chỉ giao. Giá duyệt được chốt trên đơn, hàng được giữ cùng giao dịch. Mỗi yêu cầu báo giá áp dụng cho một SKU.
6. Giỏ và đơn lưu SQL theo khách. Mỗi SKU có một số dư kho bán. Khi lưu sản phẩm, chọn một trong 10 hình Gemini hoặc tải ảnh PNG/JPEG riêng (tối đa 2 MB, 8 triệu điểm ảnh). Ảnh riêng được lưu trong SQL dưới dạng JPEG với cạnh dài tối đa 1.400 px. Chọn lại ảnh thư viện để bỏ ảnh riêng. Quản trị thấy số đơn mới chờ xác nhận. Khách xem cập nhật mới trong **Đơn hàng của tôi** và lịch sử đầy đủ trong chi tiết đơn. Mốc này xử lý thanh toán ngoài hệ thống.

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

Trên máy nghiệm thu này, thư mục công cụ là `%TEMP%\MedBetaClean-WebView2-QA` với WebView2 SDK 1.0.3351.48. Để biên dịch lại mã kiểm tra sau khi đổi Verify-Responsive.cs, chạy trong thư mục repo:

```powershell
$sdk = Join-Path $env:TEMP 'MedBetaClean-WebView2-QA'
$source = (Resolve-Path Docs/QA/Verify-Responsive.cs).Path
$env:MEDICAL_QA_WEBVIEW_EXECUTABLE = Join-Path $sdk 'Verify-Module5.exe'
& "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe /platform:x64 `
    "/out:$env:MEDICAL_QA_WEBVIEW_EXECUTABLE" "/r:$sdk\Microsoft.Web.WebView2.Core.dll" `
    "/r:$sdk\Microsoft.Web.WebView2.WinForms.dll" /r:System.Web.Extensions.dll /r:System.Windows.Forms.dll /r:System.Drawing.dll $source
if ($LASTEXITCODE) { throw 'Biên dịch công cụ Edge thất bại.' }
$env:MEDICAL_QA_PLAYWRIGHT_PYTHON = "$env:TEMP\MedBetaClean-browser-QA\Scripts\python.exe"
$env:MEDICAL_QA_BARCODE_DECODER = "$env:TEMP\MedBetaClean-QA-ZXing-0.16.11\package\lib\net48\zxing.dll"
$env:MEDICAL_QA_STORE_SCREENSHOTS = Join-Path (Get-Location) 'Docs/QA/Screenshots/Module5'
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File Docs/QA/Run-FinalSmoke.ps1
```
