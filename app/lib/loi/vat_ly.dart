/// Vật lý hình tròn bước cố định - Dart thuần, tất định theo thứ tự xử lý.
///
/// Mỗi vật lăn như một quả cầu đặc: có góc xoay, vận tốc góc và mô-men quán tính ⅖mr², khối lượng theo diện tích mặt tròn. Va chạm
/// giải bằng xung lực tại đúng góc lúc vừa chạm: nảy theo chất liệu, ma sát Coulomb tại điểm chạm (sinh ra chuyển động lăn), và cản
/// lăn khi vật đã tì lên nhau. Lòng khung là hình chữ nhật góc vuông.
library;

import 'dart:math' as math;

import 'vat_pham.dart';

/// Bước mô phỏng cố định (giây).
const double buocMoPhong = 1 / 120;

const double _trongLuc = 1900;
const double _vanTocToiDa = 1500;

/// Va chạm chậm hơn mức này (đơn vị/giây) thì không nảy, để chồng vật nằm yên.
const double _nguongNay = 120;

/// Độ bám của thành và đáy khung tre.
const double _bamKhung = 0.45;

/// Hệ số cản lăn: vật lăn chậm dần rồi dừng thay vì trôi mãi. Chỉ tính khi hai vật tì lên nhau, không tính lúc va mạnh.
const double _canLan = 0.05;

/// Hệ số nhân độ nảy chất liệu và độ bám giữa hai vật. Lúc va mạnh bề mặt trượt lên nhau nên độ bám chỉ còn [_bamLucVa] phần.
const double _heSoNay = 1.3, _heSoBam = 0.6, _bamLucVa = 0.5;

/// Quán tính quay của quả cầu đặc là 2/5·mr²: nghịch đảo là 2,5, khối lượng hiệu dụng theo tiếp tuyến là 1/3,5.
const double _nghichQuanTinh = 2.5, _tiepTuyen = 3.5;

/// Vật chậm hơn mức này (đơn vị/giây) thì bị dập dần để chồng vật nằm yên.
const double _vanTocDap = 8;

/// Số vòng giải va chạm mỗi bước.
const int _soLanLap = 8;

/// Giữ nguyên chỗ liền ngần này bước thì mới dừng xoay: vật vừa bắt đầu lăn trên dốc thoải còn kịp tích đà.
const int _soBuocGiu = 12;

/// Thời gian vật mới hợp nhất lớn dần tới đủ cỡ (giây); vật xung quanh bị đẩy ra từ từ, không giật.
const double _giayLon = 0.12;

/// Vật dời chỗ chậm hơn mức này (đơn vị/giây) coi như đứng yên: mép xoay chậm hơn [_xoayTaiCho] thì dừng xoay hẳn.
/// Thiếu bước này, phần dư của bộ giải va chạm làm vật bị kẹp giữa chồng tự xoay mãi tại chỗ.
const double _dungYen = 1;
const double _xoayTaiCho = 16;

/// Quãng dời trong một bước (đơn vị) dưới mức này thì giữ nguyên chỗ, như ma sát nghỉ: chồng vật không trôi, không rung vì phần dư
/// của bộ giải va chạm. Đà vẫn giữ, nên vật trên dốc đủ nghiêng (khoảng 8 độ) tích đà rồi lăn xuống như thường.
const double _giuCho = 0.07;

/// Khe hở (đơn vị) vẫn coi là gần: hầu như luôn lớn hơn quãng các vòng giải đẩy vật trong một bước. Cặp hiếm hoi bị sót
/// sẽ được thấy ở bước sau, vì danh sách dựng lại mỗi bước.
const double _leGan = 12;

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

  /// Số bước liền đã giữ nguyên chỗ.
  int _buocDaGiu = 0;

  /// Vật vạn năng: hợp nhất được với mọi vật chạm vào (trừ cấp cuối).
  final bool vanNang;

  /// Thời gian còn lại (giây) trước khi tính vào vạch nguy hiểm.
  double anHan;

  /// Nghịch đảo khối lượng (khối lượng tỉ lệ diện tích).
  final double nghichKhoi;

  double get khoiLuong => 1 / nghichKhoi;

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

/// Tung độ thấp nhất mà tâm vật bán kính [r] tới được. Lòng khung là hình chữ nhật góc vuông nên không phụ thuộc hoành độ.
double yDayKhung(double r) => chieuCaoBang - r;

class ThePhysics {
  ThePhysics();

  final List<Bi> danhSach = [];
  final List<CapGop> hangDoiGop = [];

  /// Cặp gần nhau của bước hiện tại, xếp liền từng đôi; dùng lại giữa các bước để không cấp phát.
  final List<Bi> _capGan = [];
  int _soCapGan = 0;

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
    _timCapGan();
    for (var lap = 0; lap < _soLanLap; lap++) {
      for (var i = 0; i < _soCapGan; i += 2) {
        _giaiQuyet(_capGan[i], _capGan[i + 1], lap == 0);
      }
      for (final b in danhSach) {
        _khung(b);
      }
    }
    for (final b in danhSach) {
      // Dập rung lắc ở vận tốc rất nhỏ để chồng vật nằm yên (không làm kẹt vật đang lăn xuống dốc).
      if (b.vx * b.vx + b.vy * b.vy < _vanTocDap * _vanTocDap) {
        b.vx *= 0.94;
        b.vy *= 0.94;
        b.vGoc *= 0.94;
      }
      final dx = b.x - b.xTruoc, dy = b.y - b.yTruoc;
      if (b.tocLon == 0 && dx * dx + dy * dy < _giuCho * _giuCho) {
        b.x = b.xTruoc;
        b.y = b.yTruoc;
        if (++b._buocDaGiu >= _soBuocGiu) b.vGoc = 0;
        continue;
      }
      b._buocDaGiu = 0;
      if (dx * dx + dy * dy < (_dungYen * dt) * (_dungYen * dt) && b.vGoc.abs() * b.banKinh < _xoayTaiCho) b.vGoc = 0;
      b.goc += b.vGoc * dt;
    }
  }

  /// Gom các cặp đủ gần để chạm nhau trong bước này, giữ nguyên thứ tự duyệt: các vòng giải sau không phải duyệt lại mọi cặp.
  void _timCapGan() {
    _soCapGan = 0;
    final n = danhSach.length;
    for (var i = 0; i < n; i++) {
      final a = danhSach[i];
      final ax = a.x, ay = a.y, ra = a.banKinh + _leGan;
      for (var j = i + 1; j < n; j++) {
        final b = danhSach[j];
        final dx = b.x - ax, dy = b.y - ay, tong = ra + b.banKinh;
        if (dx * dx + dy * dy >= tong * tong) continue;
        if (_soCapGan == _capGan.length) {
          _capGan..add(a)..add(b);
        } else {
          _capGan[_soCapGan] = a;
          _capGan[_soCapGan + 1] = b;
        }
        _soCapGan += 2;
      }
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
    var vn = rvx * nx + rvy * ny - a.tocLon - b.tocLon;
    if (vn >= 0) return;
    final dap = vn < -_nguongNay;
    if (dap) {
      // Vật rơi nhanh đã lấn vào nhau tới 12 đơn vị khi bước này thấy va chạm: lùi về đúng lúc vừa chạm để lấy góc va chạm thật.
      final v2 = rvx * rvx + rvy * rvy, dv = dx * rvx + dy * rvy;
      final t = (dv + math.sqrt(math.max(0, dv * dv + v2 * (tong * tong - d2)))) / v2;
      if (t > 0 && t <= buocMoPhong * 1.5) {
        nx = (dx - rvx * t) / tong;
        ny = (dy - rvy * t) / tong;
        vn = rvx * nx + rvy * ny - a.tocLon - b.tocLon;
        if (vn >= 0) return;
      }
    }
    final e = dap ? _heSoNay * math.max(a.nay, b.nay) : 0.0;
    final j = -(1 + e) * vn / tongIm;
    a.vx -= j * nx * ima;
    a.vy -= j * ny * ima;
    b.vx += j * nx * imb;
    b.vy += j * ny * imb;
    // Ma sát tại điểm chạm: kể cả tốc độ bề mặt do xoay. Khối lượng hiệu dụng theo tiếp tuyến là 1/(3,5·tổng nghịch khối).
    final tx = -ny, ty = nx;
    final vt = rvx * tx + rvy * ty - a.vGoc * ra - b.vGoc * rb;
    final gioiHan = (dap ? _bamLucVa : 1) * _heSoBam * math.sqrt(a.bam * b.bam) * j;
    final jt = (-vt / (_tiepTuyen * tongIm)).clamp(-gioiHan, gioiHan);
    a.vx -= jt * tx * ima;
    a.vy -= jt * ty * ima;
    b.vx += jt * tx * imb;
    b.vy += jt * ty * imb;
    a.vGoc -= _nghichQuanTinh * jt * ima / ra;
    b.vGoc -= _nghichQuanTinh * jt * imb / rb;
    if (dap) return;
    // Cản lăn: mô-men ngược chiều xoay tương đối, tỉ lệ lực ép.
    final ia = _nghichQuanTinh * ima / (ra * ra), ib = _nghichQuanTinh * imb / (rb * rb);
    final ganLan = _canLan * j * math.min(ra, rb);
    final jl = ((a.vGoc - b.vGoc) / (ia + ib)).clamp(-ganLan, ganLan);
    a.vGoc -= jl * ia;
    b.vGoc += jl * ib;
  }

  /// Giữ vật trong lòng khung: hai thành, đáy và mép trên.
  void _khung(Bi b) {
    final r = b.banKinh;
    if (b.x < r) {
      _vaKhung(b, 1, 0, r - b.x);
    } else if (b.x > beRongBang - r) {
      _vaKhung(b, -1, 0, b.x - (beRongBang - r));
    }
    if (b.y > yDayKhung(r)) _vaKhung(b, 0, -1, b.y - yDayKhung(r));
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
    final dap = vn < -_nguongNay;
    final j = -(1 + (dap ? _heSoNay * b.nay : 0.0)) * vn;
    b.vx += j * nx;
    b.vy += j * ny;
    final tx = -ny, ty = nx;
    final vt = b.vx * tx + b.vy * ty - b.vGoc * r;
    final gioiHan = (dap ? _bamLucVa : 1) * math.sqrt(b.bam * _bamKhung) * j;
    final jt = (-vt / _tiepTuyen).clamp(-gioiHan, gioiHan);
    b.vx += jt * tx;
    b.vy += jt * ty;
    b.vGoc -= _nghichQuanTinh * jt / r;
    if (dap) return;
    final ganLan = _nghichQuanTinh * _canLan * j / r;
    b.vGoc -= b.vGoc.clamp(-ganLan, ganLan);
  }
}
