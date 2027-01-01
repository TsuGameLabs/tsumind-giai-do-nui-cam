# Luật chơi Hợp Nhất Hình Tròn

Mã nguồn sự thật: `app/lib/loi/` (Dart thuần). Mọi số dưới đây có test ở `app/test/loi_test.dart`.

## Bảng chơi

- Bảng logic 480 x 680 (trục Y hướng xuống), tường hai bên và đáy. Vạch nguy hiểm đứt nét đỏ ở y = 90. Vật thả ở y = 46.
- Lòng khung là hình chữ nhật góc vuông, không bo góc: vật thả sát thành nằm gọn đúng góc. Thành khung vẽ NGOÀI vùng 480 x 680 nên không che vật.
- Vật lý hình tròn tự viết, bước cố định 1/120 s (không phụ thuộc tốc độ khung hình), trọng lực 1900 px/s², tốc độ tối đa 1500 px/s,
  8 vòng lặp giải va chạm mỗi bước. Vật lăn như quả cầu đặc, khối lượng theo diện tích mặt tròn.
- Va chạm theo đúng vật lý thật: hướng văng theo góc lúc vừa chạm, tốc độ văng theo tốc độ rơi và tỉ lệ khối lượng hai vật. Trúng giữa
  thì nảy lên, trúng mép thì lướt qua và lăn tiếp; vật nhỏ bị vật lớn trúng thì văng xa, ngược lại vật lớn chỉ nhích nhẹ.
  Động lượng bảo toàn, không tự sinh năng lượng khi hai vật đã đủ cỡ (vật đang lớn đẩy vật khác ra là chủ ý). Cản lăn (0,05) chỉ tác dụng khi vật đã tì lên nhau. Test: `va_cham_test.dart`.
- Mỗi cấp có độ nảy và độ bám riêng (lúc tính nhân hệ số 1,3 và 0,6; lúc va mạnh độ bám còn một nửa): Giọt Sương nảy .34 và trơn .20, giảm dần/tăng dần tới Đỉnh Núi Cấm nảy .08, bám .50. Va chạm chậm
  thì không nảy. Vật vừa gộp lớn dần trong 0,12 s rồi mới đủ cỡ. Test: `khung_vat_ly_test.dart`, `khung_giao_dien_test.dart`.

## 10 cấp vật phẩm

| Cấp | Vật phẩm | Bán kính | Điểm khi tạo ra |
| --- | --- | --- | --- |
| 1 | Giọt Sương | 20 | 0 |
| 2 | Trái Trâm | 25 | 2 |
| 3 | Trái Dâu | 31 | 4 |
| 4 | Mãng Cầu | 38 | 8 |
| 5 | Lúa Núi Cấm | 46 | 16 |
| 6 | Rượu Cà Na | 55 | 32 |
| 7 | Măng Chua | 65 | 64 |
| 8 | Hồ Thanh Long | 76 | 128 |
| 9 | Hồ Thủy Liêm | 88 | 256 |
| 10 | Đỉnh Núi Cấm | 100 | 512 |

Hai vật cấp 10 chạm nhau: cả hai biến mất, +1024 điểm. Vật thả ngẫu nhiên cấp 1-4 với trọng số 40/30/20/10 (RNG theo hạt giống).

## Thả, hồi, hợp nhất

- Kéo ngang để ngắm (vị trí kẹp theo bán kính vật), nhả tay hoặc chạm để thả. Hồi 600 ms giữa hai lần thả.
- Hợp nhất xử lý SAU bước mô phỏng bằng hàng đợi; tập `đang xử lý` chặn một vật tham gia hai lần gộp. Vật mới ở trung điểm theo khối lượng.

## Thua

Có vật với `y - bán kính < 90` liên tục 2,5 s thì thua. Vật mới thả có ân hạn 1 s, vật mới gộp có ân hạn 0,5 s. Thời gian đếm theo
bước mô phỏng.

## Hoa Núi và vật hỗ trợ

- Bắt đầu 15 Hoa. Cuối ván nhận `floor(điểm / 400)`, tối đa 20. Quà hằng ngày +5. Mỗi vật hỗ trợ giá 5 Hoa.
- Mỗi ván dùng tối đa 3 lần vật hỗ trợ (cả ba loại cộng lại).
- **Nước Suối Núi Cấm**: vật kế tiếp thả là vạn năng - gộp với mọi vật chạm vào (trừ cấp cuối), kết quả lên một cấp.
- **Gió Bảy Núi**: đổi vật đang cầm sang vật khác.
- **Gậy Tre**: chạm một vật trên bảng để gỡ bỏ.

## Sao

Theo điểm cuối ván: 2000 → 1 sao, 5000 → 2 sao, 9000 → 3 sao (chỉnh ở P3.3 theo mô phỏng; đo lại với vật lý 1.0.1, 60 ván ngẫu nhiên và 120 ván khéo: trung vị ~4100 và ~5700, giữ nguyên mốc).

## Nội dung

Chỉ tham khảo cơ chế thể loại. Hình vật phẩm tự dựng 3D (`tools/vat-pham/`), nhạc nền phạm vi công cộng (`NOTICE.md`); không dùng hình/âm thanh/tên của trò chơi khác. Không dùng tượng, chùa hay vật thờ
làm vật để ghép hoặc gỡ bỏ.
