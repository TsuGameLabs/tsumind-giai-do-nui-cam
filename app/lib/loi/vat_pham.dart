/// Bảng 10 cấp vật phẩm Núi Cấm - dữ liệu thuần, không phụ thuộc Flutter.
library;

import 'package:tsumind_game_kit/tsumind_game_kit.dart' show dich;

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
    required this.tenAnh,
    required this.banKinh,
    required this.diem,
    required this.mau,
    required this.mauToi,
    required this.nay,
    required this.bam,
  });

  final String ten;

  /// Tên ở bản quốc tế.
  final String tenAnh;
  String get tenHienThi => dich(ten, tenAnh);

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
  VatPham(ten: 'Giọt Sương', tenAnh: 'Dewdrop', banKinh: 20, diem: 0, mau: 0xFF8ADCF8, mauToi: 0xFF2F95D1, nay: 0.34, bam: 0.20),
  VatPham(ten: 'Trái Trâm', tenAnh: 'Java Plum', banKinh: 25, diem: 2, mau: 0xFF7B4FA0, mauToi: 0xFF4A2670, nay: 0.30, bam: 0.30),
  VatPham(ten: 'Trái Dâu', tenAnh: 'Strawberry', banKinh: 31, diem: 4, mau: 0xFFE5484D, mauToi: 0xFF9E1F2A, nay: 0.26, bam: 0.35),
  VatPham(ten: 'Mãng Cầu', tenAnh: 'Custard Apple', banKinh: 38, diem: 8, mau: 0xFF8DBE5A, mauToi: 0xFF4F7F2E, nay: 0.22, bam: 0.45),
  VatPham(ten: 'Lúa Núi Cấm', tenAnh: 'Golden Rice', banKinh: 46, diem: 16, mau: 0xFFE8B93A, mauToi: 0xFF9A6A12, nay: 0.14, bam: 0.50),
  VatPham(ten: 'Rượu Cà Na', tenAnh: 'Pickled Olives', banKinh: 55, diem: 32, mau: 0xFFB5B845, mauToi: 0xFF6B6F1E, nay: 0.20, bam: 0.35),
  VatPham(ten: 'Măng Chua', tenAnh: 'Pickled Bamboo', banKinh: 65, diem: 64, mau: 0xFFE9B85C, mauToi: 0xFF9A6A2A, nay: 0.16, bam: 0.40),
  VatPham(ten: 'Hồ Thanh Long', tenAnh: 'Cable Car Lake', banKinh: 76, diem: 128, mau: 0xFF3FA7AE, mauToi: 0xFF1F6574, nay: 0.12, bam: 0.40),
  VatPham(ten: 'Hồ Thủy Liêm', tenAnh: 'Koi Lake', banKinh: 88, diem: 256, mau: 0xFF4A9BE6, mauToi: 0xFF2450A8, nay: 0.10, bam: 0.40),
  VatPham(ten: 'Đỉnh Núi Cấm', tenAnh: 'The Peak', banKinh: 100, diem: 512, mau: 0xFF4FA35C, mauToi: 0xFF2F77B5, nay: 0.08, bam: 0.50),
];

const int soCap = 10;

/// Điểm thưởng khi hai vật cấp cuối chạm nhau (cả hai biến mất).
const int diemHaiCapCuoi = 1024;

/// Trọng số thả cho cấp 1..4.
const List<int> trongSoTha = [40, 30, 20, 10];
