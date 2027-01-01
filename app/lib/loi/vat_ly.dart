/// Vật lý hình tròn bước cố định - Dart thuần, tất định theo thứ tự xử lý.
///
/// Mỗi vật là một đĩa đặc: có góc xoay, vận tốc góc và mô-men quán tính ½mr². Va chạm giải bằng xung lực: nảy theo chất liệu,
/// ma sát Coulomb tại điểm chạm (sinh ra chuyển động lăn) và cản lăn. Lòng khung có hai góc đáy bo tròn nên vật rơi sát thành
/// trượt theo góc bo rồi lăn ngược vào trong.
library;

import 'dart:math' as math;

import 'vat_pham.dart';

/// Bước mô phỏng cố định (giây).
const double buocMoPhong = 1 / 120;

const double _trongLuc = 1900;
const double _vanTocToiDa = 1500;
const int _soLanLap = 6;

/// Va chạm chậm hơn mức này (đơn vị/giây) thì không nảy, để chồng vật nằm yên.
const double _nguongNay = 120;

/// Độ bám của thành và đáy khung tre.
const double _bamKhung = 0.45;

/// Hệ số cản lăn: vật lăn chậm dần rồi dừng thay vì trôi mãi.
const double _canLan = 0.10;

/// Thời gian vật mới hợp nhất lớn dần tới đủ cỡ (giây); vật xung quanh bị đẩy ra từ từ, không giật.
const double _giayLon = 0.12;

/// Vật dời chỗ chậm hơn mức này (đơn vị/giây) coi như đứng yên: mép xoay chậm hơn [_xoayTaiCho] thì dừng xoay hẳn.
/// Thiếu bước này, phần dư của bộ giải va chạm làm vật bị kẹp giữa chồng tự xoay mãi tại chỗ.
const double _dungYen = 1;
const double _xoayTaiCho = 16;

/// Dời ít hơn mức này (đơn vị, khoảng 1 điểm ảnh) trong cả cửa sổ xét thì mắt không thấy.
const double _lechYen = 0.5;

/// Quãng dời lớn nhất trong MỘT bước (đơn vị) để coi là yên: vật lăn lên rồi lăn về đúng chỗ cũ trong cửa sổ xét vẫn đang có đà.
const double _lechBuocYen = 0.05;

class Bi {
  Bi({
    required this.id,
    required this.cap,
    required this.x,
    required this.y,
    this.vx = 0,
    this.vy = 0,
    this.goc = 0,
    this.vGoc = 0,
    this.vanNang = false,
    this.anHan = 0,
    double? tuBanKinh,
  })  : banKinhDu = dsVatPham[cap].banKinh,
        banKinh = tuBanKinh ?? dsVatPham[cap].banKinh,
        nay = dsVatPham[cap].nay,
        bam = dsVatPham[cap].bam,
        nghichKhoi = 1 / (dsVatPham[cap].banKinh * dsVatPham[cap].banKinh) {
    tocLon = (banKinhDu - banKinh) / _giayLon;
    luuViTriTruoc();
  }

  final int id;
  final int cap;

  /// Bán kính khi đã lớn đủ; [banKinh] là bán kính hiện tại.
  final double banKinhDu;
  double banKinh;

  /// Tốc độ lớn của bán kính (đơn vị/giây), 0 khi đã đủ cỡ.
  late double tocLon;

  /// Độ nảy (0..1) và độ bám (hệ số ma sát) theo chất liệu của cấp.
  final double nay, bam;

  double x, y, vx, vy;

  /// Góc xoay (radian, chiều kim đồng hồ trên màn hình) và vận tốc góc.
  double goc, vGoc;

  /// Trạng thái ở đầu bước gần nhất: tầng vẽ nội suy để mượt ở mọi tần số màn hình.
  double xTruoc = 0, yTruoc = 0, gocTruoc = 0;

  /// Mốc đầu cửa sổ xét đứng yên; NaN (vật mới) thì chưa bao giờ coi là yên.
  double _xMoc = double.nan, _yMoc = double.nan, _gocMoc = double.nan;

  /// Từ mốc trước tới nay có gần như không dời, không xoay, không lớn không; đồng thời đặt mốc mới.
  bool yenTuMoc() {
    final yen = tocLon == 0 && anHan <= 0 &&
        (x - _xMoc).abs() < _lechYen && (y - _yMoc).abs() < _lechYen && (goc - _gocMoc).abs() * banKinh < _lechYen &&
        (x - xTruoc).abs() < _lechBuocYen && (y - yTruoc).abs() < _lechBuocYen;
    _xMoc = x;
    _yMoc = y;
    _gocMoc = goc;
    return yen;
  }

  /// Vật vạn năng: hợp nhất được với mọi vật chạm vào (trừ cấp cuối).
  final bool vanNang;

  /// Thời gian còn lại (giây) trước khi tính vào vạch nguy hiểm.
  double anHan;

  /// Nghịch đảo khối lượng (khối lượng tỉ lệ diện tích).
  final double nghichKhoi;

  double get khoiLuong => banKinhDu * banKinhDu;

  void luuViTriTruoc() {
    xTruoc = x;
    yTruoc = y;
    gocTruoc = goc;
  }
}

/// Cặp hợp nhất do bước mô phỏng phát hiện.
class CapGop {
  const CapGop(this.a, this.b);
  final Bi a, b;
}

/// Tung độ thấp nhất mà tâm vật bán kính [r] tới được ở hoành độ [x] (đáy phẳng hoặc góc bo).
double yDayKhung(double x, double r) {
  final trong = boGocDay - r;
  if (trong <= 0) return chieuCaoBang - r;
  final lech = x < boGocDay ? boGocDay - x : (x > beRongBang - boGocDay ? x - (beRongBang - boGocDay) : 0.0);
  if (lech <= 0) return chieuCaoBang - r;
  return chieuCaoBang - boGocDay + math.sqrt(math.max(0, trong * trong - lech * lech));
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
    const canKhi = 1 - 0.15 * dt;
    for (final b in danhSach) {
      b.luuViTriTruoc();
      b.vy += _trongLuc * dt;
      b.vx *= canKhi;
      b.vy *= canKhi;
      b.vGoc *= canKhi;
      final v2 = b.vx * b.vx + b.vy * b.vy;
      if (v2 > _vanTocToiDa * _vanTocToiDa) {
        final k = _vanTocToiDa / math.sqrt(v2);
        b.vx *= k;
        b.vy *= k;
      }
      b.x += b.vx * dt;
      b.y += b.vy * dt;
      if (b.tocLon > 0) {
        b.banKinh += b.tocLon * dt;
        if (b.banKinh >= b.banKinhDu) {
          b.banKinh = b.banKinhDu;
          b.tocLon = 0;
        }
      }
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
        _khung(b);
      }
    }
    for (final b in danhSach) {
      // Dập rung lắc ở vận tốc rất nhỏ để chồng vật nằm yên (không làm kẹt vật đang lăn xuống dốc).
      if (b.vx * b.vx + b.vy * b.vy < 900) {
        b.vx *= 0.94;
        b.vy *= 0.94;
        b.vGoc *= 0.94;
      }
      final dx = b.x - b.xTruoc, dy = b.y - b.yTruoc;
      if (dx * dx + dy * dy < (_dungYen * dt) * (_dungYen * dt) && b.vGoc.abs() * b.banKinh < _xoayTaiCho) b.vGoc = 0;
      b.goc += b.vGoc * dt;
    }
  }

  void _giaiQuyet(Bi a, Bi b, bool ghiGop) {
    final dx = b.x - a.x, dy = b.y - a.y;
    final ra = a.banKinh, rb = b.banKinh;
    final tong = ra + rb;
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
    final ima = a.nghichKhoi, imb = b.nghichKhoi;
    final tongIm = ima + imb;
    final dich = (tong - d) * 0.8 / tongIm;
    a.x -= nx * dich * ima;
    a.y -= ny * dich * ima;
    b.x += nx * dich * imb;
    b.y += ny * dich * imb;
    final rvx = b.vx - a.vx, rvy = b.vy - a.vy;
    // Mặt vật đang lớn cũng đang tiến ra ngoài, nên cộng tốc độ lớn vào vận tốc tiếp cận.
    final vn = rvx * nx + rvy * ny - a.tocLon - b.tocLon;
    if (vn >= 0) return;
    final e = vn < -_nguongNay ? math.max(a.nay, b.nay) : 0.0;
    final j = -(1 + e) * vn / tongIm;
    a.vx -= j * nx * ima;
    a.vy -= j * ny * ima;
    b.vx += j * nx * imb;
    b.vy += j * ny * imb;
    // Ma sát tại điểm chạm: kể cả tốc độ bề mặt do xoay. Đĩa đặc nên khối lượng hiệu dụng theo tiếp tuyến là 1/(3·tổng nghịch khối).
    final tx = -ny, ty = nx;
    final vt = rvx * tx + rvy * ty - a.vGoc * ra - b.vGoc * rb;
    final gioiHan = math.sqrt(a.bam * b.bam) * j;
    final jt = (-vt / (3 * tongIm)).clamp(-gioiHan, gioiHan);
    a.vx -= jt * tx * ima;
    a.vy -= jt * ty * ima;
    b.vx += jt * tx * imb;
    b.vy += jt * ty * imb;
    a.vGoc -= 2 * jt * ima / ra;
    b.vGoc -= 2 * jt * imb / rb;
    // Cản lăn: mô-men ngược chiều xoay tương đối, tỉ lệ lực ép.
    final ia = 2 * ima / (ra * ra), ib = 2 * imb / (rb * rb);
    final ganLan = _canLan * j * math.min(ra, rb);
    final jl = ((a.vGoc - b.vGoc) / (ia + ib)).clamp(-ganLan, ganLan);
    a.vGoc -= jl * ia;
    b.vGoc += jl * ib;
  }

  /// Giữ vật trong lòng khung: hai thành, đáy, hai góc đáy bo tròn và mép trên.
  void _khung(Bi b) {
    final r = b.banKinh;
    final trong = boGocDay - r;
    if (trong > 0 && b.y > chieuCaoBang - boGocDay && (b.x < boGocDay || b.x > beRongBang - boGocDay)) {
      final cx = b.x < boGocDay ? boGocDay : beRongBang - boGocDay;
      const cy = chieuCaoBang - boGocDay;
      final dx = cx - b.x, dy = cy - b.y;
      final d = math.sqrt(dx * dx + dy * dy);
      if (d > trong) _vaKhung(b, dx / d, dy / d, d - trong);
      return;
    }
    if (b.x < r) {
      _vaKhung(b, 1, 0, r - b.x);
    } else if (b.x > beRongBang - r) {
      _vaKhung(b, -1, 0, b.x - (beRongBang - r));
    }
    if (b.y > chieuCaoBang - r) _vaKhung(b, 0, -1, b.y - (chieuCaoBang - r));
    if (b.y < r) {
      b.y = r;
      if (b.vy < 0) b.vy = 0;
    }
  }

  /// Va chạm với khung đứng yên; (nx, ny) là pháp tuyến hướng vào lòng khung. Xung lực tính trên một đơn vị khối lượng.
  void _vaKhung(Bi b, double nx, double ny, double xuyen) {
    b.x += nx * xuyen;
    b.y += ny * xuyen;
    final vn = b.vx * nx + b.vy * ny;
    if (vn >= 0) return;
    final r = b.banKinh;
    final j = -(1 + (vn < -_nguongNay ? b.nay : 0.0)) * vn;
    b.vx += j * nx;
    b.vy += j * ny;
    final tx = -ny, ty = nx;
    final vt = b.vx * tx + b.vy * ty - b.vGoc * r;
    final gioiHan = math.sqrt(b.bam * _bamKhung) * j;
    final jt = (-vt / 3).clamp(-gioiHan, gioiHan);
    b.vx += jt * tx;
    b.vy += jt * ty;
    b.vGoc -= 2 * jt / r;
    final ganLan = 2 * _canLan * j / r;
    b.vGoc -= b.vGoc.clamp(-ganLan, ganLan);
  }
}
