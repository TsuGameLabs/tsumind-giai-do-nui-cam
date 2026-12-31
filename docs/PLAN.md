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

## Phase P3 - Chất lượng lõi và đo đạc

- [x] P3.1 Test biên bổ sung: hợp nhất sát tường (kẹp X), xếp chồng cao, thả cấp cao nhất xuống đáy, hai cấp 10 chạm nhau
- [ ] P3.2 Đo trên máy thật/giả lập: khởi động lạnh, FPS khi bảng đầy, run rẩy khi chất đống (ADR-0002 mục 3.3); ghi số vào STATE
- [x] P3.3 Mô phỏng cân bằng không giao diện (hàng nghìn ván hạt giống khác nhau): phân bố điểm, tỉ lệ thua sớm, thử thả cấp 5; chỉnh trọng số/điểm trong `loi/vat_pham.dart`
- Nghiệm thu: test mới xanh, `flutter analyze --fatal-infos` sạch, có bảng số đo trong STATE.

## Phase P4 - Hình ảnh, hiệu ứng, âm thanh (bám `docs/THIET_KE.md` mục 3, 4, 6)

- [x] P4.1 (thanh sao, xem trước vật kế, bóng điểm rơi; khung tre đã có viền nâu + nền đan tre) Bố cục giao diện v2: thanh điểm + thanh tiến tới sao, xem trước vật kế, khung tre/đan nong, đường ngắm chấm bi + bóng mờ điểm rơi, lộ trình hợp thành thu gọn
- [x] P4.2 Đồ hoạ 10 cấp theo mục 4 (quả cầu thuỷ tinh chứa cảnh Núi Cấm, vẽ bằng mã/vector tự tạo); cấp 5-10 đổi tên; đổi tên vật hỗ trợ trùng tên cấp (đã làm theo mặc định THIET_KE mục 4: không dùng chùa/tượng, tên chung "Măng Chua", chỉ vẽ lại)
- [x] P4.3 Hiệu ứng: cánh hoa khi hợp nhất, rung màn hình cấp >= 7, viền vạch nhấp nháy cảnh báo, chữ combo; tôn trọng "giảm chuyển động" và giới hạn nhấp nháy
- [ ] P4.4 Âm thanh riêng (thả, va chạm, hợp nhất theo cấp, combo tăng cao độ, thua, nhạc nền), nút tắt nhạc/hiệu ứng riêng, tổng <= 1,5 MiB, ghi nguồn vào `NOTICE.md`
- Nghiệm thu: ảnh chụp từng màn, 60 FPS khi bảng đầy trên máy tầm thấp, tương phản AA, test giao diện cập nhật.

## Phase P5 - Tính năng và công cụ hoàn thiện

- [x] P5.1 Thành tựu cục bộ (sưu tầm đủ 10 cấp; mốc điểm là 1-3 sao), "bộ sưu tập" xem tên + giới thiệu ngắn từng cấp
- [ ] P5.2 Thẻ ảnh kết quả lưu vào máy (không mạng, không quyền thừa)
- [x] P5.3 Giới hạn lần dùng vật hỗ trợ theo ván (nếu mô phỏng P3.3 cho thấy phá thế chơi), nhãn "Hết Hoa" rõ ràng
- [x] P5.4 Hướng dẫn tương tác lần đầu rút gọn, màn cài đặt (nhạc, hiệu ứng, rung, giảm chuyển động, sáng/tối) (đã có sẵn trong gói game-kit: hướng dẫn lần đầu + ManCaiDat)
- Nghiệm thu: test cho từng tính năng, vẫn không có quyền `INTERNET`, dữ liệu chỉ ở bộ nhớ máy (D0).

## Phase P6 - Trang giới thiệu và danh mục

- [ ] Ảnh chụp app thật; thêm game vào `tsumind-game-kit` (`danh-muc.json`) để dựng `game.tsumind.com/giai-do-nui-cam/` (phiếu `WEB` tới `tsumind-org/tsumind`)

## Phase P7 - Phát hành

- [ ] Cổng phát hành ADR-0002 mục 3.4, `app-integrity.json`, APK ký (chỉ chủ dự án giữ khoá), phát hành ở repo `-releases`
- [ ] Rà độc lập làn C (opus) trước phát hành; dọn build

## Quyết định đã tự chọn (chủ dự án ủy quyền 31/12/2026, có thể đảo lại)

1. `level-6`/`level-7` (chùa, tượng Phật): KHÔNG dùng làm vật ghép/gỡ.
2. Tên thương hiệu trên `level-3`: dùng tên chung "Măng Chua".
3. Ảnh `level-*`: chỉ tham chiếu, đã vẽ lại bằng mã.

## Việc còn lại và điều kiện chặn

- P3.2: cần thiết bị/giả lập Android thật.
- P4.4: cần thêm gói phát âm thanh (phụ thuộc mới, ảnh hưởng ngân sách APK) + âm thanh tự tạo; đang dùng phản hồi hệ thống.
- P5.2: cần gói lưu tệp/chia sẻ ảnh (phụ thuộc mới).
- P6: cần ảnh chụp app thật; phiếu `WEB` gửi khi có bản phát hành.
- P7: APK ký + khoá ký do chủ dự án giữ; rà độc lập làn C trước phát hành.
- CI: GitHub Actions của org `TsuGameLabs` lỗi thanh toán/hạn mức, PR #1 chưa gộp được.
