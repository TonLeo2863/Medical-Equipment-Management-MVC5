# Nghiệm thu Module 5 trên SQL Express, IIS Express và Edge

## Nền và dữ liệu

| Phép kiểm | Kết quả | Bằng chứng |
|---|---|---|
| Checkpoint nền, Debug, Release, Razor và M2-SD-01–08 | PASS | [Log trên BetaTest](Module5-baseline.txt). Hồi quy 317 dòng PASS. Lượt danh mục bổ sung 80 dòng PASS, có kiểm tra mẫu chưa từng có tài sản. |
| Khôi phục vật lý bản sao StoreDev | PASS | COPY_ONLY, CHECKSUM và RESTORE VERIFYONLY. SQL restore 809 trang sang tệp mới. Backup pre-05 được giữ trong thư mục Backup của instance. |
| Migration lỗi giữa transaction | PASS rollback | Lần đầu gặp SQL 1934 khi tạo filtered index. Sau rollback, SQL đếm được 0/10 bảng mới. Thêm SET options, backup lại, chạy thành công với 10 bảng mới và 0 khóa ngoại bị tắt hoặc không được tin cậy. |
| CI checkpoint ba67ca1 | PASS | [GitHub Actions](https://github.com/TonLeo2863/Medical-Equipment-Management-MVC5/actions/runs/47319945629) |
| Nghiệp vụ tại 586cc84 | PASS | Restore, Debug, Release, Razor. 374 dòng PASS trên IIS/Edge/SQL. Hậu kiểm cả 16 bảng bản sao khớp BetaTest. [Log](Module5-integration.txt) · [GitHub Actions](https://github.com/TonLeo2863/Medical-Equipment-Management-MVC5/actions/runs/47325507519) |
| Migration 06 lưu ảnh riêng | PASS | Backup có CHECKSUM 993 trang, VERIFYONLY thành công trước khi thêm bảng StoreProductPhotos. |
| Hồi quy bàn giao sau migration 06 | PASS | Restore, Debug, Release và Razor exit 0. IIS/Edge/SQL exit 0, 382 dòng PASS, 0 FAIL, 0 BLOCKED, 0 NOT RUN trong log. [Log bàn giao](Module5-handoff.txt) |
| Đối chiếu sau hồi quy | PASS | Cả 16 bảng cũ khớp BetaTest theo số dòng và checksum, toàn bộ FK được tin cậy. Tổng số dòng của 11 bảng bán hàng bằng 0 trước khi cấp bộ tài khoản nghiệm thu. |

## Kiểm thử ứng dụng

Các backup dùng cho đợt này nằm trong thư mục Backup của SQL Express, ngoài repository:

| Thời điểm | Tệp đã VERIFYONLY với CHECKSUM |
|---|---|
| Nguồn BetaTest đã restore sang StoreDev | `StoreDev_DD3FAA41-7091-4AEC-A94C-59BB2C9DEA6C.bak` |
| StoreDev ngay trước lần áp dụng 05 thành công | `StoreDev_before05_D123C66B-D68D-413A-986B-3033537FD89B.bak` |
| StoreDev trước migration ảnh 06 | `StoreDev_before06_1CD791CF-646B-4F5C-81CB-7CA854BE16D8.bak` |

Harness tạo hai khách hàng độc lập, hai SKU và các tài khoản nội bộ riêng của lượt. Nó gửi HTTP tới controller thật, giữ cookie riêng cho từng người, đọc dữ liệu bằng kết nối SQL độc lập và chụp màn hình với Edge.

- Hai yêu cầu xác nhận mua sản phẩm cuối được gửi trước khi chờ kết quả. Một yêu cầu chuyển đến đơn đã tạo, một yêu cầu trả HTTP 409. Gửi lại cùng khóa trả cùng mã đơn.
- Lỗi thiếu hàng ở dòng thứ hai buộc rollback dòng giữ đầu tiên. Kiểm tra số đơn theo khóa yêu cầu, tồn giữ và cả hai dòng giỏ sau lỗi.
- Kiểm tra id khách qua địa chỉ và mã đơn, quyền đọc và hủy, chặn ghi thiếu CSRF, phạm vi STAFF, chuyển trạng thái, xuất kho một lần, giá và địa chỉ snapshot, thu hồi phiên sau đổi mật khẩu.
- Kiểm tra cả báo giá còn hạn và hết hạn, giá chốt, ngăn chuyển lần hai và doanh thu theo đơn hoàn tất.
- Ba phiên Edge riêng thực hiện đặt hàng → duyệt và giao STAFF → chuẩn bị → xuất kho → hoàn tất → khách thấy cập nhật. SQL xác nhận đúng một sản phẩm được xuất. Kiểm tra ảnh tải từ giao diện được mã hóa lại thành JPEG, đọc được từ SQL và ảnh cũ còn nguyên khi thay bằng tệp lỗi.
- Bảy trang giao dịch của khách và bảy trang công khai được kiểm tra tại 360, 390, 768, 1024, 1280, 1366 và 1920 px. Trang quản trị đơn được đo ở 360 và 1366 px. [Ảnh bàn giao](Screenshots/Module5)
- So checksum và số dòng của 16 bảng cũ ngay sau phần bán hàng và sau khi kết thúc toàn bộ hồi quy. Fixture QA ngắn hạn được dọn, bộ tài khoản dùng cho chủ dự án được cấp trong bước bàn giao riêng.

Lượt phát triển đầu dừng ở phép so trạng thái “Hoàn tất” với HTML chưa giải mã. Harness đã kiểm tra HTTP riêng và giải mã nội dung trước khi so văn bản. Lượt trung gian tiếp theo hoàn thành luồng bán hàng, dừng trong phần điều hướng WebView2. Các lượt trung gian đều ghi kết quả đối chiếu fixture sau khi dừng.

## Giới hạn nghiệm thu

Kiểm tra trên điện thoại vật lý, nghiệm thu trực tiếp bởi chủ dự án và chạy rollback xóa schema trên bản sao đang dùng là **NOT RUN**. Responsive được đo trong Edge theo viewport. Ảnh chụp chỉ dùng dữ liệu tổng hợp. Kho bán hiện có một số dư cho mỗi SKU, mỗi báo giá có một dòng sản phẩm. Thông báo nằm trong ứng dụng. Thanh toán trực tuyến nằm ngoài phạm vi đợt này.

Lượt bổ sung kiểm tra riêng trường họ tên, từ chối ảnh vượt 2 MB hoặc 8 triệu điểm ảnh và HTTP 429 ở lần đăng nhập lỗi thứ 31. Lần đầu Edge hết 30 giây khi mở trang đăng nhập, fixture đã được dọn. Lượt retest dùng thời gian chờ điều hướng 90 giây, kết thúc với **84 PASS**, mã 0. [Log bổ sung](Module5-boundaries.txt)

Sau khi cấp sáu tài khoản bàn giao và chạy lại nhóm bán hàng, SQL ghi nhận 0 tài khoản nội bộ gốc bị thiếu/thay đổi, thêm đúng 5 nội bộ và 1 khách, 1 STAFF có quyền bán, 0 SKU/đơn/ảnh fixture, 0 FK bị tắt hoặc không tin cậy. Các thông tin đăng nhập đã được đối chiếu sau khi đọc lại tệp DPAPI trên máy QA.
