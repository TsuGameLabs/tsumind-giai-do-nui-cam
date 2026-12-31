/// Ví "Hoa Núi" - tiền tệ trong game, lưu trên thiết bị (không mạng).
library;

import 'package:tsumind_game_kit/tsumind_game_kit.dart';

const int hoaBatDau = 15;
const int giaVatPham = 5;
const int hoaThuongNgay = 5;
const int hoaToiDaMoiVan = 20;
const int diemMoiHoa = 400;

/// Số lần dùng vật hỗ trợ tối đa mỗi ván.
const int gioiHanVatPhamMoiVan = 3;

/// Hoa Núi nhận cuối ván: floor(điểm / 400), tối đa 20.
int hoaCuoiVan(int diem) => (diem ~/ diemMoiHoa).clamp(0, hoaToiDaMoiVan);

String _ngayChuoi(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

class ViHoa {
  ViHoa(NoiLuu noi) : _kho = KhoLuu(noi: noi, tienTo: 'hop-nhat-hinh-tron.hoa', phienBan: 1) {
    final d = _kho.doc();
    final h = d['hoa'];
    _hoa = h is int && h >= 0 ? h : hoaBatDau;
    final n = d['ngay_thuong'];
    _ngayThuong = n is String ? n : '';
  }

  final KhoLuu _kho;
  late int _hoa;
  late String _ngayThuong;

  int get hoa => _hoa;

  /// Còn thưởng ngày chưa nhận hôm nay?
  bool thuongNgayConKhong(DateTime bayGio) => _ngayThuong != _ngayChuoi(bayGio);

  Future<void> _luu() => _kho.ghi({'hoa': _hoa, 'ngay_thuong': _ngayThuong});

  /// Nhận thưởng ngày; trả về số Hoa nhận (0 nếu đã nhận).
  Future<int> nhanThuongNgay(DateTime bayGio) async {
    if (!thuongNgayConKhong(bayGio)) return 0;
    _ngayThuong = _ngayChuoi(bayGio);
    _hoa += hoaThuongNgay;
    await _luu();
    return hoaThuongNgay;
  }

  /// Tiêu [gia] Hoa; false nếu không đủ.
  Future<bool> tieu([int gia = giaVatPham]) async {
    if (_hoa < gia) return false;
    _hoa -= gia;
    await _luu();
    return true;
  }

  Future<void> hoanLai([int gia = giaVatPham]) async {
    _hoa += gia;
    await _luu();
  }

  Future<int> thuongCuoiVan(int diem) async {
    final n = hoaCuoiVan(diem);
    if (n > 0) {
      _hoa += n;
      await _luu();
    }
    return n;
  }
}
