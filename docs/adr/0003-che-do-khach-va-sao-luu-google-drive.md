# ADR-0003 - Chế độ khách và sao lưu vào Google Drive của người chơi

- **Trạng thái**: Chấp nhận. ADR-0072 có hiệu lực từ bộ quy ước v14.2.0. Chưa phát hành: còn các việc ở mục 3.
- **Ngày**: 02/01/2027
- **Liên quan**: ADR-0070 và ADR-0072 của bộ quy ước (`.standards/docs/adr/`), ADR-0007 của `tsumind-game-kit`.

## 1. Bối cảnh

Người chơi đổi máy thì mất kỷ lục, Hoa Núi và bộ sưu tập. Chủ dự án yêu cầu có đăng nhập Google kèm chế độ khách (02/01/2027).

## 2. Quyết định

1. Lần mở đầu có hai nút ngang hàng. Chọn khách thì không hỏi lại và app không gọi máy chủ nào của Google.
2. Đăng nhập chỉ xin phạm vi `drive.appdata`. Không xin email, tên, ảnh. App gọi thẳng `www.googleapis.com` (bản sao lưu) và
   `oauth2.googleapis.com` (thu hồi quyền); trang xin quyền do dịch vụ Google Play trên máy mở.
3. Mã gọi Google chỉ nằm ở `app/goi/dang_nhap_google/`. Mã truy cập do dịch vụ Google trên máy giữ; app không ghi ra tệp hay nhật ký.
4. Sao lưu ba kho: kỷ lục, Hoa Núi, bộ sưu tập. Cài đặt và âm lượng ở lại máy.
5. Ghép tự động: kỷ lục hợp lại và giữ 10 lượt tốt nhất; bộ sưu tập lấy cấp cao hơn; Hoa Núi lấy bản có nhiều lần đổi hơn (`lan`), vì lấy số lớn
   hơn thì Hoa đã tiêu sẽ quay lại.
6. Tắt sao lưu và chép máy của Android (`allowBackup`, `dataExtractionRules`), để câu "gỡ trò chơi là mất" của chế độ khách là đúng.

7. Dự án Google Cloud `tsumind-games` chỉ dùng cho trò chơi này. Trò khác và bản quốc tế dùng dự án riêng (ADR-0072 mục 2.3), để không
   đọc được bản sao lưu của nhau.
8. Gỡ quyền `USE_BIOMETRIC` và `USE_FINGERPRINT` mà thư viện Google chèn vào APK.

## 3. Hệ quả

- Hai máy cùng chơi lúc mất mạng rồi mới ghép: kỷ lục và bộ sưu tập đủ cả hai, Hoa Núi chỉ giữ của máy đổi nhiều hơn.
- Xoá bản trên Drive, ngắt kết nối, xoá dữ liệu trên máy là ba việc riêng trong Cài đặt. Xoá bản trên Drive
  để lại mã nhận kho (mã ngẫu nhiên) cho lần đăng nhập sau mở đúng kho trên máy, trừ khi người chơi chọn xoá cả mã.
- Chỉ bản ký bằng khoá phát hành đăng nhập được, vì mã ứng dụng Android gắn với vân tay khoá đó. Bản thử ký debug báo lỗi đăng nhập.
- Trước khi phát hành: thử trên điện thoại thật, rà độc lập mã đăng nhập, trang quyền riêng tư nhắc Google Drive và mã
  nhận kho, xác minh Nghị định 147/2024 (ADR-0072 mục 2.5).
