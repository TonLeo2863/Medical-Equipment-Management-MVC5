# Bảng ánh xạ giao diện Gemini vào MVC5

Nền đã fetch `de4fdb25b18c004209ceddc48da1e8a23b0043f0`. Commit riêng của Module 2 `4615402` thay đổi WorkOrder và schema, không được nhập vào nhánh này. Thư mục nguồn chưa theo dõi được giữ tại chỗ.

Đã đọc 22 HTML (11 quản trị, 8 cửa hàng, 2 xác thực, 1 cổng), 5 CSS, 7 JavaScript và 3 Markdown. Bảy script qua `node --check`. Các href/src tương đối trong HTML trỏ tới tệp tồn tại. Dữ liệu mẫu nằm trong assets/js/mock-data.js, hình thiết bị được vẽ bằng SVG trong med-core.js. Bộ giao diện thiếu ảnh sản phẩm thực, view Razor cho cửa hàng và mẫu HTML riêng cho nhiều trang chi tiết/lịch sử.

| HTML nguồn | Controller / Action | View đích (dưới Views) | Model / ViewModel | Dữ liệu | Quyền | Thành phần | Trạng thái ban đầu |
|---|---|---|---|---|---|---|---|
| index.html | Home / Index | Home/Index | DashboardViewModel | Cổng công khai và tổng quan nội bộ | Công khai, bốn vai trò | Điểm vào cửa hàng | Đã đối chiếu |
| auth/login.html | Account / Login | Account/Login | LoginInput | Tên đăng nhập, mật khẩu, ModelState | Công khai | Thẻ đăng nhập, liên kết cửa hàng | Đã đối chiếu |
| admin/accounts.html | UserAdmin / Index, Edit, ResetPassword | UserAdmin/{Index,Edit,ResetPassword} | User, UserAdminInput, NewPasswordInput | Vai trò, trạng thái, xác nhận mật khẩu, POST | ADMIN | Bảng, biểu mẫu và thông báo | Đã đối chiếu |
| admin/change-password.html | Account / ChangePassword | Account/ChangePassword | ChangePasswordInput | Mật khẩu hiện tại, mới, xác nhận | Bốn vai trò | Biểu mẫu có hiện/ẩn | Đã đối chiếu |
| admin/catalog.html | Equipment / Index, Create, Edit, Details, Delete | Equipment/{Index,Create,Edit,Details,Delete,_History} | EquipmentAssetIndexViewModel, EquipmentAssetViewModel, EquipmentAsset | Lọc, phân trang, giá mua, Serial, mã quét, lịch sử | Bốn vai trò đọc, ADMIN/MANAGER ghi | Bảng, form và mã thật | Đã đối chiếu |
| admin/import-excel.html | Equipment / Import, DownloadImportTemplate | Equipment/Import | EquipmentImportViewModel | excelFile, mẫu .xlsx, lỗi theo dòng | ADMIN/MANAGER | Vùng chọn tệp multipart | Đã đối chiếu |
| admin/inventory.html | Inventory / Index, Transfer, TransferHistory | Inventory/{Index,Transfer,TransferHistory} | EquipmentAsset, AssetTransfer | Khoa nguồn/đích, vị trí, nhật ký | ADMIN/MANAGER | Thẻ thống kê và bảng | Đã đối chiếu |
| admin/repairs.html | WorkOrder / Index, Create, Details, Edit, Cancel | WorkOrder/{Index,Create,Details,Edit} | WorkOrder | Người báo, phân công, người kết thúc, kết quả | Bốn vai trò theo phiếu và thao tác | Tiến độ và lệnh server | Đã đối chiếu |
| admin/maintenance.html | Maintenance / Index, Create, Details, DeviceHistory, Upcoming | Maintenance/{Index,Create,Details,DeviceHistory,Upcoming} | MaintenanceRecord | Lịch, kỹ thuật viên, hạn kế tiếp | ADMIN/MANAGER/ENGINEER đọc, ADMIN/ENGINEER ghi | Bảng lịch và cảnh báo | Đã đối chiếu |
| admin/maintenance.html | Calibration / Index, Create | Calibration/{Index,Create} | CalibrationLog | Ngày và kết quả hiệu chuẩn | ADMIN/MANAGER/ENGINEER đọc, ADMIN/ENGINEER ghi | Bảng và biểu mẫu | Đã đối chiếu |
| admin/index.html | Home / Index | Home/Index | DashboardViewModel | Tài sản, phiếu, phân bổ, hạn, chi phí theo quyền | Bốn vai trò theo phạm vi | KPI, biểu đồ Chart.js | Đã đối chiếu |
| admin/system-states.html | Error / AccessDenied, NotFound, ServerError | Error/{AccessDenied,NotFound,ServerError} | Trạng thái HTTP | 403, 404, 500 | Công khai | Trạng thái lỗi | Đã đối chiếu |
| admin/master-data-preview.html | Category / Index, Create, Edit, Details, Delete | Category/{Index,Create,Edit,Details,Delete} | EquipmentCategory, KeywordSearchViewModel | CategoryCode, Name, IsActive | ADMIN/MANAGER | Form và xác nhận khóa ngoại | Đã đối chiếu |
| admin/master-data-preview.html | Supplier / Index, Create, Edit, Details, Delete | Supplier/{Index,Create,Edit,Details,Delete} | Supplier, KeywordSearchViewModel | Name, SupplierType, Phone, Email, IsActive | ADMIN/MANAGER | Form và xác nhận khóa ngoại | Đã đối chiếu |
| admin/master-data-preview.html | EquipmentModel / Index, Create, Edit, Details, Delete | EquipmentModel/{Index,Create,Edit,Details,Delete} | EquipmentModelIndexViewModel, EquipmentModelFormViewModel, EquipmentModel | ModelCode, ModelName, CategoryId, ManufacturerId, IsActive | ADMIN/MANAGER | Form và xác nhận khóa ngoại | Đã đối chiếu |
| admin/master-data-preview.html | Department / Index, Create, Edit, Details, Delete | Department/{Index,Create,Edit,Details,Delete} | Department | DepartmentCode, Name, Location, IsActive | ADMIN | Form và xác nhận khóa ngoại | Đã đối chiếu |
| customer/index.html | Store / Index | Store/Index | Danh mục mẫu độc lập | Sản phẩm nổi bật, nhóm hàng | Công khai | Xem trước | Đã đối chiếu |
| customer/products.html | Store / Products | Store/Products | Danh mục mẫu độc lập | Tìm kiếm, lọc và sắp xếp | Công khai | Xem trước | Đã đối chiếu |
| customer/product-detail.html | Store / Product | Store/Product | Danh mục mẫu độc lập | Thông số, ảnh, giá bán mẫu | Công khai | Xem trước | Đã đối chiếu |
| customer/cart.html | Store / Cart | Store/Cart | Danh mục mẫu độc lập | Số lượng, tạm tính | Công khai | Xem trước | Đã đối chiếu |
| customer/checkout.html | Store / Checkout | Store/Checkout | Danh mục mẫu độc lập | Tóm tắt giỏ và xác nhận mẫu | Công khai | Xem trước | Đã đối chiếu |
| customer/quote-request.html | Store / Quote | Store/Quote | Danh mục mẫu độc lập | Thiết bị cần báo giá | Công khai | Xem trước | Đã đối chiếu |
| customer/account.html | Store / Profile, Orders, Login | Store/Account | Danh mục mẫu độc lập | Hồ sơ minh họa, đơn hàng mẫu | Công khai | Xem trước | Đã đối chiếu |
| customer/info.html | Store / About, Contact, Service | Store/Info | Danh mục mẫu độc lập | Giới thiệu, liên hệ, dịch vụ | Công khai | Xem trước | Đã đối chiếu |
| auth/register.html | Store / Register | Store/Account | Danh mục mẫu độc lập | Xem trước đăng ký | Công khai | Xem trước | Đã đối chiếu |
| admin/sales-ext.html | Store / Sales | Store/Sales | Danh mục mẫu độc lập | Đơn hàng, sản phẩm và báo giá mẫu | ADMIN | Xem trước | Đã đối chiếu |

Các trường mã số thuế, xuất xứ, trưởng khoa và khoa của tài khoản chỉ có ở mẫu. Dùng khóa ngoại và giá trị enum của MVC5. Role switcher, đăng nhập, CRUD, mã QR, import, các phép nhân chi phí và biểu đồ mô phỏng thuộc mã demo. Phần trình bày có thể dùng lại gồm banner, minh họa, thẻ, bảng, thanh ngang và dropdown. Site.css đã có quy tắc cho body, bảng, nút, thẻ và form; tách CSS cửa hàng khỏi khu nội bộ, ánh xạ class tương thích cho form hiện hành.
