/// Vật lý hình tròn bước cố định - Dart thuần, tất định theo thứ tự xử lý.
library;

import 'dart:math' as math;

import 'vat_pham.dart';

/// Bước mô phỏng cố định (giây).
const double buocMoPhong = 1 / 120;

const double _trongLuc = 1900;
const double _vanTocToiDa = 1500;
const int _soLanLap = 6;
const double _hoiPhuc = 0.18;
const double _maSat = 0.25;
const double _lucCanDai = 0.35;

class Bi {
  Bi({
    required this.id,
    required this.cap,
    required this.x,
    required this.y,
    this.vx = 0,
    this.vy = 0,
    this.vanNang = false,
    this.anHan = 0,
  }) : banKinh = dsVatPham[cap].banKinh;

  final int id;
  final int cap;
  final double banKinh;
  double x, y, vx, vy;

  /// Vật vạn năng: hợp nhất được với mọi vật chạm vào (trừ cấp cuối).
  final bool vanNang;

  /// Thời gian còn lại (giây) trước khi tính vào vạch nguy hiểm.
  double anHan;

  /// Tuổi (giây mô phỏng) - dùng cho hoạt ảnh xuất hiện.
  double tuoi = 0;

  double get khoiLuong => banKinh * banKinh;
}

/// Cặp hợp nhất do bước mô phỏng phát hiện.
class CapGop {
  const CapGop(this.a, this.b);
  final Bi a, b;
}

class ThePhysics {
  ThePhysics();

  final List<Bi> danhSach = [];
  final List<CapGop> hangDoiGop = [];

  bool _coTheGop(Bi a, Bi b) {
    if (a.vanNang && b.vanNang) return false;
    if (a.vanNang) return b.cap < soCap - 1;
    if (b.vanNang) return a.cap < soCap - 1;
    return a.cap == b.cap;
  }

  /// Một bước cố định. Hợp nhất KHÔNG xử lý ở đây - chỉ xếp vào [hangDoiGop] để tầng trên xử lý sau bước.
  void buoc() {
    const dt = buocMoPhong;
    for (final b in danhSach) {
      b.vy += _trongLuc * dt;
      final damp = 1 - 0.15 * dt;
      b.vx *= damp;
      b.vy *= damp;
      final v = math.sqrt(b.vx * b.vx + b.vy * b.vy);
      if (v > _vanTocToiDa) {
        final k = _vanTocToiDa / v;
        b.vx *= k;
        b.vy *= k;
      }
      b.x += b.vx * dt;
      b.y += b.vy * dt;
      b.tuoi += dt;
      if (b.anHan > 0) b.anHan = math.max(0, b.anHan - dt);
    }
    hangDoiGop.clear();
    for (var lap = 0; lap < _soLanLap; lap++) {
      for (var i = 0; i < danhSach.length; i++) {
        for (var j = i + 1; j < danhSach.length; j++) {
          _giaiQuyet(danhSach[i], danhSach[j], lap == 0);
        }
      }
      for (final b in danhSach) {
        _tuong(b);
      }
    }
    // Dập rung lắc ở vận tốc rất nhỏ để chồng vật nằm yên (không làm kẹt vật đang lăn xuống dốc).
    for (final b in danhSach) {
      if (b.vx * b.vx + b.vy * b.vy < 900) {
        b.vx *= 0.94;
        b.vy *= 0.94;
      }
    }
  }

  void _giaiQuyet(Bi a, Bi b, bool ghiGop) {
    final dx = b.x - a.x, dy = b.y - a.y;
    final tong = a.banKinh + b.banKinh;
    final d2 = dx * dx + dy * dy;
    if (d2 >= tong * tong) {
      return;
    }
    var d = math.sqrt(d2);
    double nx, ny;
    if (d < 1e-6) {
      nx = 0;
      ny = -1;
      d = 0;
    } else {
      nx = dx / d;
      ny = dy / d;
    }
    if (ghiGop && _coTheGop(a, b)) {
      hangDoiGop.add(CapGop(a, b));
    }
    final ima = 1 / a.khoiLuong, imb = 1 / b.khoiLuong;
    final tongIm = ima + imb;
    final xuyen = tong - d;
    final dich = xuyen * 0.8;
    a.x -= nx * dich * ima / tongIm;
    a.y -= ny * dich * ima / tongIm;
    b.x += nx * dich * imb / tongIm;
    b.y += ny * dich * imb / tongIm;
    final rvx = b.vx - a.vx, rvy = b.vy - a.vy;
    final vn = rvx * nx + rvy * ny;
    if (vn < 0) {
      final e = vn < -120 ? _hoiPhuc : 0.0;
      final j = -(1 + e) * vn / tongIm;
      a.vx -= j * nx * ima;
      a.vy -= j * ny * ima;
      b.vx += j * nx * imb;
      b.vy += j * ny * imb;
      final tx = -ny, ty = nx;
      final vt = rvx * tx + rvy * ty;
      var jt = -vt / tongIm;
      final gioiHan = _maSat * j;
      jt = jt.clamp(-gioiHan, gioiHan);
      a.vx -= jt * tx * ima;
      a.vy -= jt * ty * ima;
      b.vx += jt * tx * imb;
      b.vy += jt * ty * imb;
    }
  }

  void _tuong(Bi b) {
    final r = b.banKinh;
    if (b.x < r) {
      b.x = r;
      if (b.vx < 0) b.vx = -b.vx * 0.1;
    } else if (b.x > beRongBang - r) {
      b.x = beRongBang - r;
      if (b.vx > 0) b.vx = -b.vx * 0.1;
    }
    if (b.y > chieuCaoBang - r) {
      b.y = chieuCaoBang - r;
      if (b.vy > 0) b.vy = b.vy > 160 ? -b.vy * 0.12 : 0;
      b.vx *= 1 - _lucCanDai * buocMoPhong * 6;
    }
    if (b.y < r) {
      b.y = r;
      if (b.vy < 0) b.vy = 0;
    }
  }
}
