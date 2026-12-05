# Quản lý trang thiết bị y tế

Ứng dụng đồ án môn Lập trình Web theo dõi từng thiết bị vật lý từ nhập kho, phân bổ, điều chuyển, bảo trì, hiệu chuẩn, sửa chữa đến thanh lý. Nền tảng gồm ASP.NET MVC 5, .NET Framework 4.8, Entity Framework 6, Razor, LINQ, SQL Server và ASP.NET Web API 2.

## Chạy trên Windows

Cửa hàng StoreDev có bộ trình diễn 40 sản phẩm thuộc tám nhóm. [Nạp danh mục và thay ảnh](Docs/STORE_OPERATIONS.md) · [Tra cứu SKU, giá và tồn](Docs/DATABASE/STORE_DEMO_CATALOG.md)

1. Dùng Visual Studio với gói phát triển ASP.NET và .NET Framework 4.8 Developer Pack. Cài IIS Express và SQL Server Express.
2. Mở `MedicalEquipmentManagement.sln` và Restore NuGet theo `packages.config`. Có thể chạy `MSBuild MedicalEquipmentManagement.sln /t:Restore /p:RestorePackagesConfig=true`.
3. Nhánh `develop` dùng `MedicalEquipmentDB_StoreDev` trên SQL Express cục bộ với Windows Authentication. Tạo bản sao từ BetaTest bằng script 04 nếu StoreDev chưa tồn tại.
4. Áp dụng script 05 và 06 theo thứ tự trên bản sao trước lần chạy đầu. Ứng dụng dùng schema có sẵn. [Script và ERD](Docs/DATABASE/STORE_SCHEMA.md)
5. Chọn MedicalEquipmentManagement làm Startup Project, build rồi chạy IIS Express bằng Ctrl+F5. Mở URL do Visual Studio hiển thị. Khách vào cửa hàng ở `/` hoặc `/Store`. Từ liên kết **Đăng nhập quản trị**, dùng tài khoản nội bộ được cấp để mở Dashboard. Mật khẩu do quản trị viên cung cấp riêng.

## Khách hàng và bán hàng trên develop

Khách đăng ký tài khoản ở cửa hàng, quản lý địa chỉ và giỏ, đặt hàng hoặc yêu cầu báo giá. Quản trị xử lý đơn và tồn kho bán trong **Tài khoản → Quản lý bán hàng**. [Hướng dẫn vận hành và truy cập tài khoản QA](Docs/STORE_OPERATIONS.md)

## Bản Gemini trước Module 5

Nhánh bàn giao là `feature/gemini-ui-integration`. Lần đầu có thể dùng `git fetch origin feature/gemini-ui-integration` và `git switch -c feature/gemini-ui-integration FETCH_HEAD` từ worktree sạch. Trang tài khoản khách và luồng đặt hàng/báo giá sử dụng dữ liệu minh họa. SQL cấp dữ liệu quản trị, còn danh mục cửa hàng được đóng gói cùng ứng dụng.

Lượt hồi quy bàn giao ngày 03/12/2026 đạt 308 PASS trên IIS Express, Edge WebView2 và BetaTest. Để nghiệm thu nhanh, mở cửa hàng và thử giỏ theo G-01/G-02, đăng nhập nội bộ và kiểm tra Dashboard, bảng thiết bị, kho theo G-04/G-05. G-06 dành cho thao tác bàn phím và cảm ứng trên thiết bị cá nhân. [Checklist](Docs/QA/MANUAL_ACCEPTANCE_GUIDE.md)

[Báo cáo tích hợp](Docs/UI/GEMINI_INTEGRATION_REPORT.md) · [Hồi quy và ảnh trình duyệt](Docs/QA/GEMINI_REGRESSION_REPORT.md) · [Log bàn giao](Docs/QA/Logs/gemini-handoff.log)

## Tài liệu

- [Hướng dẫn người dùng và Postman](Docs/USER_GUIDE.md)
- [Kiến trúc, mã nguồn và câu hỏi bảo vệ](Docs/SOURCE_CODE_GUIDE.md)
- [Đối chiếu Issues](Docs/PLANNING/REQUIREMENTS_TRACEABILITY.md)
- [Báo cáo kiểm thử](Docs/QA/FINAL_TEST_REPORT.md) và [ghi chú phát hành](Docs/RELEASE_NOTES.md)
- [Tiến độ bàn giao](Docs/FINAL_PROGRESS.md) và [changelog](CHANGELOG.md)
## Chạy bản Navbar cổ điển

Lần đầu, chạy `git fetch origin fix/rc-classic-ui` rồi `git switch -c fix/rc-classic-ui FETCH_HEAD`. Nếu đã có nhánh cục bộ, dùng `git switch fix/rc-classic-ui` và `git pull --ff-only origin fix/rc-classic-ui` khi worktree sạch. Các lệnh chỉ rõ nhánh để dùng được cả với bản clone chỉ theo dõi beta-projects. Mở solution, Restore NuGet, build và chạy IIS Express với BetaTest hiện tại. Nhánh kế thừa xử lý tài khoản và nghiệp vụ từ `dde840f`. Cập nhật từ bản đó chỉ cần mã nguồn, bỏ qua bước nâng cấp schema.

[Hướng dẫn nghiệm thu](Docs/QA/MANUAL_ACCEPTANCE_GUIDE.md) · [Dữ liệu mẫu](Docs/QA/TestData/README.md) · [Quy chuẩn đóng góp](CONTRIBUTING.md)
