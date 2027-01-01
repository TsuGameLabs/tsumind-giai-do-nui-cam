/// Nơi giữ một bản sao lưu của người chơi ngoài thiết bị. Gói chung KHÔNG có lớp nào gọi mạng: lớp thật nằm trong repo
/// của trò chơi đã được duyệt (ADR-0070 của bộ quy ước, mục 3).
abstract interface class KhoDamMay {
  /// `null` khi chưa có bản nào.
  Future<String?> doc();
  Future<void> ghi(String noiDung);

  /// Xoá mọi bản của trò chơi này. Chưa có bản nào cũng là thành công.
  Future<void> xoa();
}

/// Một cách đăng nhập. Không trả về danh tính: trò chơi không cần email, tên hay ảnh (ADR-0070 mục 2.2).
abstract interface class CachDangNhap {
  /// Sai khi nền tảng không hỗ trợ: không hiện nút chết.
  bool get sanSang;

  /// [hoi] đúng thì được mở trang xin quyền. `null` khi người chơi từ chối, hoặc chưa cấp quyền mà [hoi] sai.
  Future<KhoDamMay?> moKho({required bool hoi});

  /// Quên phiên trên máy, không thu hồi quyền.
  Future<void> dangXuat();

  /// Thu hồi quyền đã cấp. Với Google, việc này áp cho MỌI trò chơi chung dự án Google Cloud.
  Future<void> thuHoi();
}
