/// Bộ sưu tập: cấp cao nhất đã tạo ra, lưu trên thiết bị (không mạng).
library;

import 'package:tsumind_game_kit/tsumind_game_kit.dart';

/// Giới thiệu ngắn từng cấp (khớp thứ tự `dsVatPham`).
const List<String> gioiThieuCap = banQuocTe ? _gioiThieuAnh : _gioiThieuViet;

const _gioiThieuViet = [
  'Giọt sương đọng trên lá buổi sớm ở sườn núi.',
  'Trái trâm tím, vị chua chát đặc trưng vùng núi.',
  'Trái dâu đỏ mọng, mùa nào cũng làm người ta thèm.',
  'Mãng cầu xanh thơm, đặc sản vùng Bảy Núi.',
  'Lúa chín vàng trên những thửa ruộng dưới chân núi.',
  'Cà na muối ngâm, vị chua giòn quen thuộc của An Giang.',
  'Măng chua của người miền núi, món ăn kèm cơm nóng.',
  'Hồ Thanh Long lặng gió, cáp treo lướt qua sườn đồi.',
  'Hồ Thủy Liêm trong xanh, cá koi bơi lội.',
  'Đỉnh Núi Cấm, nơi mây trắng ôm lấy rừng xanh.',
];

const _gioiThieuAnh = [
  'Morning dew resting on a leaf high on the mountainside.',
  'A dark purple wild plum, tart enough to make you blink.',
  'Ripe, red and hard to resist in any season.',
  'Sweet and fragrant, a favourite of the Seven Mountains in southern Vietnam.',
  'Rice turning gold in the fields at the foot of the mountain.',
  'Green olives in brine, sour and crunchy, a snack from the Mekong Delta.',
  'Tangy bamboo shoots, a mountain side dish for a bowl of hot rice.',
  'A still lake where cable cars glide past the hills.',
  'Clear water, a waterfall and koi drifting below.',
  'The summit, where white clouds wrap around the green forest.',
];

class BoSuuTap {
  static const kho = KhoTienDo(tienTo: 'hop-nhat-hinh-tron.suu-tap', phienBan: 1, ghep: ghep);

  static Map<String, Object?> ghep(Map<String, Object?> a, Map<String, Object?> b) {
    int cap(Map<String, Object?> d) => switch (d['cap_cao_nhat']) {
      null => -1,
      final int c when c >= -1 && c < gioiThieuCap.length => c,
      _ => throw const FormatException('bộ sưu tập sai dạng'),
    };
    return {'cap_cao_nhat': cap(a) > cap(b) ? cap(a) : cap(b)};
  }

  BoSuuTap(NoiLuu noi) : _kho = KhoLuu(noi: noi, tienTo: kho.tienTo, phienBan: kho.phienBan) {
    final c = _kho.doc()['cap_cao_nhat'];
    _cap = c is int && c >= 0 && c < gioiThieuCap.length ? c : -1;
  }

  final KhoLuu _kho;
  late int _cap;

  /// Cấp cao nhất đã tạo ra (-1 nếu chưa có).
  int get capCaoNhat => _cap;

  bool daMo(int cap) => cap <= _cap;

  /// Ghi nhận cấp vừa tạo; true nếu là cấp mới.
  Future<bool> ghiNhan(int cap) async {
    if (cap <= _cap || cap >= gioiThieuCap.length) return false;
    _cap = cap;
    await _kho.ghi({'cap_cao_nhat': _cap});
    return true;
  }
}
