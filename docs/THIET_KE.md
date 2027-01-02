# THIET_KE.md - Thiết kế trò chơi Hợp Nhất Hình Tròn (GDD v2)

> Hợp nhất từ: `docs/LUAT_CHOI.md` (luật đang chạy, mã nguồn sự thật `app/lib/loi/`), tài liệu agent bản web cũ (Downloads, 31/12/2026),
> bộ ảnh `level-1..7` do chủ dự án cung cấp, ảnh/video chụp trò chơi tham khảo. Stack giữ Flutter (ADR-0001); mọi nội dung bản web
> cũ chỉ còn giá trị về thiết kế, không phải về kỹ thuật.

## 1. Định vị

- Giải đố hợp nhất theo vật lý (cùng thể loại Suika), chủ đề **địa phương Núi Cấm, An Giang**: nông sản, đặc sản, hồ, cảnh quan.
- Chơi ngoại tuyến (hạng C, dữ liệu D0); chỉ dùng mạng để kiểm và tải bản cập nhật. Một ván chơi được trong 3-10 phút, một tay, dọc.
- Điểm khác biệt: mỗi cấp là một "quả cầu thuỷ tinh" chứa một cảnh Núi Cấm (như bộ ảnh `level-*`), có tên và một dòng giới thiệu ngắn,
  nên chơi là sưu tầm và khám phá địa phương, không chỉ chạy điểm.

## 2. Cơ chế (giữ nguyên, đã có test)

Bảng 480x680, bước cố định 1/120 s, hợp nhất qua hàng đợi chống gộp đúp, vạch nguy hiểm 90 với 2,5 s và ân hạn (thả 1 s, gộp 0,5 s),
ví Hoa Núi, 3 vật hỗ trợ, sao 2000/5000/9000. Chi tiết số: `docs/LUAT_CHOI.md`.

Đối chiếu tài liệu tham khảo và quyết định:

| Điểm | Tham khảo | Hiện có | Quyết định |
| --- | --- | --- | --- |
| Hồi giữa hai lần thả | 0,5-0,8 s | 0,6 s | Giữ 0,6 s |
| Thua | quá vạch 2,5-3,0 s | 2,5 s | Giữ 2,5 s |
| Cấp được thả | 1-4 (hoặc 5) | 1-4, trọng số 40/30/20/10 | Giữ; thử thêm cấp 5 ở P5 bằng mô phỏng |
| Số cấp | 10-11 | 10 | Giữ 10; xem mục 4 về nội dung từng cấp |
| Kẹp tường khi hợp nhất | Clamp X theo bán kính mới | đã có | Giữ, có test biên (P3.1) |
| Combo | pitch tăng dần | chưa | Thêm ở P4 (hiệu ứng, không đổi điểm) |

## 3. Bố cục giao diện (dọc, một tay)

Tham khảo bố cục 3 vùng của trò chơi mẫu, điều chỉnh cho điện thoại dọc:

```
┌──────────────────────────┐
│ ← Hợp Nhất Hình Tròn ? ⚙ │  Thanh trên: quay lại, tên, hướng dẫn, cài đặt
│ Điểm 12 340   Kỷ lục 18k │  Điểm lớn, kỷ lục, thanh tiến tới sao kế
│ 🌼 15            [vật kế]│  Ví Hoa Núi; vật kế tiếp (xem trước)
│ ┌──────────────────────┐ │
│ │      (cần thả)       │ │  Bảng chơi: khung tre/đan nong, vạch đỏ đứt nét,
│ │ - - - vạch đỏ - - -  │ │  đường ngắm chấm bi, bóng mờ chỉ điểm rơi
│ │                      │ │
│ └──────────────────────┘ │
│ [Hồ Thủy Liêm][Gió][Gậy] │  3 nút tròn, giá 5 Hoa; vùng chạm >= 48 dp
│ ○─○─○─○─○─○─○─○─○─○ lộ trình │  Lộ trình hợp thành thu gọn, chạm để mở
└──────────────────────────┘
```

Nguyên tắc: vùng chơi chiếm >= 60% chiều cao; nút vật hỗ trợ nằm vùng ngón cái; không chữ nhỏ hơn 12 sp; tương phản đạt WCAG AA
(`.standards/docs/ACCESSIBILITY.md`); có chế độ giảm chuyển động; máy ngang không bắt buộc (khoá dọc).

## 4. Nội dung 10 cấp (đề xuất nâng cấp từ bảng trái cây hiện tại)

Bộ ảnh `level-1..7` của chủ dự án cho thấy hướng nghệ thuật: quả cầu thuỷ tinh trong suốt chứa cảnh, nền đan nong, chữ thư pháp.
Ánh xạ đề xuất (giữ bán kính và điểm của bảng hiện có, chỉ đổi tên và hình):

| Cấp | Hiện có | Đề xuất (nguồn ảnh) | Ghi chú |
| --- | --- | --- | --- |
| 1 | Giọt Sương | Giọt Sương | Giữ, cấp thả nhỏ nhất |
| 2 | Trái Trâm | Trái Trâm | Giữ |
| 3 | Trái Dâu | Trái Dâu | Giữ |
| 4 | Mãng Cầu | Mãng Cầu | Giữ (cấp thả lớn nhất) |
| 5 | Trái Bơ | **Lúa Núi Cấm** (`level-1`) | Nông sản địa phương |
| 6 | Trái Thốt Nốt | **Rượu Cà Na** (`level-2`) | Đặc sản; chỉ hình trái cà na, không hình chai rượu hay thương hiệu |
| 7 | Mít Rừng | **Măng chua** (`level-3`) | Ảnh gốc in thương hiệu "Mạnh Tông": chỉ dùng tên chung "Măng chua Núi Cấm", cần chủ dự án xác nhận quyền dùng nếu muốn giữ tên thương hiệu |
| 8 | Sầu Riêng | **Hồ Thanh Long** (`level-4`) | Hồ, cáp treo |
| 9 | Bánh Xèo Rau Rừng | **Hồ Thủy Liêm** (`level-5`) | Cá koi, hồ; trùng tên vật hỗ trợ hiện tại (xem dưới) |
| 10 | Đỉnh Núi Cấm | **Núi Cấm** (cảnh đỉnh núi, vẽ mới) | Cấp cuối, hai vật chạm nhau biến mất +1024 |

**Chưa dùng, chờ chủ dự án quyết (không tự quyết)**: `level-6` (Chùa Phật Lớn) và `level-7` (tượng Phật Di Lặc). Quy tắc hiện hành
của repo (`docs/LUAT_CHOI.md`, mục Nội dung) cấm dùng tượng, chùa, vật thờ làm vật để ghép hoặc gỡ bỏ, vì người chơi sẽ bị va chạm,
gộp, xoá đi. Mặc định: không đưa hai cảnh này vào bảng cấp. Phương án nếu chủ dự án muốn có: để ở màn giới thiệu địa danh hoặc ảnh
nền tĩnh, không tương tác, không bị phá huỷ.

Tên vật hỗ trợ "Nước Hồ Thủy Liêm" trùng cấp 9: nếu cấp 9 đổi thành Hồ Thủy Liêm thì đổi tên vật hỗ trợ (đề xuất **Nước Suối Núi Cấm**).

Ràng buộc nội dung (không đổi): hình, hiệu ứng âm thanh, tên là của riêng mình, nhạc nền phạm vi công cộng (CC0); không dùng tên, nhân vật, hình, nhạc của trò chơi thương mại
khác. Ảnh chụp "Đấu Trí Hoàng Cung" chỉ để tham khảo bố cục và cảm giác, không sao chép hình, chữ, biểu tượng. Ảnh `level-*` có dấu
sao nhỏ ở góc (nguồn sinh ảnh): phải cắt bỏ hoặc vẽ lại, không dùng nguyên bản làm tài nguyên phát hành.

## 5. Vật hỗ trợ và Hoa Núi

Giữ 3 vật (vạn năng, đổi vật, gỡ một vật) giá 5 Hoa, khởi đầu 15 Hoa, thưởng cuối ván `floor(điểm/200)` tối đa 20, quà ngày +5.
Bổ sung đề xuất (P5, mô phỏng cân bằng trước khi chốt): giới hạn tối đa mỗi vật 3 lần mỗi ván để tránh phá thế chơi; nhãn "Hết Hoa"
rõ ràng khi không đủ.

Biểu tượng công cụ (1.0.3, `app/lib/giao_dien/bieu_tuong.dart`): vẽ vectơ, lưới 24 x 24, ô bo góc màu riêng, nét trắng. Giá ghi "Giá 5"
kèm bông hoa giống hệt ô Hoa Núi, vì chữ "5 Hoa" trơ trọi từng bị đọc nhầm thành số hoa còn lại.

## 6. Hiệu ứng và âm thanh (P4)

- **Hợp nhất**: cánh hoa/đốm sáng bắn ra theo màu cấp; cấp >= 7 rung màn hình nhẹ (tắt khi bật giảm chuyển động).
- **Cảnh báo thua**: viền vạch đỏ nhấp nháy khi có vật ở trên vạch quá 1 s; không dùng nhấp nháy quá 3 lần/giây (an toàn ánh sáng).
- **Combo**: hợp nhất liên tiếp trong 1,2 s tăng cao độ âm; hiển thị "x2, x3" nhỏ cạnh điểm.
- **Âm thanh riêng**: tiếng thả, va chạm, hợp nhất theo cấp, thua; ba bài nhạc nền dịu phát nối nhau, nghỉ 4 giây giữa bài để nghe lâu không chán, có nút tắt riêng (nhạc / hiệu ứng).
  Tự tạo hoặc nguồn giấy phép rõ ràng ghi vào `NOTICE.md`; tổng dung lượng âm thanh <= 1,5 MiB để giữ ngân sách APK.
- Rung xúc giác nhẹ khi hợp nhất cấp cao và khi thua; tôn trọng cài đặt rung.

## 7. Lỗi vật lý thường gặp và cách xử lý

| Lỗi | Cách xử lý | Kiểm chứng |
| --- | --- | --- |
| Gộp đúp (3 vật chạm cùng lúc sinh 2 vật) | Tập "đang xử lý" + hàng đợi sau bước mô phỏng (đã có) | `loi_test.dart` đồng thời |
| Vật mới kẹt tường | Kẹp X theo bán kính cấp mới (đã có); thêm đẩy ra tường nếu chồng lấn còn lại | Test biên P3.1 |
| Xuyên vật ở tốc độ cao | Tốc độ tối đa 1500 px/s, bước 1/120 s, 8 vòng giải, góc va chạm lấy lúc vừa chạm (đã có) | Test thả cao nhất, đáy |
| Run rẩy, trôi chậm khi chất đống | Cản lăn 0,05, dập khi chậm hơn 8 đơn vị/giây, va chạm chậm không nảy | `khung_vat_ly_test.dart` đo độ dịch trong 1 s |
| Vật bị trúng gần như đứng yên, vật rơi chỉ lăn nhẹ | Cú va mạnh không tính cản lăn, ma sát theo bề mặt trượt; chỉ xoá xoay sau 12 bước đứng yên | `va_cham_test.dart`, `tool/do_va_cham.dart` |
| Tự xoay mãi tại chỗ khi bị kẹp | Vật dời chậm hơn 1 đơn vị/giây và mép xoay chậm hơn 16 đơn vị/giây thì dừng xoay | `dung_yen_test.dart` |
| Vẽ 90 lần/giây dù không gì chuyển động | Cả bảng dời dưới 0,5 đơn vị trong nửa giây thì vòng lặp nghỉ, chạm là chạy lại | `vong_lap_nghi_test.dart` |
| Vật sát thành bị che một phần | Thành vẽ ngoài vùng vật lý; khung góc vuông cả hình lẫn vật lý; rung thì rung cả khung | `khung_giao_dien_test.dart`, thử máy thật |
| Thả cùng một chỗ thì vật đứng thành cột | Mỗi lần thả lệch 1-4 đơn vị và xoay nhẹ, tất định theo hạt giống, không đổi thứ tự vật | `tha_thang_test.dart` |
| Thua oan do vật nảy qua vạch | Ân hạn sau thả/gộp (đã có) | Test ân hạn |
| Khác biệt giữa máy nhanh/chậm | Bộ tích luỹ thời gian, kẹp 50 ms mỗi khung (đã có) | Tất định cùng hạt giống |

## 8. Ngân sách và chất lượng

APK tách ABI <= 10 MiB tải xuống (đạt 8,2 MB nén arm64 ở bản dựng thử), khởi động lạnh <= 2 s, 60 FPS ổn định trên máy tầm thấp
(Android 8+). Mỗi Phase đóng khi `flutter analyze --fatal-infos`, `flutter test` xanh và đã dọn build.

## 9. Tính năng cố ý KHÔNG làm

- Bảng xếp hạng toàn cầu/bạn bè, tài khoản, chia sẻ qua máy chủ, mua hàng trong app: trái ADR-0008 (dữ liệu ở thiết bị) và hạng C ngoại tuyến.
  Thay bằng: kỷ lục cục bộ 10 ván tốt nhất, thẻ ảnh kết quả lưu vào máy (P5, không cần mạng), thành tựu cục bộ (sưu tầm đủ 10 cấp).
- Bản chạy trên web/iOS/Linux/macOS: ngoài phạm vi (ADR-0001, thứ tự nền tảng ADR-0009).
