# Bảng ánh xạ giao diện Gemini vào MVC5

Nền đã fetch `de4fdb25b18c004209ceddc48da1e8a23b0043f0`. Commit riêng của Module 2 `4615402` thay đổi WorkOrder và schema, không được nhập vào nhánh này. Thư mục nguồn chưa theo dõi được giữ tại chỗ.

Đã đọc 22 HTML (11 quản trị, 8 cửa hàng, 2 xác thực, 1 cổng), 5 CSS, 7 JavaScript và 3 Markdown. Bảy script ngoài và 21 khối JavaScript nội tuyến qua `node --check`. Các href/src tương đối trong HTML trỏ tới tệp tồn tại. Dữ liệu mẫu nằm trong assets/js/mock-data.js, hình thiết bị được vẽ bằng SVG trong med-core.js. Bộ giao diện thiếu ảnh sản phẩm thực, view Razor cho cửa hàng và mẫu HTML riêng cho nhiều trang chi tiết/lịch sử.

| HTML nguồn | Controller / Action | View đích (dưới Views) | Model / ViewModel | Dữ liệu | Quyền | Thành phần | Trạng thái bàn giao |
|---|---|---|---|---|---|---|---|
| index.html | Home / Index → Store / Index | Home/Index, Store/Index | DashboardViewModel, StoreCatalog | Cổng công khai và tổng quan nội bộ | Công khai, bốn vai trò | Điểm vào cửa hàng | Đã tích hợp |
| auth/login.html | Account / Login | Account/Login | LoginInput | Tên đăng nhập, mật khẩu, ModelState | Công khai | Thẻ đăng nhập, liên kết cửa hàng | Đã tích hợp |
| admin/accounts.html | UserAdmin / Index, Edit, ResetPassword | UserAdmin/{Index,Edit,ResetPassword} | User, UserAdminInput, NewPasswordInput | Vai trò, trạng thái, xác nhận mật khẩu, POST | ADMIN | Bảng, biểu mẫu và thông báo | Đã tích hợp |
| admin/change-password.html | Account / ChangePassword | Account/ChangePassword | ChangePasswordInput | Mật khẩu hiện tại, mới, xác nhận | Bốn vai trò | Biểu mẫu có hiện/ẩn | Đã tích hợp |
| admin/catalog.html | Equipment / Index, Create, Edit, Details, Delete, QrCode, Barcode | Equipment/{Index,Create,Edit,Details,Delete,_History} | EquipmentAssetIndexViewModel, EquipmentAssetViewModel, EquipmentAsset | Lọc, phân trang, giá mua, Serial, mã quét, lịch sử | Bốn vai trò đọc, ADMIN/MANAGER ghi | Bảng, form và mã thật | Đã tích hợp |
| admin/import-excel.html | Equipment / Import, DownloadImportTemplate | Equipment/Import | EquipmentImportViewModel | excelFile, mẫu .xlsx, lỗi theo dòng | ADMIN/MANAGER | Vùng chọn tệp multipart | Đã tích hợp |
| admin/inventory.html | Inventory / Index, Transfer, TransferHistory | Inventory/{Index,Transfer,TransferHistory} | EquipmentAsset, AssetTransfer | Khoa nguồn/đích, vị trí, nhật ký | ADMIN/MANAGER | Thẻ thống kê và bảng | Đã tích hợp |
| admin/repairs.html | WorkOrder / Index, Create, Details, Edit, Cancel | WorkOrder/{Index,Create,Details,Edit} | WorkOrder | Người báo, phân công, người kết thúc, kết quả | Bốn vai trò theo phiếu và thao tác | Tiến độ và lệnh server | Đã tích hợp |
| admin/maintenance.html | Maintenance / Index, Create, Details, DeviceHistory, Upcoming | Maintenance/{Index,Create,Details,DeviceHistory,Upcoming} | MaintenanceRecord | Lịch, kỹ thuật viên, hạn kế tiếp | ADMIN/MANAGER/ENGINEER đọc, ADMIN/ENGINEER ghi | Bảng lịch và cảnh báo | Đã tích hợp |
| admin/maintenance.html | Calibration / Index, Create | Calibration/{Index,Create} | CalibrationLog | Ngày và kết quả hiệu chuẩn | ADMIN/MANAGER/ENGINEER đọc, ADMIN/ENGINEER ghi | Bảng và biểu mẫu | Đã tích hợp |
| admin/index.html | Home / Index | Home/Index | DashboardViewModel | Tài sản, phiếu, phân bổ, hạn, chi phí theo quyền | Bốn vai trò theo phạm vi | KPI, biểu đồ Chart.js | Đã tích hợp |
| admin/system-states.html | Error / AccessDenied, NotFound, ServerError | Error/{AccessDenied,NotFound,ServerError} | Trạng thái HTTP | 403, 404, 500 | Công khai | Trạng thái lỗi | Đã tích hợp |
| admin/master-data-preview.html | Category / Index, Create, Edit, Details, Delete | Category/{Index,Create,Edit,Details,Delete} | EquipmentCategory, KeywordSearchViewModel | CategoryCode, Name, IsActive | ADMIN/MANAGER | Form và xác nhận khóa ngoại | Đã tích hợp |
| admin/master-data-preview.html | Supplier / Index, Create, Edit, Details, Delete | Supplier/{Index,Create,Edit,Details,Delete} | Supplier, KeywordSearchViewModel | Name, SupplierType, Phone, Email, IsActive | ADMIN/MANAGER | Form và xác nhận khóa ngoại | Đã tích hợp |
| admin/master-data-preview.html | EquipmentModel / Index, Create, Edit, Details, Delete | EquipmentModel/{Index,Create,Edit,Details,Delete} | EquipmentModelIndexViewModel, EquipmentModelFormViewModel, EquipmentModel | ModelCode, ModelName, CategoryId, ManufacturerId, IsActive | ADMIN/MANAGER | Form và xác nhận khóa ngoại | Đã tích hợp |
| admin/master-data-preview.html | Department / Index, Create, Edit, Details, Delete | Department/{Index,Create,Edit,Details,Delete} | Department | DepartmentCode, Name, Location, IsActive | ADMIN | Form và xác nhận khóa ngoại | Đã tích hợp |
| customer/index.html | Store / Index | Store/Index | StoreCatalog | Sản phẩm nổi bật, nhóm hàng | Công khai | Xem trước | Đã tích hợp demo |
| customer/products.html | Store / Products | Store/Products | StoreListing | Tìm kiếm, lọc và sắp xếp | Công khai | Xem trước | Đã tích hợp demo |
| customer/product-detail.html | Store / Product | Store/Product | StoreProduct | Thông số, ảnh, giá bán mẫu | Công khai | Xem trước | Đã tích hợp demo |
| customer/cart.html | Store / Cart | Store/Cart | List&lt;StoreCartLine&gt; | Số lượng, tạm tính | Công khai | Xem trước | Đã tích hợp demo |
| customer/checkout.html | Store / Checkout | Store/Checkout | List&lt;StoreCartLine&gt; | Tóm tắt giỏ và xác nhận mẫu | Công khai | Xem trước | Đã tích hợp demo |
| customer/quote-request.html | Store / Quote | Store/Quote | StoreProduct[] | Thiết bị cần báo giá | Công khai | Xem trước | Đã tích hợp demo |
| customer/account.html | Store / Profile, Orders, Login | Store/Account | Trang chỉ đọc theo action | Hồ sơ minh họa, đơn hàng mẫu | Công khai | Xem trước | Đã tích hợp demo |
| customer/info.html | Store / About, Contact, Service | Store/Info | Trang chỉ đọc theo action | Giới thiệu, liên hệ, dịch vụ | Công khai | Xem trước | Đã tích hợp demo |
| auth/register.html | Store / Register | Store/Account | Trang chỉ đọc theo action | Xem trước đăng ký | Công khai | Xem trước | Đã tích hợp demo |
| admin/sales-ext.html | Store / Sales | Store/Sales | StoreProduct[] | Đơn hàng, sản phẩm và báo giá mẫu | ADMIN | Xem trước | Đã tích hợp demo |

Các trường mã số thuế, xuất xứ, trưởng khoa và khoa của tài khoản chỉ có ở mẫu. Dùng khóa ngoại và giá trị enum của MVC5. Role switcher, đăng nhập, CRUD, mã QR, import, các phép nhân chi phí và biểu đồ mô phỏng thuộc mã demo. Phần trình bày có thể dùng lại gồm banner, minh họa, thẻ, bảng, thanh ngang và dropdown. Site.css đã có quy tắc cho body, bảng, nút, thẻ và form; tách CSS cửa hàng khỏi khu nội bộ, ánh xạ class tương thích cho form hiện hành.
