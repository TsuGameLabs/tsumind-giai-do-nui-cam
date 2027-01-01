# STATE.md - Trạng thái project

> Agent đọc file này ở đầu mỗi phiên và cập nhật ở cuối mỗi phiên. Quy trình: `.standards/docs/AGENT_PROTOCOL.md`.

## Hàng đợi task (làm từ trên xuống)

- [x] **Đổi tên repo** (ADR-0002): xong 01/01/2027 - hai repo, remote, thư mục, liên kết README và danh mục game-kit đều dùng `tsumind-hop-nhat-hinh-tron`.
- [x] **P6**: game đã có trong danh mục game-kit (PR #72), trang `game.tsumind.com/hop-nhat-hinh-tron/` đã mở ở trạng thái sắp ra mắt.
- [x] **P7.4**: đã chép gói `tsumind_game_kit` 0.4.0 (câu "Quyền riêng tư" đã sửa) và khung mới nhất của game-kit.
- [x] 👤 **P7.2**: chủ dự án đã tạo khoá ký APK và khoá updater 01/01/2027; hai giá trị công khai đã ghim ở `android.yml` (PR #13).
- [ ] **Thử máy thật bản tối ưu vẽ** (điện thoại đang khoá màn hình): FPS lúc chơi, vật vạn năng, Gió, Gậy Tre, hết ván, nghỉ vẽ khi bảng yên, chụp lại ảnh.
- [ ] 👤 **P7.3**: chủ dự án ký và đăng 1.0.0, rồi gửi phiếu `WEB`.

## Đang thực hiện

| Task | Agent | Bắt đầu |
| --- | --- | --- |

## Đã hoàn thành (mới nhất trên cùng)

- 01/01/2027 - Tối ưu vẽ và sửa vật lý sau khi đo trên SM-M325FV. Bản cũ: 87,3 FPS lúc mới vào, 80,8 sau 390 lần thả, khung khựng 126-183 ms lúc hợp nhất; PSS đứng ở khoảng 150 MB (không rò). Sửa: gộp vẽ vật thành một lệnh, chữ điểm dựng một lần, trình phát không hỏi vị trí mỗi khung, vòng lặp nghỉ khi mọi vật nằm yên. Lỗi có sẵn đã sửa: gradient của vật vạn năng thiếu mốc màu làm vật đang cầm và ba nút hỗ trợ biến mất; vật bị kẹp tự xoay mãi tại chỗ. Bản gộp vẽ + âm thanh đo lại: lúc đang thả 82-87 FPS, còn 1 khung 57 ms. Đạt trên máy thật: Quay lại giữa ván, nhạc sau khi rời app, vật vạn năng. Phần nghỉ vẽ và hãm xoay CHƯA chạy trên máy thật. 57 test game + 33 test cổng đạt.
- 01/01/2027 - Rà độc lập (opus) trước 1.0.0, đã sửa: nút Quay lại giữa ván có thể thoát thẳng và mất ván (`canPop` tính từ lần dựng cũ, test tái hiện được trên mã cũ), nhạc nền không phát lại sau khi rời app ở hộp kết quả/hướng dẫn, nút Nước Suối sáng quá lâu, hộp kết quả tràn ngang ở màn hẹp. Khai `version_raise`, nâng bộ quy ước lên v13.185.2. Rà lần hai trên PR #14 thêm một lỗi đã sửa: Quay lại ngay lúc hết ván thì hộp kết quả đè lên màn chính. 41 test game đạt. SM-M325FV: gỡ app tên cũ, cài bản đã sửa, mở được màn chính, khởi động 0,86 s; điện thoại ngắt kết nối nên CHƯA thử Quay lại, nhạc và FPS trên máy thật.
- 01/01/2027 - Đổi tên trò chơi thành Hợp Nhất Hình Tròn (ADR-0002, PR #7): tên hiện, mã sản phẩm, `applicationId`, gói Dart.
- 01/01/2027 - Vật sát rìa bị che: viền 5 px vẽ đè lên vùng chơi, góc bo cắt góc, rung và hoạt ảnh phồng đẩy vật ra ngoài. Sửa: thành nằm ngoài vùng vật lý, góc đáy bo dùng chung với vật lý, đĩa đặc có xoay/ma sát/cản lăn, độ nảy và bám theo cấp, vật gộp lớn dần, nội suy khung. Mô phỏng 60 ván: trung vị ngẫu nhiên 4248, khéo 5540 (giữ ngưỡng sao). SM-M325FV: thả sát hai thành thấy trọn; sau khoảng 200 lần thả 87,4 FPS, PSS đứng ở 151-154 MB, không lỗi logcat. Test 35 + 31 cổng. Dọn build: ~0,5 GB (xoá sau khi gộp).
- 31/12/2026 - P7.1: nối cổng cập nhật (gói `tsumind_game_kit` 0.3.0, game-kit `e46c41e`), CI kiểm quyền và test cổng. Rà độc lập (opus) không có mục chặn gộp; đã sửa: ghi kỷ lục và Hoa trước 700 ms chờ cuối ván, test khớp `phienBan` với pubspec. Lỗi thuộc gói chung gửi LO-0126. 27 test game + 31 test cổng đạt. Bật cảnh báo Dependabot. Máy thật (SM-M325FV): khởi động nguội 1,0 s, 86 FPS trước và sau 100 lần thả, PSS 144 MB, APK gzip 8,74 MiB. Chưa thử trên máy thật: mất mạng, màn khoá, cài bản cập nhật (chưa có bản kê cho game này). Dọn build: ~0,5 GB (xoá app/build sau khi gộp).
- 31/12/2026 - Chuẩn hoá kế hoạch: đọc bộ tài liệu Downloads (tài liệu agent bản web cũ, `level-1..7`, ảnh/video tham khảo); viết `docs/THIET_KE.md` (GDD v2: bố cục, 10 cấp Núi Cấm, hiệu ứng, âm thanh, lỗi vật lý, tính năng không làm); viết lại P3-P7 trong `docs/PLAN.md`. Bản web cũ không dùng lại (ADR-0001). Chưa đổi mã. Dọn build: không có.
- 31/12/2026 - P3.1, P3.3, P4.2 xong (test biên, mô phỏng cân bằng, ngưỡng sao 2000/5000/9000, Hoa 400 điểm, đổi tên + vẽ lại cấp 5-10, "Nước Suối Núi Cấm"); P4.1 làm dở (thanh sao). P3.2 chờ thiết bị thật (👤). CI GitHub Actions của org đỏ do lỗi thanh toán/hạn mức, nên PR #1 chưa gộp (👤 xử lý billing). Quyết định mặc định đã tự chọn: không dùng chùa/tượng, tên chung "Măng Chua", chỉ vẽ lại ảnh level-*. Dọn build: không có.
- 31/12/2026 - P4.1, P4.3, P5.1 (bộ sưu tập lưu cục bộ, hiển thị ở màn Lộ trình), P5.3 (tối đa 3 lần vật hỗ trợ mỗi ván) xong. P4.4 (âm thanh riêng) chờ quyết định thêm gói phát âm thanh (cần phụ thuộc mới) - tạm dùng phản hồi hệ thống. Dọn build: không có.
- 31/12/2026 - P4.4 (âm thanh tự tổng hợp 0,6 MiB, nút nhạc/hiệu ứng riêng, audioplayers) và P5.2 (thẻ kết quả PNG, chia sẻ qua hệ thống, share_plus + path_provider) xong. APK arm64 release 18,3 MB thô, gzip 8,89 MB (trần 10 MiB), không quyền INTERNET. Dọn build: đã xoá app/build (~1 GB).
- 31/12/2026 - P3.2 đo trên Samsung SM-M325FV (1080x2400, arm64, bản release): khởi động nguội 1,3 s (trần 2 s); khi chơi ~73 khung hình/giây trung bình, 4 khoảng nghỉ >25 ms trong ~126 khung; bảng đầy vật không thấy rung. Chụp màn hình lưu ở docs/anh-chup/. Chạy thử trên máy thật: vẽ 10 cấp đúng, bóng điểm rơi, cánh hoa, combo, thanh sao hoạt động. Dọn build: sẽ xoá app/build.
- 31/12/2026 - Rà độc lập làn C (opus) không có mục chặn; đã sửa: Gậy Tre (chống chạm đúp, chỉ trừ Hoa khi gỡ được vật), Gió không huỷ Nước, ghi bộ sưu tập ngay khi đạt cấp mới, tắt nhạc khi xuống nền, tên "Nước Suối Núi Cấm", `allowBackup=false`, `network-egress.json`; bỏ `cham.wav` và `tools/serve.mjs` dư. Còn lại: P6 (phiếu HD-0334), P7 (APK ký do chủ dự án giữ khoá).
- 31/12/2026 - Lag khi bảng đầy: vật lý đo ~0,1 ms/bước ở 60 vật (không phải nút cổ chai); nguyên nhân chính là vẽ lại gradient + clipPath cho từng vật mỗi khung, saveLayer toàn canvas cho vật đang cầm, TextPainter tạo mới mỗi khung, ô số liệu dựng lại mỗi khung, và vòng mô phỏng không giới hạn bước/khung (xoáy ốc). Đã sửa: ảnh vật dựng sẵn (veVatNhanh), bỏ saveLayer toàn canvas, đệm TextPainter, ô số liệu chỉ dựng lại khi đổi, tối đa 3 bước/khung. CẦN đo lại trên máy thật (adb mất kết nối).
- 31/12/2026 - ĐÃ ĐO máy thật, nguyên nhân chính của lag tăng dần là ÂM THANH: PlayerMode.lowLatency (SoundPool) nạp lại âm thanh mỗi lần phát, không giải phóng (FPS 75 -> 4,5 và PSS 130 -> 253 MB sau 100 lần thả; tắt âm thanh thì FPS 84-87, PSS ổn định). Sửa: mỗi hiệu ứng một player (mediaPlayer), nạp nguồn một lần rồi seek+resume, không giành audio focus. Sau sửa: 82-85 FPS, PSS ~140 MB ổn định sau 100 lần thả. Dọn build: ~0,5 GB (đã xoá app/build).
- 31/12/2026 - Kiểm lại bản sửa âm thanh trên máy thật (`dumpsys media.audio_flinger`): nhạc nền và hiệu ứng vẫn phát sau hơn 100 lần thả, xuống nền thì nhạc dừng. Thêm: chặn nhạc phát khi bị tắt lúc đang nạp, giải phóng ảnh thẻ kết quả, `app-integrity.json` (chưa phát hành). Bước tiếp: chốt cổng phiên bản cho app không có quyền `INTERNET`; bản có hai sửa nhỏ này CHƯA chạy lại trên máy thật (analyze + 25 test đạt).

- 31/12/2026 - Dựng thử APK release tách ABI (JDK 21 ở ~/tools/jdk-21): arm64 17,5 MB thô, armeabi-v7a 15,1 MB thô (trần 20 MiB đạt); nén gzip arm64 8218881 byte; không quyền INTERNET. Dọn build: đã xoá app/build (~0,5 GB).
- 31/12/2026 - P0-P2 xong: khung repo, lõi Dart thuần (13 test), giao diện (3 test), logo riêng. Chuyển từ nguyên mẫu web sang Flutter (ADR-0001).
  Chưa phát hành, chưa chạy trên thiết bị thật. Dọn build: chưa dựng APK nên không có bản build cần dọn.
