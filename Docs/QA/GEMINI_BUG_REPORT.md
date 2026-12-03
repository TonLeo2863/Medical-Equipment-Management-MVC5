# Lỗi và kết quả kiểm tra lại của đợt Gemini

| Mã | Hiện tượng và nguyên nhân | Bản sửa | Kiểm tra lại |
|---|---|---|---|
| GEM-001 | Danh sách và bốn thẻ kho truy vấn cả tài sản IsDeleted. Dashboard loại bản ghi này. | `57f593e` dùng một tập tài sản chưa xóa làm nguồn cho danh sách và thẻ. Lịch sử điều chuyển vẫn tra từ bảng lịch sử. | PASS. Tạo, sửa, xóa mềm tài sản fixture qua MVC, xác nhận cờ trong SQL, trang tìm kiếm rỗng và bốn số đếm khớp SQL. |
| GEM-002 | Mục Chưa phân bổ trong bộ lọc kho được so với cột Status. Đó là điều kiện vị trí DepartmentId null. | `c1bc665` lọc theo khoa rỗng, hiển thị các trạng thái hợp lệ và dẫn liên kết khoa về danh sách kho theo khoa. | PASS. So tập ID trả về khi dùng bộ lọc với SQL trên BetaTest. |
| GEM-003 | Ở lần xem ảnh đầu, bảng tài khoản chỉ chiếm một phần thẻ desktop, các ô thiếu khoảng cách. | `88e37ac` gắn lớp bảng Gemini vào các bảng Razor tương ứng, giữ vùng cuộn, bổ sung nhãn trạng thái và vai trò. | PASS. Kiểm tra lại trang 1366 px và tràn ngang ở bảy viewport. |
| GEM-004 | Cột hẹp làm mã tài sản và giá mua bị ngắt dòng, khó đọc khi tra cứu. | `ec6a74e` đặt chiều rộng tối thiểu cho bảng, giữ mã, giá, ngày mua trên một dòng và cho cuộn trong thẻ. | PASS qua [ảnh bảng thiết bị 1366 px](Screenshots/GeminiIntegration/tai-san.png). |

RC-005, RC-006 và RC-007 được chạy lại bằng Edge WebView2 trên form thật. Lịch sử lỗi nghiệp vụ từ Classic được giữ trong báo cáo các đợt trước. Tình trạng các lượt chạy và các hạng mục chờ nghiệm thu có trong [báo cáo Gemini](GEMINI_REGRESSION_REPORT.md).
