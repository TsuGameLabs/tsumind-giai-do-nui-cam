# AGENTS.md - tsumind-hop-nhat-hinh-tron

> **ĐỌC FILE NÀY ĐẦU TIÊN trong mọi phiên làm việc mới.**

## Phần A - Quy ước chung của hệ sinh thái (KHÔNG SỬA Ở ĐÂY)

Toàn bộ quy ước chung nằm trong bản sao chỉ-đọc tại
[`.standards/AGENTS.md`](.standards/AGENTS.md). `MUST` đọc file đó trước.

Bản quy ước repo này đang dùng: xem [`.standards-version`](.standards-version).

| Cần gì | Đọc file nào |
| --- | --- |
| Điểm vào, nguyên tắc chung | `.standards/AGENTS.md` |
| Quy trình phiên, khóa file, bàn giao | `.standards/docs/AGENT_PROTOCOL.md` |
| Bảo mật bắt buộc | `.standards/docs/SECURITY_BASELINE.md` |
| Quy tắc `.gitignore` | `.standards/docs/GITIGNORE_POLICY.md` |
| Nhánh, commit, PR, phát hành | `.standards/docs/GIT_WORKFLOW.md` |
| Giao diện và token | `.standards/docs/DESIGN_SYSTEM.md` |
| Logo, favicon, icon ứng dụng | `.standards/docs/BRAND_ASSETS.md` |
| Trang chủ hệ sinh thái, siêu dữ liệu, chân trang | `.standards/docs/ECOSYSTEM_IDENTITY.md` |
| Cấu trúc thư mục | `.standards/docs/PROJECT_STRUCTURE.md` |
| Khả năng truy cập | `.standards/docs/ACCESSIBILITY.md` |
| Kiểm thử và chất lượng mã | `.standards/docs/TESTING_QUALITY.md` |
| Phiên bản và CHANGELOG | `.standards/docs/VERSIONING.md` |

`MUST NOT` sửa bất kỳ file nào trong `.standards/`. Cần đổi quy ước thì mở đề
xuất tại repo `tsumind-standards` theo `.standards/docs/SYNC.md` mục 1.

## Phần B - Riêng của repo này

### B.1. Repo này là gì

- **Loại**: app Android (ADR-0002 game-kit); trang giới thiệu ở `game.tsumind.com/hop-nhat-hinh-tron/` do game-kit dựng (ADR-0003)
- **Bản quốc tế**: `app-quoc-te/` là app "Dew to Peak" riêng cho Google Play, tiếng Anh, dùng lại mã ở `app/` (ADR-0004)
- **Stack**: Flutter 3.50.3 / Dart (`app/`); không có bản chơi trên trình duyệt (ADR-0002 game-kit)
- **Hạng sản phẩm**: C - ngoại tuyến. **Mức phân loại dữ liệu cao nhất**: D0 (không dữ liệu cá nhân; điểm và Hoa Núi ở bộ nhớ máy, và ở Google Drive của chính người chơi nếu họ đăng nhập, ADR-0003)
- **Hình trạng thư mục**: A - ứng dụng đơn, mã ở `app/` (xem B.4)
- **Người liên hệ khi có sự cố**: chủ project TsuMIND

### B.2. Chạy trong 5 phút

```bash
cd app && flutter pub get && flutter analyze --fatal-infos && flutter test   # app Android (ADR-0002 game-kit)
cd app-quoc-te && flutter test --dart-define=TSU_BAN_QUOC_TE=true            # bản quốc tế, luôn kèm cờ này
npm run prepare                    # bật hook pre-commit (một lần sau khi clone)
npm run kiem-tra && npm run check-standards
```

### B.3. Ranh giới sở hữu file

| Vùng | Chủ sở hữu |
| --- | --- |
| `app/` (trừ `app/goi/tsumind_game_kit/`), `app-quoc-te/`, `brand/`, `docs/`, `logs/` | phiên làm việc của repo này |
| `app/goi/tsumind_game_kit/` | `TsuGameLabs/tsumind-game-kit` (`goi/`) - chỉ đồng bộ bằng `tools/dong-bo-goi-flutter.mjs` |
| `tools/serve.mjs`, `tools/kiem-tra.mjs`, `.githooks/`, `.github/workflows/standards.yml`, `.gitignore`, `.gitattributes`, `.editorconfig`, `SECURITY.md` | `TsuGameLabs/tsumind-game-kit` (khung/) - sửa ở đó rồi `dong-bo-khung --apply` |
| `.standards/`, `scripts/*-standards.sh`, `.standards-version` | `tsumind-org/tsumind-standards` - chỉ đồng bộ |

### B.4. Điểm lệch chuẩn đã biết

| Lệch ở đâu | Vì sao | Kế hoạch |
| --- | --- | --- |
| Repo ở org `TsuGameLabs`, không ở `tsumind-org` (`AGENTS.md` mục 4) | Chủ project chọn org riêng cho mảng game (chat 12/11/2026) | Giữ; ghi nhận ở `tsumind-game-kit/README.md` |
| Mã ở `app/` (Flutter), không phải `src/` (`PROJECT_STRUCTURE.md` mục 1) | Bố cục chuẩn của Flutter | Giữ |

### B.5. Việc riêng của repo cần biết trước khi sửa

- Game ĐỘC LẬP: không gọi API của hệ thống khác, không dùng chung DB / phiên / build; nơi khác tích hợp bằng LIÊN KẾT.
- Gọi Google chỉ nằm ở `app/goi/dang_nhap_google/`, chỉ sau khi người chơi bấm đăng nhập (ADR-0003). Khách không gọi Google. Thêm dữ liệu cần giữ thì thêm kho vào `khoTienDo`
  (`app/lib/main.dart`) kèm hàm ghép giao hoán, chạy lại không đổi kết quả; cài đặt không sao lưu.
- Chuỗi hiện ra màn hình viết `dich('tiếng Việt', 'English')`. Đường dẫn tài nguyên bắt đầu bằng `gocTaiNguyen` (`app/lib/loi/tai_nguyen.dart`). `app/` không được phụ thuộc vào
  `app-quoc-te/`, không chứa SDK quảng cáo dù ở dạng tắt (ADR-0004).
- Không tải tài nguyên ngoài (CDN, phông web, analytics). Không thu dữ liệu cá nhân.
- Đồ hoạ, âm thanh, tên gọi phải là của riêng mình hoặc tài nguyên miễn phí có giấy phép rõ (ưu tiên CC0, ghi `NOTICE.md`): không dùng tên, nhân vật, hình ảnh, âm nhạc của trò chơi
  thương mại khác (cơ chế chơi theo thể loại thì được).
- GitHub: trước `gh` / push chạy `gh api user -q .login` (tài khoản `gh` dùng chung giữa các phiên).
