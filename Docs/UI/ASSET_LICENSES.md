# Nguồn tài nguyên và thông tin giấy phép

| Tài nguyên | Nguồn đối chiếu | Cách sử dụng và thông tin kèm theo |
|---|---|---|
| Bảng màu, CSS và bố cục Gemini | Bộ MedicalEquipment-UI do chủ dự án cung cấp, assets/css cùng 22 trang HTML | Chuyển các thành phần vào Razor theo yêu cầu của chủ dự án. Bộ nguồn không có LICENSE riêng hoặc thông tin cấp phép tái phân phối độc lập. |
| Hình sản phẩm và biểu tượng | Hàm productSvgDataUri và bảng ICONS trong assets/js/med-core.js | Xuất 10 SVG sản phẩm với SKU mẫu, 4 SVG nhóm và một số icon nội tuyến. Các website tham khảo bố cục không cung cấp ảnh cho ứng dụng. |
| Phông chữ | Segoe UI cài trên Windows, sau đó là phông hệ thống | Dùng font-family, không đóng gói tệp phông hoặc tải từ CDN. |
| Chart.js | Tệp vendor cục bộ đã có từ Classic | Giữ nguyên mã và thông báo bản quyền MIT của tác giả trong [tệp giấy phép](../../MedicalEquipmentManagement/Scripts/vendor/chart.js.LICENSE.md). |
| Mã quét và thư viện .NET | Các gói NuGet khóa phiên bản trong packages.config | Giữ nguyên các gói, mã thư viện và cơ chế tạo mã. ZXing.Net và SDK WebView2 của máy QA chỉ dùng để kiểm thử. |

Bộ đóng gói sử dụng tài nguyên tại chỗ. Tài liệu đi kèm nguồn Gemini không nêu giấy phép thương mại riêng cho bộ thiết kế. Nếu đưa bộ tài nguyên ra ngoài phạm vi đồ án, cần xác định quyền sử dụng phù hợp với hình thức phát hành.
