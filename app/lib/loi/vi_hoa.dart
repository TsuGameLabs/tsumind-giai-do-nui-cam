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
  static const kho = KhoTienDo(tienTo: 'hop-nhat-hinh-tron.hoa', phienBan: 1, ghep: ghep);

  /// Hoa vừa nhận vừa tiêu nên không lấy số lớn hơn: bản có nhiều lần đổi hơn là bản đi sau (`lan`). Bằng nhau thì lấy số lớn.
  static Map<String, Object?> ghep(Map<String, Object?> a, Map<String, Object?> b) {
    final (ha, na, la) = _kiem(a);
    final (hb, nb, lb) = _kiem(b);
    final (hoa, ngay, lan) = la != lb
        ? (la > lb ? (ha, na, la) : (hb, nb, lb))
        : (ha > hb ? ha : hb, na.compareTo(nb) > 0 ? na : nb, la);
    return {'hoa': hoa, 'ngay_thuong': ngay, 'lan': lan};
  }

  static (int, String, int) _kiem(Map<String, Object?> d) {
    final h = d['hoa'] ?? hoaBatDau, n = d['ngay_thuong'] ?? '', l = d['lan'] ?? 0;
    if (h is! int || h < 0 || h > 1000000000 || l is! int || l < 0 || l > 1000000000) throw const FormatException('ví Hoa Núi sai dạng');
    if (n is! String || n.isNotEmpty && !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(n)) throw const FormatException('ngày thưởng sai dạng');
    return (h, n, l);
  }

  ViHoa(NoiLuu noi) : _kho = KhoLuu(noi: noi, tienTo: kho.tienTo, phienBan: kho.phienBan) {
    final d = _kho.doc();
    final h = d['hoa'];
    _hoa = h is int && h >= 0 ? h : hoaBatDau;
    final n = d['ngay_thuong'];
    _ngayThuong = n is String ? n : '';
    final l = d['lan'];
    _lan = l is int && l >= 0 ? l : 0;
  }

  final KhoLuu _kho;
  late int _hoa;
  late String _ngayThuong;

  /// Số lần đổi, chỉ tăng: để biết bản nào đi sau khi ghép với bản sao lưu.
  late int _lan;

  int get hoa => _hoa;

  /// Còn thưởng ngày chưa nhận hôm nay?
  bool thuongNgayConKhong(DateTime bayGio) => _ngayThuong != _ngayChuoi(bayGio);

  Future<void> _luu() => _kho.ghi({'hoa': _hoa, 'ngay_thuong': _ngayThuong, 'lan': ++_lan});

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
