<img src="app/assets/logo.png" alt="Hợp Nhất Hình Tròn" width="48" height="48" />

# Hợp Nhất Hình Tròn

Trò chơi giải đố hợp nhất hình tròn theo vật lý, vật phẩm lấy cảm hứng từ vùng Núi Cấm: thả vật phẩm tròn, ghép hai vật giống nhau thành vật lớn hơn -
từ Giọt Sương đến Đỉnh Núi Cấm - và đừng để chồng vật chạm vạch đỏ.

Một sản phẩm của [TsuMIND](https://tsumind.com) (thương hiệu trò chơi: TsuGameLabs).

- **Hạng sản phẩm**: C - ngoại tuyến (`AUTH_AND_ACCOUNT.md` mục 1): mở ra là chơi, không tài khoản, chỉ dùng mạng để kiểm và tải bản cập nhật.
- **Tên cũ**: Giải Đố Núi Cấm (`giai-do-nui-cam`), đổi ngày 01/01/2027 trước khi phát hành bản đầu.
- **Thể loại**: Trò chơi giải đố
- **Trang giới thiệu**: https://game.tsumind.com/hop-nhat-hinh-tron/ (dựng từ `TsuGameLabs/tsumind-game-kit`, ADR-0003)
- **Tải app**: https://github.com/TsuGameLabs/tsumind-hop-nhat-hinh-tron-releases/releases/latest (APK ký, kèm `SHA256SUMS.txt`)
- **Repo**: `TsuGameLabs/tsumind-hop-nhat-hinh-tron` - danh mục chung ở `TsuGameLabs/tsumind-game-kit`.

## App Android (ADR-0002 game-kit)

```bash
cd app
flutter pub get
flutter analyze --fatal-infos && flutter test
flutter run                      # máy thật / giả lập Android 7.0+
flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64
```

| Phần | Nơi |
| --- | --- |
| Luật chơi Dart thuần (không Flutter) | `app/lib/loi/` - `vat_pham.dart` (10 cấp), `vat_ly.dart` (vật lý bước cố định 1/120 s), `van_choi.dart` (ván chơi), `vi_hoa.dart` (Hoa Núi) |
| Giao diện | `app/lib/giao_dien/` - màn chơi, vẽ bảng và vật phẩm bằng `CustomPainter`, lộ trình hợp thành, kỷ lục |
| Khung chung (chép từ game-kit, KHÔNG sửa) | `app/goi/tsumind_game_kit/` |
| CI | `.github/workflows/android.yml` |

Luật chơi chi tiết: [`docs/LUAT_CHOI.md`](docs/LUAT_CHOI.md). Kiến trúc: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## Cổng kiểm

Yêu cầu: Node >= 22, `gitleaks`, bash.

```bash
npm run prepare          # bật hook pre-commit (một lần sau khi clone)
npm run kiem-tra && npm run check-standards
```

## Bản quyền

Mã nguồn thuộc TsuMIND, không cấp phép sử dụng lại (xem `LICENSE`). Đồ họa, âm thanh, tên gọi là của riêng game.
