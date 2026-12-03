# Hồi quy bản tích hợp Gemini

## Lượt bàn giao ngày 03/12/2026

Chạy toàn bộ `Run-FinalSmoke.ps1` từ 18:51 đến 18:57 (giờ Việt Nam) trên mã ứng dụng `ec6a74e` với bộ QA lưu tại `e6c6f33`. IIS Express phục vụ bản Release. Edge WebView2 chạy từ chương trình biên dịch lại bằng chính `Verify-Responsive.cs` trong nhánh. [Log bàn giao](Logs/gemini-handoff.log)

| Hạng mục | Kết quả | Bằng chứng |
|---|---|---|
| Restore, Debug, Release, Razor | 4 PASS | Restore có mạng kết thúc với mã 0, tìm thấy đủ 24 gói đúng phiên bản. Hai lượt Rebuild và aspnet_compiler kết thúc với mã 0. Rebuild có cảnh báo Access denied ở bước dọn tiến trình Roslyn của gói CodeDom. |
| Bốn module, cửa hàng và trình duyệt | 308 PASS, 0 FAIL, 0 BLOCKED, 0 NOT RUN trong script | 308 dòng PASS và 8 dòng BENCH, tiến trình trả mã 0. Ca cuối so sánh dữ liệu sau khi dọn fixture. Phạm vi từng module và từng ca có trong log. |
| SQL sau hồi quy | PASS | Số dòng và checksum khớp trên 16 bảng trước/sau lượt chạy và trước/sau tương tác cửa hàng. Truy vấn độc lập sau cùng trả về MedicalEquipmentDB_BetaTest, 0 tài khoản và 0 tài sản có tiền tố rcqa_. |
| Nghiệm thu thủ công còn lại | 4 nhóm NOT RUN | Điện thoại vật lý, máy quét cầm tay, xác nhận thẩm mỹ của chủ dự án và tình huống chỉ còn một ADMIN hoạt động. |

Log TEMP `gemini-release.log` của checkpoint kết thúc lúc 17:51 với 307 dòng PASS. Lượt bàn giao bổ sung một phép đối chiếu 16 bảng sau khi dọn fixture. Các số đếm Classic và các lượt trước dưới đây chỉ dùng tra lịch sử.

## Môi trường và cách đọc kết quả

Ứng dụng được chạy bằng Visual Studio 2022 MSBuild, .NET Framework 4.8, IIS Express, Edge WebView2 và SQL Server Express trên Windows. Database được xác minh qua cấu hình ứng dụng và DB_NAME trước khi ghi fixture. Mốc Classic là 249 dòng PASS. Mỗi dòng PASS là một phép xác nhận hoặc một nhóm thao tác trong script. Các lượt dưới đây đếm độc lập.

| Phiên | Kết quả | Bằng chứng và phạm vi |
|---|---|---|
| Rà soát nguồn | PASS | 22 HTML, 7 JS ngoài, 21 khối JS nội tuyến, đường dẫn tương đối trong HTML. Phân biệt JS trình bày, dữ liệu mẫu và JS giả lập. |
| Đăng nhập và tài khoản | 6 PASS, 0 FAIL | Edge thực hiện RC-005/006/007, validation, nhập mật khẩu chứa ngoặc góc và thử lại các mật khẩu. |
| Danh mục | 36 PASS, 0 FAIL | IIS và SQL, CRUD danh mục, nhà cung cấp, mẫu, khoa và tài sản. |
| Kho sau sửa xóa mềm | 44 PASS, 0 FAIL | Cùng nhóm danh mục và tám phép xác nhận về danh sách, bốn thẻ kho, dữ liệu SQL. |
| Kỹ thuật, sau đó Dashboard | Mỗi lượt 257 PASS, 0 FAIL | Hai lượt đầy đủ chạy độc lập. Quy trình bốn vai trò, transaction, Excel, QR/Barcode, biểu đồ thực và responsive. |
| NuGet, Debug, Release và Razor | PASS | Restore theo packages.config, đủ 24 thư mục gói đúng phiên bản. Hai cấu hình MSBuild và aspnet_compiler kết thúc với exit 0. Restore đầu trong sandbox có NU1900 khi truy vấn nuget.org. Restore có kết nối đã chạy lại thành công. |
| Hợp đồng form | PASS kiểm tra tĩnh | So với de4fdb2, cùng khai báo model và số lần xuất hiện các helper form, token, validation, hidden, multipart trong 52 view hiện hữu ngoài Shared. Kiểm thử IIS/Edge bên dưới kiểm tra hành vi thực tế. |

## Phạm vi kiểm tra trên IIS và trình duyệt

- Xác minh đăng nhập và POST logout cả ADMIN, MANAGER, ENGINEER và STAFF. Kiểm tra token, thu hồi phiên khi vô hiệu hóa, từ chối phương thức sai, lọc menu và quyền ghi phía server. Đổi, đặt lại và tạo mật khẩu qua form, xác nhận kết quả bằng lượt đăng nhập mới.
- CRUD danh mục, nhà cung cấp, mẫu, khoa phòng và tài sản. Phân trang/sắp xếp, giá mua, kiểm tra liên kết và xóa mềm. Nhập Excel bằng file thực, kiểm tra dòng thành công, lỗi, mã/Serial trùng, tham chiếu sai, giá âm, tệp hỏng và tệp lớn. Giải mã ảnh QR và barcode thành Serial bằng ZXing.Net.
- Điều chuyển cạnh tranh và rollback, kiểm tra vị trí cùng nhật ký. STAFF báo phiếu, MANAGER phân công, ENGINEER xử lý và hoàn thành, kiểm tra tác nhân và kết quả kỹ thuật. Bảo trì, hiệu chuẩn, cảnh báo và trạng thái khi còn phiếu mở.
- Dashboard đối chiếu trạng thái, tổng tài sản, chi phí 12 tháng và ngưỡng 15/30 ngày theo khoa. Dashboard STAFF có phạm vi phiếu riêng và ẩn biểu đồ chi phí. GET/POST/PUT/DELETE của API, DTO JSON và mã HTTP 200/201/204/400/401/403/404/409. Kiểm tra trang lỗi 403/404/500 của MVC.
- Cửa hàng kiểm tra truy cập công khai, tìm SKU, nhóm và giá, sắp xếp, phân trang, kết quả trống, chi tiết, giỏ riêng giữa hai phiên, tổng tiền, đặt thử và báo giá. Các màn hình khách không có trường nhập mật khẩu, email hay số điện thoại. So số dòng và checksum 16 bảng ngay trước/sau tương tác cửa hàng.
- Edge mở 23 URL nội bộ và 13 màn hình cửa hàng ở 360, 390, 768, 1024, 1280, 1366 và 1920 px. Kiểm tra chiều rộng toàn trang, phím Enter/Escape, focus, biên dropdown, form trên mobile và Chart.js. Tất cả yêu cầu HTTP ngoài origin IIS bị chặn trong phép kiểm tra tài nguyên ngoại tuyến.

## Ảnh thực tế

Edge đã chụp lại 21 ảnh. Đối chiếu SHA-256 với bộ ảnh tại checkpoint cho thấy 14 tệp giống từng byte. Bảy ảnh khác được lưu riêng trong [thư mục ảnh bàn giao](Screenshots/GeminiIntegration/BanGiao/). Bảng dưới dẫn đến 21 ảnh của lượt bàn giao.

| Phạm vi | Ảnh |
|---|---|
| Khách hàng | [Trang chủ](Screenshots/GeminiIntegration/store-Index.png) · [Danh mục](Screenshots/GeminiIntegration/store-Products.png) · [Chi tiết](Screenshots/GeminiIntegration/store-Product-PRD-01.png) · [Giỏ](Screenshots/GeminiIntegration/store-cart.png) |
| Tài khoản | [Đăng nhập](Screenshots/GeminiIntegration/gemini-1280-dang-nhap.png) · [Quản trị tài khoản](Screenshots/GeminiIntegration/BanGiao/tai-khoan.png) |
| Dashboard | [ADMIN](Screenshots/GeminiIntegration/gemini-1366-dashboard.png) · [STAFF](Screenshots/GeminiIntegration/BanGiao/dashboard-staff.png) |
| Thiết bị | [Danh sách](Screenshots/GeminiIntegration/tai-san.png) · [Thêm](Screenshots/GeminiIntegration/them-tai-san.png) · [Sửa](Screenshots/GeminiIntegration/BanGiao/sua-tai-san.png) |
| Kho và kỹ thuật | [Kho](Screenshots/GeminiIntegration/BanGiao/kho.png) · [Điều chuyển](Screenshots/GeminiIntegration/dieu-chuyen.png) · [Phiếu](Screenshots/GeminiIntegration/BanGiao/phieu-sua-chua.png) · [Bảo trì](Screenshots/GeminiIntegration/BanGiao/bao-tri.png) · [Hiệu chuẩn](Screenshots/GeminiIntegration/BanGiao/hieu-chuan.png) |
| Di động và dropdown | [Login 390](Screenshots/GeminiIntegration/gemini-390-dang-nhap.png) · [Form 360](Screenshots/GeminiIntegration/gemini-360-tao-tai-khoan.png) · [Menu nội bộ](Screenshots/GeminiIntegration/gemini-360-menu.png) · [Menu cửa hàng](Screenshots/GeminiIntegration/store-menu-mobile.png) · [Menu kỹ thuật](Screenshots/GeminiIntegration/gemini-1280-ky-thuat.png) |

## Chạy lại bộ QA

1. Build Release và xác minh Web.config trỏ đúng BetaTest. Dùng Windows PowerShell, IIS Express và tài khoản Windows có quyền đối với database này.
2. Biên dịch `Verify-Responsive.cs` bằng csc x64 của .NET Framework thành WinExe, tham chiếu System.Drawing, System.Windows.Forms, System.Web.Extensions cùng Microsoft.Web.WebView2.Core và Microsoft.Web.WebView2.WinForms (SDK 1.0.3351.48, net462). Đặt hai DLL WebView2 và WebView2Loader.dll x64 cạnh exe.
3. Đặt `MEDICAL_QA_WEBVIEW_EXECUTABLE` trỏ đến exe vừa biên dịch, `MEDICAL_QA_BARCODE_DECODER` trỏ đến zxing.dll của ZXing.Net 0.16.11 net48, `MEDICAL_QA_SCREENSHOTS` trỏ đến thư mục ảnh của lượt chạy. Chỉ dùng thư mục GeminiIntegration khi muốn cập nhật bộ ảnh này.
4. Chạy `powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File Docs/QA/Run-FinalSmoke.ps1` từ gốc repo. Tùy chọn -Port chọn cổng trống. Hai chế độ -CatalogOnly và -BrowserOnly hỗ trợ kiểm tra theo giai đoạn. Script dừng IIS và dọn đúng fixture trong finally.

Trên máy bàn giao, các DLL của SDK và loader x64 đã nằm cùng thư mục QA trong TEMP. Để chạy lại từ gốc repository bằng Windows PowerShell, dùng các lệnh sau. Mỗi lượt lưu ảnh vào một thư mục mới.

```powershell
$qaTools = Join-Path $env:TEMP 'MedBetaClean-WebView2-QA'
$env:MEDICAL_QA_WEBVIEW_EXECUTABLE = Join-Path $qaTools 'Verify-GeminiHandoff.exe'
$env:MEDICAL_QA_BARCODE_DECODER = Join-Path $env:TEMP 'MedBetaClean-QA-ZXing-0.16.11\package\lib\net48\zxing.dll'
$env:MEDICAL_QA_SCREENSHOTS = Join-Path $env:TEMP ('gemini-photos-' + [Guid]::NewGuid())
& "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe /platform:x64 `
    "/out:$env:MEDICAL_QA_WEBVIEW_EXECUTABLE" /r:System.Web.Extensions.dll /r:System.Drawing.dll `
    /r:System.Windows.Forms.dll "/r:$qaTools\Microsoft.Web.WebView2.Core.dll" `
    "/r:$qaTools\Microsoft.Web.WebView2.WinForms.dll" (Resolve-Path Docs/QA/Verify-Responsive.cs).Path
if ($LASTEXITCODE -ne 0) { throw 'Biên dịch bộ kiểm tra Edge thất bại.' }
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File Docs/QA/Run-FinalSmoke.ps1
```

**NOT RUN trong nghiệm thu người dùng** gồm thao tác trên điện thoại vật lý, quét bằng máy cầm tay, đánh giá thẩm mỹ của chủ đồ án và diễn tập hạ quyền ADMIN hoạt động cuối cùng trên môi trường chỉ còn một ADMIN. Mã bảo vệ ADMIN kế thừa Classic. Phép thử máy quét ở báo cáo kỹ thuật sử dụng bộ giải mã ảnh. Schema mới, seed và thanh toán ở ngoài phạm vi.
