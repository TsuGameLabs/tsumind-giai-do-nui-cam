# ADR-0002 - Đổi tên trò chơi thành Hợp Nhất Hình Tròn

- **Trạng thái**: Chấp nhận (01/01/2027, chủ dự án yêu cầu)
- **Bối cảnh**: tên cũ "Giải Đố Núi Cấm" không nói đúng cách chơi (thả vật tròn, hai vật giống nhau hợp nhất). Game chưa phát hành bản nào,
  chưa có khoá ký, khoá updater hay mục trong bản kê, nên đổi định danh lúc này không ảnh hưởng người dùng nào.
- **Quyết định**: đổi cả tên hiển thị lẫn định danh.

| Thành phần | Cũ | Mới |
| --- | --- | --- |
| Tên hiển thị | Giải Đố Núi Cấm | Hợp Nhất Hình Tròn |
| Mã sản phẩm, đường dẫn trang | `giai-do-nui-cam` | `hop-nhat-hinh-tron` |
| applicationId, namespace | `com.tsumind.giaidonuicam` | `com.tsumind.hopnhathinhtron` |
| Gói Dart | `giai_do_nui_cam` | `hop_nhat_hinh_tron` |
| Khoá updater (chưa tạo) | `giai-do-nui-cam-updater-1` | `hop-nhat-hinh-tron-updater-1` |
| Repo (chờ chủ dự án hoặc phiên điều phối đổi) | `tsumind-giai-do-nui-cam`, `-releases` | `tsumind-hop-nhat-hinh-tron`, `-releases` |

- **Giữ nguyên**: chủ đề Núi Cấm trong nội dung (tên vật phẩm, vật hỗ trợ), biểu tượng, luật chơi.
- **Hệ quả**: Android coi bản mang tên mới là app khác; bản thử tên cũ trên máy thử không được cập nhật lên và điểm không chuyển sang.
  Sau khi đổi tên repo: sửa liên kết tải trong README, đổi `git remote`, dời thư mục bằng `scripts/projects-move.py`, và không tạo repo
  nào mang tên cũ (GitHub chỉ chuyển hướng khi tên cũ còn trống).
