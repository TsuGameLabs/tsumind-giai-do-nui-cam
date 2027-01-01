# Vật lý va chạm: đang làm dở (02/01/2027, máy dell)

Nhánh `dell/feat/vat-ly-va-cham`. Chủ dự án yêu cầu vật rơi trúng vật khác phải lăn, trượt theo kích thước, tốc độ và góc va chạm.

Đã sửa `app/lib/loi/vat_ly.dart`: lấy góc lúc vừa chạm, cú va mạnh không bị cản lăn triệt xoay, giảm ma sát lúc va, tăng độ nảy, quán tính quả cầu,
chỉ xoá xoay sau 12 bước đứng yên, lập danh sách cặp gần một lần mỗi bước, 8 vòng giải.

Đo bằng `app/tool/do_va_cham.dart` trước khi thêm danh sách cặp gần: vật bị trúng văng ngang trung bình 148 đơn vị/giây; dốc 8-10 độ đã lăn, trước đây kẹt.
Thời gian bước n=60 (có danh sách cặp gần, 8 vòng): 83 µs, mã cũ 151 µs.

Chưa làm:
- `flutter analyze` và `flutter test` CHƯA chạy trên mã này.
- Đo lại `tool/do_on_dinh.dart` sau khi thêm danh sách cặp gần, trên nhiều hạt giống (tham số thứ 9); có bộ tham số để lại ván không yên sau 20 giây.
- Chốt tham số dò (`pCanLan`, `pCham`, `pBam`, `pNay`, `pMu`, `pLap`, `pGiu`, `pBamDap`) thành hằng, sửa hai tệp đo theo.
- Thêm test va lệch tâm, động lượng, năng lượng; chạy lại `tool/mo_phong.dart` (mã cũ, 100 ván: trung vị ngẫu nhiên 4202, khéo 5770).
- Rà độc lập, dựng APK, đo trên điện thoại, phiên bản 1.0.1+2, tài liệu, PR, rồi chủ dự án ký trên máy LM.

Trang game: PR game-kit #87 đã gộp, lượt triển khai 53176787634 xanh. Lượt nâng bản kê 53177311070 ĐỎ, phải xem nhật ký rồi chạy lại `kenh-phat-hanh.yml`.
Sau khi nâng xong mới gửi phiếu `WEB` cho `tsumind-org/tsumind` và báo kênh #71.

LỖI TRÊN TRANG (02/01/2027): nút tải đã hiện nhưng `https://game.tsumind.com/tai/tsumind-hop-nhat-hinh-tron-1.0.0-*.apk` không trả byte nào trong 90 giây.
Bước nâng bản kê bị từ chối hai lần (409 `download_unverified`, hết giờ gọi trang) cũng vì vậy. Làm việc này TRƯỚC phần vật lý.
