# Nghiệm thu chọn lọc PR #7 – mẫu thiết bị

Nền ứng dụng kiểm thử 16114c4, gồm bản sửa chọn lọc 3ac62f4. Đã thực thi cả tám ca trên IIS/SQL Express/Edge. Xem [log hai lượt kiểm thử](Module5-baseline.txt). Bảng bên dưới ghi kế hoạch và trạng thái trước khi chạy.

| Mã | Thao tác trên fixture riêng | Kỳ vọng | Kết quả |
|---|---|---|---|
| M2-SD-01 | Tạo mẫu có hai tài sản chưa xóa và một tài sản xóa mềm | Index đếm 2, lịch sử 1; Details chỉ liệt kê hai tài sản chưa xóa | NOT RUN |
| M2-SD-02 | Mẫu chỉ có tài sản xóa mềm | Index/Details báo 0 đang quản lý; Delete báo còn tham chiếu, không cho xóa | NOT RUN |
| M2-SD-03 | ADMIN/MANAGER gửi POST xóa trực tiếp có token hợp lệ với mẫu M2-SD-02 | Server từ chối; mẫu, tài sản và khóa ngoại giữ nguyên | NOT RUN |
| M2-SD-04 | Xóa mẫu fixture chưa từng có tài sản hoặc tham chiếu khác | Xóa thành công | NOT RUN |
| M2-SD-05 | Ngừng lưu hành mẫu còn tham chiếu | Giữ nguyên lịch sử, không xóa vật lý | NOT RUN |
| M2-SD-06 | ENGINEER/STAFF truy cập URL quản trị mẫu và POST | Bị từ chối theo quyền hiện hành | NOT RUN |
| M2-SD-07 | Kiểm tra bảng Index/Details/Delete ở 360 và 1366 px | Số đếm rõ ràng, không tràn toàn trang | NOT RUN |
| M2-SD-08 | Restore, build Debug/Release, Razor và Run-FinalSmoke.ps1 | Không hồi quy, ghi log thực tế; giữ nguyên dữ liệu ngoài fixture | NOT RUN |

Chỉ dùng database QA, xác nhận DB_NAME trước khi ghi. Không xóa lịch sử thật. Không thay đổi WorkOrder, seed hoặc schema từ PR #7. Không ghi mật khẩu hoặc token vào log. Đối chiếu số đếm SQL theo ModelId và IsDeleted. Nếu thử POST dùng fixture cô lập và giữ token ngoài báo cáo.
