# Nhật ký thay đổi

Định dạng theo `.standards/docs/VERSIONING.md` mục 3.

## [Chưa phát hành]

### Đổi
- Tên trò chơi từ Giải Đố Núi Cấm thành Hợp Nhất Hình Tròn, mã `hop-nhat-hinh-tron`, `com.tsumind.hopnhathinhtron`. Tên vật phẩm giữ nguyên.

### Sửa
- Vật thả sát rìa không còn bị thành khung che: thành nằm ngoài vùng chơi, góc đáy bo tròn để vật lăn vào trong.
- Vật va chạm, lăn, xoay, nảy và bám theo từng loại; chuyển động nội suy theo tần số màn hình. Hàng điểm không tràn ở màn hẹp.

### Thêm
- Cổng cập nhật (gói `tsumind_game_kit` 0.3.0): app kiểm bản kê có chữ ký ở `tsumind.com`, có bản mới thì khoá bản cũ và dẫn sang cập nhật.
  Mất mạng vẫn chơi được. Thêm quyền `INTERNET`, `REQUEST_INSTALL_PACKAGES`, `POST_NOTIFICATIONS`, chỉ dùng cho việc này.
- App Android `app/` (Flutter 3.50.3, `com.tsumind.hopnhathinhtron`, ADR-0002 game-kit): trò chơi giải đố hợp nhất theo vật lý với 10 cấp
  vật phẩm Núi Cấm, vật lý hình tròn bước cố định 1/120 s, hợp nhất chống gộp đúp, vạch nguy hiểm (2,5 s, ân hạn sau thả/gộp), 3 vật
  hỗ trợ (Nước Suối Núi Cấm, Gió Bảy Núi, Gậy Tre) mua bằng Hoa Núi, thưởng quà ngày, kỷ lục 10 ván tốt nhất, tạm dừng/tự dừng khi
  rời app, hướng dẫn lần đầu, cài đặt âm thanh/rung/giảm chuyển động/Sáng-Tối. Đồ họa vẽ bằng mã. CI `android.yml`.
