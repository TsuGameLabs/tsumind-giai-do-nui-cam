# STATE.md - Trạng thái project

> Agent đọc file này ở đầu mỗi phiên và cập nhật ở cuối mỗi phiên. Quy trình: `.standards/docs/AGENT_PROTOCOL.md`.

## Hàng đợi task (làm từ trên xuống)

- [ ] **P3**: test biên, đo máy thật, mô phỏng cân bằng (xem `docs/PLAN.md`).
- [ ] **P4**: giao diện v2, đồ hoạ 10 cấp Núi Cấm, hiệu ứng, âm thanh riêng (`docs/THIET_KE.md`).
- [ ] **P5**: thành tựu, thẻ ảnh kết quả, cài đặt. **P6**: trang giới thiệu. **P7**: phát hành, APK ký (chủ dự án giữ khoá).
- 👤 Chờ chủ dự án: 3 quyết định cuối `docs/PLAN.md` (cảnh chùa/tượng, tên thương hiệu "Mạnh Tông", dùng ảnh `level-*`).

## Đang thực hiện

| Task | Agent | Bắt đầu |
| --- | --- | --- |

## Đã hoàn thành (mới nhất trên cùng)

- 31/12/2026 - Chuẩn hoá kế hoạch: đọc bộ tài liệu Downloads (tài liệu agent bản web cũ, `level-1..7`, ảnh/video tham khảo); viết `docs/THIET_KE.md` (GDD v2: bố cục, 10 cấp Núi Cấm, hiệu ứng, âm thanh, lỗi vật lý, tính năng không làm); viết lại P3-P7 trong `docs/PLAN.md`. Bản web cũ không dùng lại (ADR-0001). Chưa đổi mã. Dọn build: không có.

- 31/12/2026 - Dựng thử APK release tách ABI (JDK 21 ở ~/tools/jdk-21): arm64 17,5 MB thô, armeabi-v7a 15,1 MB thô (trần 20 MiB đạt); nén gzip arm64 8218881 byte; không quyền INTERNET. Dọn build: đã xoá app/build (~0,5 GB).
- 31/12/2026 - P0-P2 xong: khung repo, lõi Dart thuần (13 test), giao diện (3 test), logo riêng. Chuyển từ nguyên mẫu web sang Flutter (ADR-0001).
  Chưa phát hành, chưa chạy trên thiết bị thật. Dọn build: chưa dựng APK nên không có bản build cần dọn.
