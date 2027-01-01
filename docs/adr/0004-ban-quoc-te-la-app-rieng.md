# ADR-0004: Bản quốc tế "Dew to Peak" là app riêng ở `app-quoc-te/`

- **Trạng thái**: Đề xuất
- **Ngày**: 02/01/2027
- **Liên quan**: ADR-0069 và ADR-0072 của bộ quy ước, ADR-0008 của `tsumind-game-kit`, ADR-0003

## Bối cảnh

Chủ dự án muốn có bản tiếng Anh trên Google Play, mở ở New Zealand trước, sau này có quảng cáo có thưởng. Bản Việt Nam (APK ở
`game.tsumind.com`) không được chứa SDK quảng cáo, kể cả ở dạng tắt.

## Quyết định

1. `app-quoc-te/` là app Flutter riêng, có `pubspec.yaml`, `pubspec.lock` và `android/` riêng. Nó phụ thuộc `app/` qua đường dẫn;
   `app/` không phụ thuộc ngược lại. Không dùng flavor.
2. Tên gói là `com.tsumind.hopnhathinhtron.global`, tên hiển thị "Dew to Peak". Đánh số phiên bản riêng, bắt đầu từ 1.0.0.
3. Dùng chung với `app/`: mã trò chơi, hình, âm thanh, mã Kotlin phát âm thanh, biểu tượng. Chỉ viết một lần, sửa một chỗ.
4. Luôn dựng kèm `--dart-define=TSU_BAN_QUOC_TE=true`. Thiếu cờ thì app dừng ngay khi mở và test đỏ.
5. Bản này không có quyền mạng, không có cổng cập nhật APK. Google Play lo cập nhật.
6. Chưa bật đăng nhập Google vì bản `.global` cần dự án Google Cloud riêng (ADR-0072). Tới lúc có dự án đó thì truyền `phien` vào
   `chayGame` và trả lại quyền `INTERNET`. Tiến độ trước đó là dữ liệu của khách.
7. Chưa gắn SDK quảng cáo. Khi phiếu #65 chốt danh sách tên miền thì thêm vào đúng `app-quoc-te/pubspec.yaml`, kèm ADR riêng và
   `rewarded_ads` ở `network-egress.json`.

## Hệ quả

- Sửa luật chơi là đổi cả hai bản; CI dựng và rà cả hai.
- Thư viện đăng nhập Google có mặt trong app quốc tế nhưng không được gọi.
- Lên Google Play phải có khoá tải lên riêng, hồ sơ riêng và trang quyền riêng tư riêng (`docs/GOOGLE_PLAY_QUOC_TE.md`).
