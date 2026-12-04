# Nghiệm thu Module 5 trên SQL Express, IIS Express và Edge

## Nền và dữ liệu

| Phép kiểm | Kết quả | Bằng chứng |
|---|---|---|
| Checkpoint nền, Debug, Release, Razor và M2-SD-01–08 | PASS | [Log trên BetaTest](Module5-baseline.txt). Hồi quy 317 dòng PASS. Lượt danh mục bổ sung 80 dòng PASS, có kiểm tra mẫu chưa từng có tài sản. |
| Khôi phục vật lý bản sao StoreDev | PASS | COPY_ONLY, CHECKSUM và RESTORE VERIFYONLY. SQL restore 809 trang sang tệp mới. Backup pre-05 được giữ trong thư mục Backup của instance. |
| Migration lỗi giữa transaction | PASS rollback | Lần đầu gặp SQL 1934 khi tạo filtered index. Sau rollback, SQL đếm được 0/10 bảng mới. Thêm SET options, backup lại, chạy thành công với 10 bảng mới và 0 khóa ngoại bị tắt hoặc không được tin cậy. |
| CI checkpoint ba67ca1 | PASS | [GitHub Actions](https://github.com/TonLeo2863/Medical-Equipment-Management-MVC5/actions/runs/47319945629) |

## Kiểm thử ứng dụng

Harness tạo hai khách hàng độc lập, hai SKU và các tài khoản nội bộ riêng của lượt. Nó gửi HTTP tới controller thật, giữ cookie riêng cho từng người, đọc dữ liệu bằng kết nối SQL độc lập và chụp màn hình với Edge.

- Hai yêu cầu xác nhận mua sản phẩm cuối được gửi trước khi chờ kết quả. Một yêu cầu chuyển đến đơn đã tạo, một yêu cầu trả HTTP 409. Gửi lại cùng khóa trả cùng mã đơn.
- Lỗi thiếu hàng ở dòng thứ hai buộc rollback dòng giữ đầu tiên. Kiểm tra số đơn theo khóa yêu cầu, tồn giữ và cả hai dòng giỏ sau lỗi.
- Kiểm tra id khách qua địa chỉ và mã đơn, quyền đọc và hủy, chặn ghi thiếu CSRF, phạm vi STAFF, chuyển trạng thái, xuất kho một lần, giá và địa chỉ snapshot, thu hồi phiên sau đổi mật khẩu.
- Kiểm tra cả báo giá còn hạn và hết hạn, giá chốt, ngăn chuyển lần hai và doanh thu theo đơn hoàn tất.
- So checksum và số dòng của 16 bảng cũ ngay sau phần bán hàng và sau khi kết thúc toàn bộ hồi quy. Fixture QA ngắn hạn được dọn, bộ tài khoản dùng cho chủ dự án được cấp trong bước bàn giao riêng.

Lượt phát triển đầu dừng ở phép so trạng thái “Hoàn tất” với HTML chưa giải mã. Harness đã kiểm tra HTTP riêng và giải mã nội dung trước khi so văn bản. Lượt trung gian tiếp theo hoàn thành luồng bán hàng, dừng trong phần điều hướng WebView2. Các lượt trung gian đều ghi kết quả đối chiếu fixture sau khi dừng.

## Giới hạn nghiệm thu

Kiểm tra trên điện thoại vật lý, nghiệm thu trực tiếp bởi chủ dự án và chạy rollback xóa schema trên bản sao đang dùng là **NOT RUN**. Responsive được đo trong Edge theo viewport. Ảnh chụp chỉ dùng dữ liệu tổng hợp. Kho bán hiện có một số dư cho mỗi SKU, mỗi báo giá có một dòng sản phẩm. Thông báo nằm trong ứng dụng. Thanh toán trực tuyến nằm ngoài phạm vi đợt này.
