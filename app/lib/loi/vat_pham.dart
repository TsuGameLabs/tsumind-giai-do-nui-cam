/// Bảng 10 cấp vật phẩm Núi Cấm - dữ liệu thuần, không phụ thuộc Flutter.
library;

/// Kích thước bảng chơi logic (đơn vị: điểm ảnh logic, trục Y hướng xuống).
const double beRongBang = 480;
const double chieuCaoBang = 680;

/// Bán kính bo tròn hai góc đáy lòng khung: vật nhỏ rơi sát thành sẽ lăn theo góc bo vào trong.
const double boGocDay = 72;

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
    required this.nay,
    required this.bam,
  });

  final String ten;
  final double banKinh;

  /// Điểm cộng khi một vật cấp này được TẠO RA từ hợp nhất.
  final int diem;

  /// Màu chính / màu đậm (0xAARRGGBB) - tầng giao diện dùng để vẽ.
  final int mau;
  final int mauToi;

  /// Chất liệu: độ nảy (0..1) và độ bám (hệ số ma sát). Vật nhẹ mọng nảy hơn, vật nặng gần như không nảy.
  final double nay;
  final double bam;
}

const List<VatPham> dsVatPham = [
  VatPham(ten: 'Giọt Sương', banKinh: 20, diem: 0, mau: 0xFFBDE9F5, mauToi: 0xFF5FB4D1, nay: 0.34, bam: 0.20),
  VatPham(ten: 'Trái Trâm', banKinh: 25, diem: 2, mau: 0xFF7B4FA0, mauToi: 0xFF4A2670, nay: 0.30, bam: 0.30),
  VatPham(ten: 'Trái Dâu', banKinh: 31, diem: 4, mau: 0xFFE5484D, mauToi: 0xFF9E1F2A, nay: 0.26, bam: 0.35),
  VatPham(ten: 'Mãng Cầu', banKinh: 38, diem: 8, mau: 0xFF8DBE5A, mauToi: 0xFF4F7F2E, nay: 0.22, bam: 0.45),
  VatPham(ten: 'Lúa Núi Cấm', banKinh: 46, diem: 16, mau: 0xFFE8B93A, mauToi: 0xFF9A6A12, nay: 0.14, bam: 0.50),
  VatPham(ten: 'Rượu Cà Na', banKinh: 55, diem: 32, mau: 0xFFB5B845, mauToi: 0xFF6B6F1E, nay: 0.20, bam: 0.35),
  VatPham(ten: 'Măng Chua', banKinh: 65, diem: 64, mau: 0xFF7CC47A, mauToi: 0xFF2F7A3A, nay: 0.16, bam: 0.40),
  VatPham(ten: 'Hồ Thanh Long', banKinh: 76, diem: 128, mau: 0xFF8FD0E0, mauToi: 0xFF2E7B93, nay: 0.12, bam: 0.40),
  VatPham(ten: 'Hồ Thủy Liêm', banKinh: 88, diem: 256, mau: 0xFF6CB6E8, mauToi: 0xFF245F9A, nay: 0.10, bam: 0.40),
  VatPham(ten: 'Đỉnh Núi Cấm', banKinh: 100, diem: 512, mau: 0xFF9FD3F2, mauToi: 0xFF2F77B5, nay: 0.08, bam: 0.50),
];

const int soCap = 10;

/// Điểm thưởng khi hai vật cấp cuối chạm nhau (cả hai biến mất).
const int diemHaiCapCuoi = 1024;

/// Trọng số thả cho cấp 1..4.
const List<int> trongSoTha = [40, 30, 20, 10];
