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
  VatPham(ten: 'Trái Bơ', banKinh: 46, diem: 16, mau: 0xFF5E9B45, mauToi: 0xFF2F5E27),
  VatPham(ten: 'Trái Thốt Nốt', banKinh: 55, diem: 32, mau: 0xFFB98A5B, mauToi: 0xFF6E4A2B),
  VatPham(ten: 'Mít Rừng', banKinh: 65, diem: 64, mau: 0xFFE8C44A, mauToi: 0xFFA87E1B),
  VatPham(ten: 'Sầu Riêng', banKinh: 76, diem: 128, mau: 0xFFA9B33F, mauToi: 0xFF6B7420),
  VatPham(ten: 'Bánh Xèo Rau Rừng', banKinh: 88, diem: 256, mau: 0xFFF2B53D, mauToi: 0xFFB5731A),
  VatPham(ten: 'Nóc Nhà Miền Tây', banKinh: 100, diem: 512, mau: 0xFF6FB8E8, mauToi: 0xFF2F77B5),
];

const int soCap = 10;

/// Điểm thưởng khi hai vật cấp cuối chạm nhau (cả hai biến mất).
const int diemHaiCapCuoi = 1024;

/// Trọng số thả cho cấp 1..4.
const List<int> trongSoTha = [40, 30, 20, 10];
