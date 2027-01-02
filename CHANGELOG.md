# Nhật ký thay đổi

Định dạng theo `.standards/docs/VERSIONING.md` mục 3.

## [Chưa phát hành]

### Thêm
- Màn đầu có hai lối vào: đăng nhập bằng Google để giữ tiến độ khi đổi máy, hoặc chơi với tư cách khách.
- Kỷ lục, Hoa Núi và bộ sưu tập sao lưu vào thư mục riêng của trò chơi trong Google Drive của người chơi, tự ghép khi chơi trên nhiều máy (ADR-0003).
- Từ bản này, chơi với tư cách khách thì gỡ trò chơi là mất điểm. Điểm đang có trên máy là điểm của khách; cập nhật không làm mất.
- Cài đặt có mục "Tài khoản và dữ liệu": sao lưu ngay, đăng xuất, xoá bản sao lưu (chọn xoá cả mã nhận kho), ngắt kết nối Google, xoá dữ liệu trên máy.

### Sửa

- Thả vật đúng một chỗ không còn dựng thành cột đứng yên: vật lăn và trượt xuống như thật.

## [1.0.1] - 02/01/2027

### Đổi
- Va chạm chân thực hơn: vật rơi trúng vật khác sẽ văng, lăn và trượt theo góc va chạm, kích thước và tốc độ của hai vật. Vật nhỏ bị vật
  lớn rơi trúng văng xa; trúng mép thì lướt qua và lăn tiếp.
- Vật nằm trên sườn thoải của vật lớn tự lăn xuống, không còn đứng kẹt.
- Tính toán va chạm nhanh hơn khi khung có nhiều vật.

## [1.0.0] - 02/01/2027

### Đổi
- Trò chơi đổi tên từ Giải Đố Núi Cấm thành Hợp Nhất Hình Tròn, gồm cả mã sản phẩm và `applicationId` (ADR-0002).
- Khung chơi vuông góc hoàn toàn, không còn bo góc, dễ căn vật vào sát góc.
- Hình mười vật phẩm và vật vạn năng dựng lại bằng mô hình 3D.
- Có bản mới khi đang giữa ván thì chờ hết ván mới yêu cầu cập nhật, tối đa 10 phút; hết hạn thì ghi kết quả ván dở rồi mới khoá.
- Nhạc nền mới: ba bài phát nối nhau, nghỉ giữa bài, thay cho đoạn nhạc ngắn lặp mãi.

### Sửa
- Bấm Quay lại giữa ván luôn mở hộp Tạm dừng; trước đây có thể thoát thẳng và mất ván.
- Bấm Quay lại ngay lúc hết ván không còn làm hộp kết quả hiện đè lên màn chính.
- Nhạc nền phát lại khi chơi tiếp sau lúc rời app ở hộp kết quả hoặc hướng dẫn.
- Nút Nước Suối Núi Cấm tắt sáng ngay khi đã thả vật vạn năng; hộp kết quả không tràn ngang ở màn hẹp hoặc chữ lớn.
- Vật thả sát rìa không còn bị thành khung che: thành nằm ngoài vùng chơi.
- Vật vạn năng của Nước Suối Núi Cấm hiện đúng; trước đây vật đang cầm và ba nút hỗ trợ có thể biến mất trên máy thật.
- Chơi lâu không còn khựng khi hợp nhất: mọi vật vẽ bằng một lệnh từ một tấm ảnh chung, chữ điểm dựng một lần, nhạc nền không hỏi vị trí
  phát ở mỗi khung hình.
- Mọi vật đã nằm yên thì trò chơi thôi vẽ cho tới lần chạm kế tiếp: máy đỡ nóng và đỡ tốn pin.
- Kéo ngắm khi bảng đang yên mượt hơn: trò chơi vẽ liền mạch trong lúc kéo.
- Vật bị kẹp giữa chồng không còn tự xoay mãi tại chỗ.
- Vật va chạm, lăn, xoay, nảy và bám theo từng loại; chuyển động nội suy theo tần số màn hình. Hàng điểm không tràn ở màn hẹp.

### Thêm
- Cổng cập nhật (gói `tsumind_game_kit` 0.4.0): app kiểm bản kê có chữ ký ở `tsumind.com`, có bản mới thì khoá bản cũ và dẫn sang cập nhật.
  Mất mạng vẫn chơi được. Thêm quyền `INTERNET`, `REQUEST_INSTALL_PACKAGES`, `POST_NOTIFICATIONS`, chỉ dùng cho việc này.
- App Android `app/` (Flutter 3.50.3, `com.tsumind.hopnhathinhtron`, ADR-0002 game-kit): trò chơi giải đố hợp nhất theo vật lý với 10 cấp
  vật phẩm Núi Cấm, vật lý hình tròn bước cố định 1/120 s, hợp nhất chống gộp đúp, vạch nguy hiểm (2,5 s, ân hạn sau thả/gộp), 3 vật
  hỗ trợ (Nước Suối Núi Cấm, Gió Bảy Núi, Gậy Tre) mua bằng Hoa Núi, thưởng quà ngày, kỷ lục 10 ván tốt nhất, tạm dừng/tự dừng khi
  rời app, hướng dẫn lần đầu, cài đặt âm thanh/rung/giảm chuyển động/Sáng-Tối. CI `android.yml`.
