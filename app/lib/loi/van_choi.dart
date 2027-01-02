/// Luật một ván Hợp Nhất Hình Tròn - Dart thuần (không import Flutter), tất định theo hạt giống.
library;

import 'dart:math' as math;

import 'vat_ly.dart';
import 'vat_pham.dart';

/// Thời gian hồi giữa hai lần thả (giây).
const double hoiThaGiay = 0.6;

/// Vật nằm trên vạch liên tục từng này giây thì thua.
const double chiuTrenVachGiay = 2.5;

const double _anHanSauTha = 1.0;
const double _anHanSauGop = 0.5;

/// Cửa sổ xét đứng yên: nửa giây.
const int _buocXetYen = 60;

enum LoaiSuKien { gop, haiCapCuoi, tha, thua }

class SuKien {
  const SuKien(this.loai, {this.x = 0, this.y = 0, this.cap = 0, this.diem = 0});
  final LoaiSuKien loai;
  final double x, y;
  final int cap;
  final int diem;
}

/// Sao theo điểm cuối ván.
int saoTheoDiem(int diem) => diem >= 9000 ? 3 : (diem >= 5000 ? 2 : (diem >= 2000 ? 1 : 0));

class VanChoi {
  VanChoi({int? hatGiong}) : this._(hatGiong ?? DateTime.now().microsecondsSinceEpoch & 0x7fffffff);

  VanChoi._(int hatGiong)
      : _rng = math.Random(hatGiong),
        _rngLech = math.Random(hatGiong ^ 0x5a5a5a) {
    _capDangCam = _boc();
    _capKe = _boc();
  }

  final math.Random _rng;

  /// Nguồn riêng cho độ lệch lúc thả, để thứ tự vật không đổi theo hạt giống.
  final math.Random _rngLech;
  final ThePhysics _the = ThePhysics();
  double _tichLuy = 0;
  int _idKe = 1;

  late int _capDangCam;
  late int _capKe;
  bool _vanNangDangCam = false;

  double _xNham = beRongBang / 2;
  double _thoiGian = 0;
  double _hoiDen = 0;
  double _tren = 0;
  bool _ketThuc = false;
  int _demYen = 0;
  bool _yen = false;

  int diem = 0;
  int luotTha = 0;
  int soLanGop = 0;
  int capCaoNhat = 0;

  final List<SuKien> _suKien = [];

  List<Bi> get bi => _the.danhSach;
  int get capDangCam => _capDangCam;
  int get capKe => _capKe;
  bool get vanNangDangCam => _vanNangDangCam;
  double get xNham => _xNham;
  double get thoiGian => _thoiGian;

  /// Phần bước chưa mô phỏng (0..1): tầng vẽ nội suy giữa hai bước để mượt ở 60/90/120 Hz.
  double get phanBuoc => (_tichLuy / buocMoPhong).clamp(0.0, 1.0);
  bool get ketThuc => _ketThuc;

  /// Mọi vật đã nằm yên, hồi thả xong và không ai nằm trên vạch: mô phỏng thêm cũng không có gì để thấy, tầng vẽ được nghỉ.
  bool get dungYen => _yen && _hoiDen <= 0 && _tren == 0;

  /// Tầng vẽ nghỉ [giay] giây vì [dungYen]: vẫn tính vào thời gian chơi.
  void nghi(double giay) {
    if (!_ketThuc) _thoiGian += giay;
  }

  void _dong() {
    _yen = false;
    _demYen = 0;
  }

  /// Tỉ lệ thời gian nằm trên vạch (0..1) - UI dùng để cảnh báo.
  double get mucNguy => (_tren / chiuTrenVachGiay).clamp(0.0, 1.0);

  /// Tỉ lệ hồi thả (0 = vừa thả, 1 = sẵn sàng).
  double get sanSang => _hoiDen <= 0 ? 1 : (1 - _hoiDen / hoiThaGiay).clamp(0.0, 1.0);
  bool get thaDuoc => !_ketThuc && _hoiDen <= 0;

  double get banKinhDangCam => dsVatPham[_vanNangDangCam ? 0 : _capDangCam].banKinh;

  /// Lấy và xoá các sự kiện phát sinh (để UI phát âm thanh/hiệu ứng).
  List<SuKien> laySuKien() {
    final r = List<SuKien>.of(_suKien);
    _suKien.clear();
    return r;
  }

  int _boc() {
    final tong = trongSoTha.fold<int>(0, (a, b) => a + b);
    var n = _rng.nextInt(tong);
    for (var i = 0; i < trongSoTha.length; i++) {
      if (n < trongSoTha[i]) return i;
      n -= trongSoTha[i];
    }
    return 0;
  }

  /// Đặt vị trí ngắm; luôn kẹp trong lòng bảng theo bán kính vật đang cầm.
  void ngam(double x) {
    final r = banKinhDangCam;
    _xNham = x.clamp(r, beRongBang - r).toDouble();
  }

  /// Thả vật đang cầm. Trả về false nếu đang hồi hoặc đã kết thúc.
  bool tha() {
    if (!thaDuoc) return false;
    final van = _vanNangDangCam;
    final cap = van ? 0 : _capDangCam;
    final b = Bi(id: _idKe++, cap: cap, x: _xNham, y: yThaVat, vanNang: van, anHan: _anHanSauTha);
    b.vy = 120;
    _lechKhiTha(b);
    _the.danhSach.add(b);
    _dong();
    luotTha++;
    _hoiDen = hoiThaGiay;
    if (van) {
      _vanNangDangCam = false;
    } else {
      _capDangCam = _capKe;
      _capKe = _boc();
    }
    ngam(_xNham);
    _suKien.add(SuKien(LoaiSuKien.tha, x: b.x, y: b.y, cap: cap));
    return true;
  }

  /// Tay thả không bao giờ thẳng tuyệt đối: vật lệch vài đơn vị và xoay nhẹ. Thiếu bước này, các vật thả cùng một chỗ chạm nhau
  /// đúng đỉnh, không có lực ngang nên đứng thành cột thay vì lăn xuống. Hai lần thả liền nhau lệch hai mức khác nhau và đổi phía.
  void _lechKhiTha(Bi b) {
    final chan = luotTha.isEven;
    var lech = (chan ? 1 : 3) + _rngLech.nextDouble();
    if (!chan) lech = -lech;
    // Sát thành thì lệch vào trong lòng bảng.
    if (b.x + lech < b.banKinh || b.x + lech > beRongBang - b.banKinh) lech = -lech;
    b.x += lech;
    b.xTruoc = b.x;
    b.vGoc = lech.sign * (1 + 2 * _rngLech.nextDouble());
  }

  /// Tiến mô phỏng theo thời gian thật (giây); chia thành các bước cố định.
  void tien(double dtThuc) {
    if (_ketThuc) return;
    _tichLuy += math.min(dtThuc, 0.05);
    // Tối đa 3 bước/khung: máy chậm thì trò chơi chậm đi một chút, KHÔNG xoáy ốc (nhiều bước -> khung lâu hơn -> nhiều bước hơn).
    var soBuoc = 0;
    while (_tichLuy >= buocMoPhong && !_ketThuc && soBuoc < 3) {
      _tichLuy -= buocMoPhong;
      _motBuoc();
      soBuoc++;
    }
    if (_tichLuy >= buocMoPhong) _tichLuy = 0;
  }

  void _motBuoc() {
    _thoiGian += buocMoPhong;
    if (_hoiDen > 0) _hoiDen = math.max(0, _hoiDen - buocMoPhong);
    _the.buoc();
    _xuLyGop();
    _kiemTraVach();
    if (++_demYen >= _buocXetYen) {
      _demYen = 0;
      _yen = true;
      // Phải đi hết danh sách để vật nào cũng có mốc mới.
      for (final b in _the.danhSach) {
        if (!b.yenTuMoc()) _yen = false;
      }
    }
  }

  void _xuLyGop() {
    if (_the.hangDoiGop.isEmpty) return;
    final dangXuLy = <int>{};
    final hangDoi = List<CapGop>.of(_the.hangDoiGop);
    for (final c in hangDoi) {
      if (dangXuLy.contains(c.a.id) || dangXuLy.contains(c.b.id)) continue;
      dangXuLy.add(c.a.id);
      dangXuLy.add(c.b.id);
      _gop(c.a, c.b);
    }
  }

  void _gop(Bi a, Bi b) {
    _the.danhSach.remove(a);
    _the.danhSach.remove(b);
    _dong();
    soLanGop++;
    if (!a.vanNang && !b.vanNang && a.cap == soCap - 1) {
      diem += diemHaiCapCuoi;
      _suKien.add(SuKien(LoaiSuKien.haiCapCuoi, x: (a.x + b.x) / 2, y: (a.y + b.y) / 2, cap: a.cap, diem: diemHaiCapCuoi));
      return;
    }
    final goc = a.vanNang ? b : (b.vanNang ? a : null);
    final capMoi = (goc?.cap ?? a.cap) + 1;
    final double x, y, vx, vy, goc0, vGoc;
    if (goc != null) {
      x = goc.x;
      y = goc.y;
      vx = goc.vx;
      vy = goc.vy;
      goc0 = goc.goc;
      vGoc = goc.vGoc;
    } else {
      final ma = a.khoiLuong, mb = b.khoiLuong, t = ma + mb;
      x = (a.x * ma + b.x * mb) / t;
      y = (a.y * ma + b.y * mb) / t;
      vx = (a.vx * ma + b.vx * mb) / t;
      vy = (a.vy * ma + b.vy * mb) / t;
      goc0 = a.y > b.y ? a.goc : b.goc;
      vGoc = (a.vGoc * ma + b.vGoc * mb) / t;
    }
    // Vật mới bắt đầu bằng cỡ vật cũ rồi lớn dần, nên chỉ cần kẹp theo cỡ hiện tại; khung sẽ đẩy nó vào khi lớn lên.
    final r = (goc ?? a).banKinh;
    final moi = Bi(
      id: _idKe++,
      cap: capMoi,
      x: x.clamp(r, beRongBang - r).toDouble(),
      y: y.clamp(r, chieuCaoBang - r).toDouble(),
      vx: vx,
      vy: vy,
      goc: goc0,
      vGoc: vGoc,
      tuBanKinh: r,
      anHan: _anHanSauGop,
    );
    _the.danhSach.add(moi);
    final d = dsVatPham[capMoi].diem;
    diem += d;
    if (capMoi > capCaoNhat) capCaoNhat = capMoi;
    _suKien.add(SuKien(LoaiSuKien.gop, x: moi.x, y: moi.y, cap: capMoi, diem: d));
  }

  void _kiemTraVach() {
    var co = false;
    for (final b in _the.danhSach) {
      if (b.anHan <= 0 && b.y - b.banKinh < yVachNguyHiem) {
        co = true;
        break;
      }
    }
    if (co) {
      _tren += buocMoPhong;
      if (_tren >= chiuTrenVachGiay) {
        _ketThuc = true;
        _suKien.add(SuKien(LoaiSuKien.thua, cap: capCaoNhat));
      }
    } else {
      _tren = 0;
    }
  }

  // ---- Vật phẩm hỗ trợ (giá trừ ở tầng ví; ở đây chỉ áp tác dụng) ----

  /// Nước Suối Núi Cấm: vật kế tiếp thả xuống là vạn năng.
  bool datVanNang() {
    if (_ketThuc || _vanNangDangCam) return false;
    _vanNangDangCam = true;
    ngam(_xNham);
    return true;
  }

  /// Gió Bảy Núi: đổi vật đang cầm sang vật khác (khác cấp hiện tại nếu được).
  bool doiVat() {
    if (_ketThuc || _vanNangDangCam) return false;
    final cu = _capDangCam;
    var moi = _boc();
    for (var i = 0; i < 8 && moi == cu; i++) {
      moi = _boc();
    }
    _capDangCam = moi;
    ngam(_xNham);
    return true;
  }

  /// Gậy Tre: xoá một vật trên bảng.
  bool xoaBi(int id) {
    if (_ketThuc) return false;
    final i = _the.danhSach.indexWhere((b) => b.id == id);
    if (i < 0) return false;
    _the.danhSach.removeAt(i);
    _dong();
    return true;
  }

  /// Tìm vật tại toạ độ logic (cho Gậy Tre); null nếu không có.
  Bi? timTai(double x, double y) {
    Bi? tot;
    var gan = double.infinity;
    for (final b in _the.danhSach) {
      final dx = b.x - x, dy = b.y - y;
      final d = math.sqrt(dx * dx + dy * dy);
      if (d <= b.banKinh && d < gan) {
        gan = d;
        tot = b;
      }
    }
    return tot;
  }
}
