# PLAN.md - tsumind-giai-do-nui-cam

> Kế hoạch theo Phase (`.standards/docs/AGENT_PROTOCOL.md` mục 4.2).

## Phase P0 - Nền móng

- [x] Repo `TsuGameLabs/tsumind-giai-do-nui-cam` (private) + `-releases` (public), khung chép từ mẫu game (`.standards`, CI, cổng kiểm)
- [x] `app/` Flutter 3.50.3, `com.tsumind.giaidonuicam`, gói `tsumind_game_kit`, logo và biểu tượng riêng
- Nghiệm thu: `flutter analyze --fatal-infos` sạch, `flutter test` xanh.

## Phase P1 - Lõi luật chơi (Dart thuần)

- [x] Bảng 10 cấp, RNG theo hạt giống, vật lý hình tròn bước cố định, hợp nhất bằng hàng đợi + chống gộp đúp
- [x] Vạch nguy hiểm 2,5 s với ân hạn, ví Hoa Núi, 3 vật hỗ trợ
- Nghiệm thu: 13 test đơn vị (luật, đồng thời, tất định, biên).

## Phase P2 - Bản chơi được

- [x] Màn chơi (ngắm, thả, hiệu ứng, HUD), vật phẩm vẽ bằng mã, 3 nút hỗ trợ, tạm dừng, kết quả + kỷ lục, lộ trình hợp thành
- Nghiệm thu: 3 test giao diện.

## Phase P3 - Hoàn thiện

- [ ] Chơi thử trên máy thật/giả lập, đo khởi động lạnh và khung hình (ADR-0002 mục 3.3), chỉnh cảm giác vật lý/cân bằng điểm
- [ ] Âm thanh riêng (hiện dùng phản hồi hệ thống), ảnh chụp app thật cho trang giới thiệu
- [ ] Thêm game vào `tsumind-game-kit` (`danh-muc.json`) để dựng trang `game.tsumind.com/giai-do-nui-cam/`

## Phase P4 - Phát hành

- [ ] Cổng phát hành ADR-0002 mục 3.4, `app-integrity.json`, APK ký (chỉ chủ dự án giữ khoá), phát hành ở repo `-releases`
