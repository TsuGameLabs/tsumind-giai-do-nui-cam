/// Bảng 10 cấp vật phẩm Núi Cấm - dữ liệu thuần, không phụ thuộc Flutter.
library;

/// Kích thước bảng chơi logic (đơn vị: điểm ảnh logic, trục Y hướng xuống).
const double beRongBang = 480;
const double chieuCaoBang = 680;

/// Vạch nguy hiểm: vật nằm trên vạch quá lâu thì thua.
const double yVachNguyHiem = 90;

/// Vị trí (y) thả vật phẩm.
const double yThaVat = 46;

class VatPham {
  const VatPham({
    required this.ten,
    required this.banKinh,
    required this.diem,
    required this.mau,
    required this.mauToi,
  });

  final String ten;
  final double banKinh;

  /// Điểm cộng khi một vật cấp này được TẠO RA từ hợp nhất.
  final int diem;

  /// Màu chính / màu đậm (0xAARRGGBB) - tầng giao diện dùng để vẽ.
  final int mau;
  final int mauToi;
}

const List<VatPham> dsVatPham = [
  VatPham(ten: 'Giọt Sương', banKinh: 20, diem: 0, mau: 0xFFBDE9F5, mauToi: 0xFF5FB4D1),
  VatPham(ten: 'Trái Trâm', banKinh: 25, diem: 2, mau: 0xFF7B4FA0, mauToi: 0xFF4A2670),
  VatPham(ten: 'Trái Dâu', banKinh: 31, diem: 4, mau: 0xFFE5484D, mauToi: 0xFF9E1F2A),
  VatPham(ten: 'Mãng Cầu', banKinh: 38, diem: 8, mau: 0xFF8DBE5A, mauToi: 0xFF4F7F2E),
  VatPham(ten: 'Lúa Núi Cấm', banKinh: 46, diem: 16, mau: 0xFFE8B93A, mauToi: 0xFF9A6A12),
  VatPham(ten: 'Rượu Cà Na', banKinh: 55, diem: 32, mau: 0xFFB5B845, mauToi: 0xFF6B6F1E),
  VatPham(ten: 'Măng Chua', banKinh: 65, diem: 64, mau: 0xFF7CC47A, mauToi: 0xFF2F7A3A),
  VatPham(ten: 'Hồ Thanh Long', banKinh: 76, diem: 128, mau: 0xFF8FD0E0, mauToi: 0xFF2E7B93),
  VatPham(ten: 'Hồ Thủy Liêm', banKinh: 88, diem: 256, mau: 0xFF6CB6E8, mauToi: 0xFF245F9A),
  VatPham(ten: 'Đỉnh Núi Cấm', banKinh: 100, diem: 512, mau: 0xFF9FD3F2, mauToi: 0xFF2F77B5),
];

const int soCap = 10;

/// Điểm thưởng khi hai vật cấp cuối chạm nhau (cả hai biến mất).
const int diemHaiCapCuoi = 1024;

/// Trọng số thả cho cấp 1..4.
const List<int> trongSoTha = [40, 30, 20, 10];
