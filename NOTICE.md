# Ghi công và tài nguyên của bên thứ ba

- `app/assets/logo.png`, `brand/nguon/logo-goc.png`: logo của game, tài sản thương hiệu TsuMIND. Ảnh chia sẻ và bộ favicon của trang
  giới thiệu nằm ở `TsuGameLabs/tsumind-game-kit` (`trang/hop-nhat-hinh-tron/`), sinh từ dây chuyền chính thức `tsumind-org/tsumind`
  (`packages/brand/build-assets.js`). Chữ trên ảnh chia sẻ: phông Be Vietnam Pro (SIL Open Font License 1.1).

- `app/assets/vat_pham.webp`: hình các vật phẩm do TsuMIND tự dựng mô hình 3D và kết xuất bằng Blender (`tools/vat-pham/`), không dùng mô
  hình hay hoạ tiết của bên thứ ba.
- `app/assets/am_thanh/*.wav` (tha, gop, combo, thang, thua): âm thanh do TsuMIND tự tổng hợp bằng mã, không dùng mẫu của bên thứ ba.
- Nhạc nền, đều phát hành theo CC0 1.0 (phạm vi công cộng) trên OpenGameArt (đã kiểm giấy phép ở trang gốc 01/01/2027); đã cắt, chỉnh độ to và mã hoá lại sang Ogg Opus:
  - `app/assets/am_thanh/nen_1.ogg`: "Balance", Komiku / Loyalty Freak Music (album It's time for adventure vol 2), https://opengameart.org/node/82431
  - `app/assets/am_thanh/nen_2.ogg`: "Morning Sky", Centurion_of_war, https://opengameart.org/node/179462
  - `app/assets/am_thanh/nen_3.ogg`: "Asianoriental1", Tozan, https://opengameart.org/node/49507
- Gói phụ thuộc mới: `audioplayers` (phát âm thanh từ tệp trong gói), `path_provider` + `share_plus` (lưu thẻ kết quả vào thư mục
  tạm của app rồi mở bảng chia sẻ của hệ thống). Không gói nào gọi mạng trong cách dùng của game; giấy phép theo từng gói trên pub.dev.
