# ADR-0001 - Hợp Nhất Hình Tròn là app Flutter, không phải web

> Lúc ra quyết định trò chơi tên là Giải Đố Núi Cấm; đổi tên ngày 01/01/2027.

- **Trạng thái**: Chấp nhận (31/12/2026)
- **Bối cảnh**: bản nguyên mẫu đầu tiên là web (TypeScript, Vite, Matter.js). ADR-0002 của `tsumind-game-kit` quy định mọi game
  TsuGameLabs là app Android Flutter, bỏ chơi trên trình duyệt; trang giới thiệu do game-kit dựng.
- **Quyết định**: viết lại bằng Flutter. Luật chơi và bảng số giữ nguyên từ đặc tả nguyên mẫu; vật lý Matter.js thay bằng vật lý hình
  tròn Dart thuần bước cố định 1/120 s; nguyên mẫu web còn trong lịch sử git nếu cần đối chiếu.
- **Hệ quả**: dùng gói `tsumind_game_kit`; test đơn vị cho lõi; không phụ thuộc thư viện vật lý ngoài; CI `android.yml`.
