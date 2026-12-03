# Quy chuẩn giao diện Gemini trong MVC5

| Thành phần | Cách dùng trong ứng dụng |
|---|---|
| Màu và phông | Xanh ngọc #087C89 cho hành động, navy #0F3654 cho navbar và tiêu đề. Nền #F4F7FA, thẻ trắng viền #DCE3EC. Segoe UI hoặc phông hệ thống có tiếng Việt. |
| Điều hướng nội bộ | Navbar ngang theo role của Session. Các nhóm dùng details/summary, chuyển focus khi mở/đóng và Escape. Dưới hoặc bằng 960 px dùng nút Menu. |
| Dữ liệu và biểu mẫu | Tab danh mục chuyển trang qua MVC. Thẻ thống kê viền trái, nhãn và số liệu cùng ViewModel. Bảng có vùng cuộn riêng. Bộ lọc gửi GET, form ghi dùng POST và token. |
| Xác thực | Thẻ đơn giữa trang với biểu tượng y tế, validation ngay tại trường và phản hồi trong summary. `_Notices` dùng chung thông báo server. |
| Cửa hàng | Banner navy, thanh tìm kiếm, lưới nhóm thiết bị, thẻ sản phẩm và bộ lọc bên cạnh ở màn rộng. Trang nhỏ xếp theo một cột, giữ ô nhập tối thiểu 16 px. |
| Tài nguyên | `tokens.css` chia sẻ các biến có tiền tố med. Layout chỉ nạp CSS của khu vực tương ứng. Admin nạp Site.css để giữ tương thích selector các view cũ. Các đường dẫn qua Url.Content/Url.Action hoạt động theo gốc ứng dụng. |

Màu trạng thái luôn đi kèm chữ. Phân loại, giá và trạng thái trong thẻ nội bộ lấy từ server. Minh họa sản phẩm dùng tỷ lệ 4:3 của Gemini, phân biệt với hình QR và Barcode tạo từ Serial thật. Thiết bị thật và hồ sơ trợ năng của người dùng vẫn thuộc nghiệm thu thủ công.
