# Ghi công và tài nguyên của bên thứ ba

- `app/assets/logo.png`, `brand/nguon/logo-goc.png`: logo của game, tài sản thương hiệu TsuMIND. Ảnh chia sẻ và bộ favicon của trang
  giới thiệu nằm ở `TsuGameLabs/tsumind-game-kit` (`trang/giai-do-nui-cam/`), sinh từ dây chuyền chính thức `tsumind-org/tsumind`
  (`packages/brand/build-assets.js`). Chữ trên ảnh chia sẻ: phông Be Vietnam Pro (SIL Open Font License 1.1).

- `app/assets/am_thanh/*.wav` (tha, cham, gop, combo, thang, thua, nen): âm thanh do TsuMIND tự tổng hợp bằng mã (sóng sin), không dùng
  mẫu của bên thứ ba; tổng khoảng 0,6 MiB.
- Gói phụ thuộc mới: `audioplayers` (phát âm thanh từ tệp trong gói), `path_provider` + `share_plus` (lưu thẻ kết quả vào thư mục
  tạm của app rồi mở bảng chia sẻ của hệ thống). Không gói nào gọi mạng trong cách dùng của game; giấy phép theo từng gói trên pub.dev.
