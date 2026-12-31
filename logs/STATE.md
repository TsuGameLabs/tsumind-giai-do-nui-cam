# STATE.md - Trạng thái project

> Agent đọc file này ở đầu mỗi phiên và cập nhật ở cuối mỗi phiên. Quy trình: `.standards/docs/AGENT_PROTOCOL.md`.

## Hàng đợi task (làm từ trên xuống)

- [ ] **P3**: chơi thử máy thật/giả lập, đo hiệu năng, âm thanh riêng, ảnh chụp app, đăng ký game vào `tsumind-game-kit`.
- [ ] **P4**: cổng phát hành + APK ký (chủ dự án giữ khoá).

## Đang thực hiện

| Task | Agent | Bắt đầu |
| --- | --- | --- |

## Đã hoàn thành (mới nhất trên cùng)

- 31/12/2026 - Dựng thử APK release tách ABI (JDK 21 ở ~/tools/jdk-21): arm64 17,5 MB thô, armeabi-v7a 15,1 MB thô (trần 20 MiB đạt); nén gzip arm64 8218881 byte; không quyền INTERNET. Dọn build: đã xoá app/build (~0,5 GB).
- 31/12/2026 - P0-P2 xong: khung repo, lõi Dart thuần (13 test), giao diện (3 test), logo riêng. Chuyển từ nguyên mẫu web sang Flutter (ADR-0001).
  Chưa phát hành, chưa chạy trên thiết bị thật. Dọn build: chưa dựng APK nên không có bản build cần dọn.
