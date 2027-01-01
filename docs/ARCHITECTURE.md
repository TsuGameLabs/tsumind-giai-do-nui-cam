# ARCHITECTURE.md - tsumind-hop-nhat-hinh-tron

- **Loại**: app Android Flutter 3.50.3 (ADR-0002 game-kit). Hạng C, dữ liệu D0; chỉ dùng mạng để kiểm và tải bản cập nhật.
- **Cổng cập nhật**: gói `tsumind_game_kit` 0.6.0 (`lib/src/cap_nhat/`), `chayGame` tự bật. Mất mạng vẫn chơi; bản kê báo có bản mới thì khoá bản
  cũ. Đang giữa ván thì chờ hết ván, tối đa 10 phút (`GiuVan` ở `man_choi`, ADR-0006 của game-kit); hết hạn thì ghi kết quả ván dở rồi khoá. Quyền và máy chủ được phép: `network-egress.json`, `app-integrity.json`, CI `android.yml`.
- **Lõi** `app/lib/loi/` (Dart thuần, không import Flutter): `vat_pham` (bảng 10 cấp), `vat_ly` (vật lý tròn bước cố định),
  `van_choi` (ván: thả, hợp nhất, vạch, vật hỗ trợ), `vi_hoa` (ví lưu qua `KhoLuu` của khung).
- **Giao diện** `app/lib/giao_dien/`: `man_choi` (Ticker + bộ tích luỹ thời gian trong lõi), `ve_bang`/`ve_vat` (`CustomPainter`),
  `man_phu` (màn chính, lộ trình, kỷ lục). Màn mở đầu, hướng dẫn, cài đặt, tạm dừng, kết quả lấy từ gói `tsumind_game_kit`.
- **Vòng lặp**: mỗi khung `VanChoi.tien(dt)` cộng dồn thời gian thật (kẹp 50 ms) rồi chạy các bước 1/120 s; kết quả hợp nhất xử lý
  sau bước; sự kiện (gộp, thả, thua) được UI lấy ra để phát phản hồi/hiệu ứng.
- **Khung và hình khớp vật lý**: lòng khung là đúng vùng vật lý, thành (`beDayKhung`) nằm ngoài; bốn góc vuông. Giữa hai
  bước, vị trí và góc được nội suy (`phanBuoc`) nên màn 90/120 Hz vẫn mượt. Nền là ảnh dựng sẵn; mọi vật lấy từ một tấm ảnh chung (`assets/vat_pham.webp`, sinh bằng `tools/vat-pham/`) và vẽ bằng một lệnh.
- **Tại sao không dùng Flame/Matter.js**: ADR-0002 chọn `Ticker` + `CustomPainter`; vật lý tròn-tròn đủ cho game, giữ APK nhỏ và
  mô phỏng tất định để test.
- **Ngân sách** (ADR-0002 mục 3.3): APK tách ABI <= 10 MiB tải, khởi động lạnh <= 2 s, 60 FPS. Đo trên SM-M325FV 31/12/2026: khởi động nguội 1,3 s, 82-85 FPS
  sau 100 lần thả, PSS ~140 MB ổn định.
