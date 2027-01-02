# PLAN.md - tsumind-hop-nhat-hinh-tron

> Kế hoạch theo Phase (`.standards/docs/AGENT_PROTOCOL.md` mục 4.2).

## Phase P0 - Nền móng

- [x] Repo `TsuGameLabs/tsumind-hop-nhat-hinh-tron` (private) + `-releases` (public), khung chép từ mẫu game (`.standards`, CI, cổng kiểm)
- [x] `app/` Flutter 3.50.3, `com.tsumind.hopnhathinhtron`, gói `tsumind_game_kit`, logo và biểu tượng riêng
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
- [x] P3.2 Đo trên máy thật/giả lập: khởi động lạnh, FPS khi bảng đầy, run rẩy khi chất đống (ADR-0002 mục 3.3); ghi số vào STATE
- [x] P3.3 Mô phỏng cân bằng không giao diện (hàng nghìn ván hạt giống khác nhau): phân bố điểm, tỉ lệ thua sớm, thử thả cấp 5; chỉnh trọng số/điểm trong `loi/vat_pham.dart`
- Nghiệm thu: test mới xanh, `flutter analyze --fatal-infos` sạch, có bảng số đo trong STATE.

## Phase P4 - Hình ảnh, hiệu ứng, âm thanh (bám `docs/THIET_KE.md` mục 3, 4, 6)

- [x] P4.1 (thanh sao, xem trước vật kế, bóng điểm rơi; khung tre đã có viền nâu + nền đan tre) Bố cục giao diện v2: thanh điểm + thanh tiến tới sao, xem trước vật kế, khung tre/đan nong, đường ngắm chấm bi + bóng mờ điểm rơi, lộ trình hợp thành thu gọn
- [x] P4.2 Đồ hoạ 10 cấp theo mục 4 (quả cầu thuỷ tinh chứa cảnh Núi Cấm, vẽ bằng mã/vector tự tạo); cấp 5-10 đổi tên; đổi tên vật hỗ trợ trùng tên cấp (đã làm theo mặc định THIET_KE mục 4: không dùng chùa/tượng, tên chung "Măng Chua", chỉ vẽ lại)
- [x] P4.3 Hiệu ứng: cánh hoa khi hợp nhất, rung màn hình cấp >= 7, viền vạch nhấp nháy cảnh báo, chữ combo; tôn trọng "giảm chuyển động" và giới hạn nhấp nháy
- [x] P4.4 Âm thanh riêng (thả, hợp nhất theo cấp, combo tăng cao độ, thua, nhạc nền), nút tắt nhạc/hiệu ứng riêng, tổng <= 1,5 MiB, ghi nguồn vào `NOTICE.md`
- Nghiệm thu: ảnh chụp từng màn, 60 FPS khi bảng đầy trên máy tầm thấp, tương phản AA, test giao diện cập nhật.

## Phase P5 - Tính năng và công cụ hoàn thiện

- [x] P5.1 Sưu tầm cục bộ (đánh dấu từng cấp đã tạo ra; mốc điểm là 1-3 sao), "bộ sưu tập" xem tên + giới thiệu ngắn từng cấp
- [x] P5.2 Thẻ ảnh kết quả chia sẻ qua bảng chia sẻ hệ thống, tệp tạm trong thư mục app (không mạng, không quyền thừa)
- [x] P5.3 Giới hạn lần dùng vật hỗ trợ theo ván (nếu mô phỏng P3.3 cho thấy phá thế chơi), nhãn "Hết Hoa" rõ ràng
- [x] P5.4 Hướng dẫn tương tác lần đầu rút gọn, màn cài đặt (nhạc, hiệu ứng, rung, giảm chuyển động, sáng/tối) (đã có sẵn trong gói game-kit: hướng dẫn lần đầu + ManCaiDat)
- Nghiệm thu: test cho từng tính năng, vẫn không có quyền `INTERNET`, dữ liệu chỉ ở bộ nhớ máy (D0).

## Phase P6 - Trang giới thiệu và danh mục

- [x] Ảnh dựng từ app (`app/tool/chup_anh_test.dart`); thêm game vào `tsumind-game-kit` (`danh-muc.json`) để dựng `game.tsumind.com/hop-nhat-hinh-tron/` (phiếu `WEB` tới `tsumind-org/tsumind`)

## Phase P7 - Phát hành

- [x] P7.1 Cổng cập nhật (gói chung 0.3.0), `app-integrity.json`, `network-egress.json`, CI kiểm quyền và test cổng
  (từ P7.1 app có quyền `INTERNET` chỉ để kiểm và tải bản cập nhật, thay tiêu chí không-INTERNET của P5; vẫn không gửi dữ liệu người chơi)
- [x] P7.2 👤 Chủ dự án tạo khoá ký + khoá updater; ghim `TSU_APK_CERT_SHA256` và `TSU_UPDATER_KEY` (đều công khai) ở `android.yml`
- [x] P7.3 👤 Chủ dự án ký và đăng 1.0.0 ở repo `-releases` 02/01/2027 (dựng từ `5fe8cdf`)
- [x] P7.6 Đưa 1.0.0 lên trang: `tai-apk.mjs --cap-nhat hop-nhat-hinh-tron 1.0.0` ở game-kit, đăng ký mã sản phẩm vào bản kê, gửi phiếu `WEB`
- [x] P7.4 Trước khi ký: game-kit sửa câu "Quyền riêng tư" ở màn Giới thiệu và chép lại gói (phiếu LO-0126); trang tải `game.tsumind.com/hop-nhat-hinh-tron/` đã mở (P6)
- [x] P7.7 Bản 1.0.1: vật lý va chạm theo góc, kích thước và tốc độ (`docs/THIET_KE.md` mục 7)
  - [x] Mã, test va chạm, đo độ yên và cân bằng bằng mô phỏng
  - [x] Rà độc lập: không có mục chặn, đã bổ sung test theo góp ý
  - [x] Đo khung hình và xem va chạm trên máy thật
  - [x] 👤 Chủ dự án đã ký và đăng 1.0.1 ngày 02/01/2027 (dựng từ `bbc158b`); đã nâng trang và bản kê
- [ ] P7.5 ⏰ Chỉ khi nộp Google Play: tách bản AAB không có `REQUEST_INSTALL_PACKAGES` và bộ tự cập nhật
- [x] Rà độc lập làn C (opus) trước phát hành 01/01/2027: các lỗi đáng sửa đã sửa, chi tiết ở `logs/STATE.md`
- [x] Khung chơi vuông góc (hình và vật lý), hình vật phẩm dựng 3D, ba bài nhạc nền CC0 (chủ dự án yêu cầu 01/01/2027)
- [x] Thử bản đã sửa trên máy thật 01/01/2027 (số đo ở `logs/STATE.md`)
- [x] Đo khung hình bản cuối 1.0.0: 4 trong 5 lượt đạt, một lượt có khung 57 ms; chấp nhận cho 1.0.0 (agent chọn theo ủy quyền của chủ dự án 01/01/2027), số đo ở `logs/STATE.md`
- [x] 1.0.1: ĐẠT chắc chắn cổng khung hình cho màn 90 Hz (phiếu KN-0122: không khung > 51 ms, tối đa 0,1% khung > 32 ms; ngưỡng này nằm ở
  TESTING_QUALITY 8.1 bản mới, bộ quy ước repo đang ghim chưa có)
- [x] Sau 1.0.1: vật thả thẳng đứng lăn/trượt được, không dựng thành cột (chủ dự án báo 02/01/2027)
- [x] 👤 Chủ dự án đã ký và đăng 1.0.2 ngày 02/01/2027 (hai bản sửa: thả thẳng đứng, hộp kết quả); đã nâng trang và bản kê
- [ ] Sau 1.0.1: mở hộp kết quả lúc hết ván có khung 62-85 ms (đo 02/01/2027, số ở `logs/STATE.md`; TESTING_QUALITY 8.1 đòi sửa khung chậm lặp lại ở cùng thao tác) (02/01/2027: còn 1/12 ván có một khung 56 ms, trước đó 10/11 ván; xem STATE)
- [x] Gói chung 0.6.0: có bản mới giữa ván thì chờ hết ván mới khoá, tối đa 10 phút (ADR-0006 game-kit)
- [x] 1.0.3: nút công cụ ghi rõ giá, bộ biểu tượng riêng cho ba công cụ (chủ dự án yêu cầu 02/01/2027)
- [x] Chủ dự án đã ký và đăng 1.0.3 (trên máy `lm`); đã lên trang (game-kit #92) và bản kê `latest = 1.0.3` ngày 02/01/2027
- [x] Dọn `app/build` và `app/.dart_tool` sau khi không cần dựng nữa

## Quyết định đã tự chọn (chủ dự án ủy quyền 31/12/2026, có thể đảo lại)

1. `level-6`/`level-7` (chùa, tượng Phật): KHÔNG dùng làm vật ghép/gỡ.
2. Tên thương hiệu trên `level-3`: dùng tên chung "Măng Chua".
3. Ảnh `level-*`: chỉ tham chiếu, đã vẽ lại bằng mã.

## Việc còn lại và điều kiện chặn

- P6: xong 01/01/2027; phiếu `WEB` gửi khi có bản phát hành.
- Vật lý viền khung (yêu cầu chủ dự án 31/12/2026): xong 01/01/2027, chi tiết ở `logs/STATE.md`.
- P7: cổng cập nhật đã nối (chủ dự án cho phép quyền mạng 30/12/2026, ADR-0002 game-kit). Chờ khoá do chủ dự án tạo. KHÔNG phát hành khi
  `TSU_APK_CERT_SHA256` còn trống: app sẽ không tự nhận ra bản bị ký lại.
