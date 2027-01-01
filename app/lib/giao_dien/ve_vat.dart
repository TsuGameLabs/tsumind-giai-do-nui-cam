import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/painting.dart' show Alignment, RadialGradient;

import '../loi/vat_pham.dart';

/// Vẽ một vật phẩm Núi Cấm bằng nét vẽ thuần (không ảnh, không phông) tại [c] với bán kính [r].
void veVat(Canvas canvas, int cap, Offset c, double r, {bool vanNang = false}) {
  _veThan(canvas, cap, c, r, vanNang);
  _veAnhSang(canvas, c, r);
}

/// Phần xoay theo vật: màu nền, họa tiết, viền. Không vẽ ra ngoài bán kính [rr] (vật chạm thành khung là chạm đúng mép).
void _veThan(Canvas canvas, int cap, Offset c, double rr, bool vanNang) {
  final vp = dsVatPham[cap];
  if (vanNang) {
    _veVanNang(canvas, c, rr);
    return;
  }
  final mau = Color(vp.mau), toi = Color(vp.mauToi);
  final nen = Paint()
    ..shader = RadialGradient(
      center: Alignment.center,
      radius: 0.5,
      colors: [Color.lerp(mau, const Color(0xFFFFFFFF), 0.2)!, mau, Color.lerp(mau, toi, 0.6)!],
      stops: const [0, 0.6, 1],
    ).createShader(Rect.fromCircle(center: c, radius: rr));
  canvas.save();
  canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: rr)));
  canvas.drawCircle(c, rr, nen);
  _hoaTiet(canvas, cap, c, rr, toi);
  canvas.restore();
  final net = math.max(1.4, rr * 0.05);
  canvas.drawCircle(c, rr - net / 2, Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = net
    ..color = toi.withValues(alpha: 0.85));
}

/// Phần đứng yên khi vật xoay: bóng khối và vệt sáng, vì nguồn sáng không quay theo vật.
void _veAnhSang(Canvas canvas, Offset c, double rr) {
  final khung = Rect.fromCircle(center: c, radius: rr);
  canvas.drawCircle(c, rr, Paint()
    ..shader = const RadialGradient(
      center: Alignment(-0.35, -0.4),
      radius: 0.9,
      colors: [Color(0x40FFFFFF), Color(0x00FFFFFF), Color(0x00000000), Color(0x40000000)],
      stops: [0, 0.45, 0.6, 1],
    ).createShader(khung));
  final sang = Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.5);
  canvas.save();
  canvas.translate(c.dx - rr * 0.38, c.dy - rr * 0.42);
  canvas.rotate(-0.7);
  canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: rr * 0.42, height: rr * 0.22), sang);
  canvas.restore();
}

void _hoaTiet(Canvas canvas, int cap, Offset c, double r, Color toi) {
  final la = Paint()..color = const Color(0xFF3E8E41);
  final toiPaint = Paint()..color = toi.withValues(alpha: 0.55);
  switch (cap) {
    case 0: // Giọt sương: gợn nước
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.07
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.6);
      canvas.drawArc(Rect.fromCircle(center: c.translate(0, r * 0.1), radius: r * 0.55), 0.4, 2.0, false, p);
    case 1: // Trái trâm: đài hoa nhỏ
      _la(canvas, c.translate(0, -r * 0.92), r * 0.4, -0.5, la);
      _la(canvas, c.translate(0, -r * 0.92), r * 0.4, 0.5, la);
    case 2: // Trái dâu: hạt + cuống
      for (var i = 0; i < 9; i++) {
        final a = i * 2.4, d = r * (0.2 + 0.5 * ((i * 37) % 10) / 10);
        canvas.drawOval(Rect.fromCenter(center: c.translate(math.cos(a) * d, math.sin(a) * d + r * 0.1), width: r * 0.1, height: r * 0.15),
            Paint()..color = const Color(0xFFFFE9A0));
      }
      for (var k = -2; k <= 2; k++) {
        _la(canvas, c.translate(0, -r * 0.9), r * 0.45, k * 0.55, la);
      }
    case 3: // Mãng cầu: vảy
      for (var y = -2; y <= 2; y++) {
        for (var x = -2; x <= 2; x++) {
          final o = c.translate(x * r * 0.38 + (y.isOdd ? r * 0.19 : 0), y * r * 0.34);
          if ((o - c).distance < r * 0.95) {
            canvas.drawArc(Rect.fromCenter(center: o, width: r * 0.36, height: r * 0.3), math.pi, math.pi, false,
                Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = r * 0.05
                  ..color = toi.withValues(alpha: 0.6));
          }
        }
      }
    case 4: // Lúa Núi Cấm: các bông lúa chín
      for (var i = -2; i <= 2; i++) {
        final goc = c.translate(i * r * 0.3, r * 0.85);
        canvas.save();
        canvas.translate(goc.dx, goc.dy);
        canvas.rotate(i * 0.12);
        canvas.drawLine(
          Offset.zero,
          Offset(0, -r * 1.2),
          Paint()
            ..strokeWidth = r * 0.04
            ..color = toi.withValues(alpha: 0.8),
        );
        for (var h = 0; h < 6; h++) {
          final y = -r * (0.65 + h * 0.1);
          canvas.drawOval(Rect.fromCenter(center: Offset(-r * 0.06, y), width: r * 0.11, height: r * 0.07), Paint()..color = const Color(0xFFFFE08A));
          canvas.drawOval(Rect.fromCenter(center: Offset(r * 0.06, y - r * 0.04), width: r * 0.11, height: r * 0.07), Paint()..color = const Color(0xFFFFE08A));
        }
        canvas.restore();
      }
    case 5: // Rượu Cà Na: chùm trái cà na
      for (var i = 0; i < 9; i++) {
        final ag = i * 2.399, d = r * math.sqrt((i + 0.5) / 9) * 0.72;
        final o = c + Offset(math.cos(ag), math.sin(ag)) * d;
        final oval = Rect.fromCenter(center: o, width: r * 0.38, height: r * 0.5);
        canvas.drawOval(oval, Paint()..color = const Color(0xFFD7D86A));
        canvas.drawOval(
          oval,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.03
            ..color = toiPaint.color,
        );
        canvas.drawCircle(o.translate(-r * 0.06, -r * 0.1), r * 0.05, Paint()..color = const Color(0x88FFFFFF));
      }
    case 6: // Măng Chua: mầm măng nhiều đốt
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy - r * 0.7)
          ..lineTo(c.dx + r * 0.38, c.dy + r * 0.55)
          ..lineTo(c.dx - r * 0.38, c.dy + r * 0.55)
          ..close(),
        Paint()..color = const Color(0xFFF4E6B8),
      );
      for (var i = 1; i <= 4; i++) {
        final y = c.dy - r * 0.7 + i * r * 0.25;
        final w = r * 0.38 * (y - (c.dy - r * 0.7)) / (r * 1.25);
        canvas.drawLine(
          Offset(c.dx - w, y),
          Offset(c.dx + w, y),
          Paint()
            ..strokeWidth = r * 0.04
            ..color = const Color(0xFF9C7B3A),
        );
      }
      _la(canvas, c.translate(-r * 0.45, r * 0.6), r * 0.5, -0.9, la);
      _la(canvas, c.translate(r * 0.45, r * 0.6), r * 0.5, 0.9, la);
    case 7: // Hồ Thanh Long: đồi xanh, hồ, cáp treo
      canvas.drawLine(
        c.translate(-r, -r * 0.6),
        c.translate(r, -r * 0.2),
        Paint()
          ..strokeWidth = r * 0.025
          ..color = const Color(0xFF3A3A3A),
      );
      canvas.drawRect(Rect.fromCenter(center: c.translate(r * 0.1, -r * 0.34), width: r * 0.22, height: r * 0.17), Paint()..color = const Color(0xFFD33A3A));
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - r, c.dy + r * 0.05)
          ..quadraticBezierTo(c.dx - r * 0.5, c.dy - r * 0.35, c.dx - r * 0.1, c.dy + r * 0.05)
          ..close(),
        Paint()..color = const Color(0xFF3E8E41),
      );
      canvas.drawPath(
        Path()
          ..moveTo(c.dx + r, c.dy + r * 0.05)
          ..quadraticBezierTo(c.dx + r * 0.5, c.dy - r * 0.3, c.dx + r * 0.1, c.dy + r * 0.05)
          ..close(),
        Paint()..color = const Color(0xFF2F7A3A),
      );
      canvas.drawRect(Rect.fromLTRB(c.dx - r, c.dy + r * 0.05, c.dx + r, c.dy + r), Paint()..color = const Color(0xFF3C97B8));
    case 8: // Hồ Thủy Liêm: mặt hồ và cá koi
      canvas.drawRect(Rect.fromLTRB(c.dx - r, c.dy - r * 0.1, c.dx + r, c.dy + r), Paint()..color = const Color(0xFF2F78B8));
      for (var i = 0; i < 4; i++) {
        final o = c.translate((i - 1.5) * r * 0.42, r * (0.25 + (i.isOdd ? 0.25 : 0.0)));
        canvas.save();
        canvas.translate(o.dx, o.dy);
        canvas.rotate(i.isOdd ? 0.35 : -0.3);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: r * 0.34, height: r * 0.15),
          Paint()..color = i == 2 ? const Color(0xFFF7F0E0) : const Color(0xFFF28A2E),
        );
        canvas.drawPath(
          Path()
            ..moveTo(r * 0.16, 0)
            ..lineTo(r * 0.27, -r * 0.08)
            ..lineTo(r * 0.27, r * 0.08)
            ..close(),
          Paint()..color = const Color(0xFFF28A2E),
        );
        canvas.restore();
      }
      canvas.drawCircle(c.translate(r * 0.4, -r * 0.45), r * 0.14, Paint()..color = const Color(0xFFFFE08A));
    case 9: // Đỉnh Núi Cấm: núi, mặt trời, mây, đồi
      canvas.drawCircle(c.translate(r * 0.35, -r * 0.4), r * 0.18, Paint()..color = const Color(0xFFFFE08A));
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - r, c.dy + r * 0.3)
          ..lineTo(c.dx - r * 0.3, c.dy - r * 0.35)
          ..lineTo(c.dx + r * 0.1, c.dy + r * 0.1)
          ..lineTo(c.dx + r * 0.45, c.dy - r * 0.1)
          ..lineTo(c.dx + r, c.dy + r * 0.3)
          ..close(),
        Paint()..color = const Color(0xFF2E6B4F),
      );
      canvas.drawOval(Rect.fromCenter(center: c.translate(-r * 0.35, r * 0.28), width: r * 0.7, height: r * 0.22), Paint()..color = const Color(0xCCFFFFFF));
      canvas.drawRect(Rect.fromLTRB(c.dx - r, c.dy + r * 0.45, c.dx + r, c.dy + r), Paint()..color = const Color(0xFF3E8E41));
  }
}

void _la(Canvas canvas, Offset goc, double dai, double goi, Paint p) {
  canvas.save();
  canvas.translate(goc.dx, goc.dy);
  canvas.rotate(goi);
  canvas.drawPath(Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(dai * 0.35, -dai * 0.3, 0, -dai)
    ..quadraticBezierTo(-dai * 0.35, -dai * 0.3, 0, 0), p);
  canvas.restore();
}

void _veVanNang(Canvas canvas, Offset c, double r) {
  final p = Paint()
    ..shader = Gradient.sweep(c, const [Color(0xFF6FD3FF), Color(0xFFB69CFF), Color(0xFFFF9CD2), Color(0xFFFFE08A), Color(0xFF6FD3FF)], const [0, 0.25, 0.5, 0.75, 1])
    ..style = PaintingStyle.fill;
  canvas.drawCircle(c, r, p);
  canvas.drawCircle(c, r * 0.55, Paint()..color = const Color(0xCCFFFFFF));
  canvas.drawCircle(c, r - 0.8, Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6
    ..color = const Color(0xFFFFFFFF));
  // Giọt nước ở giữa
  final g = Path()
    ..moveTo(c.dx, c.dy - r * 0.42)
    ..quadraticBezierTo(c.dx + r * 0.38, c.dy + r * 0.05, c.dx, c.dy + r * 0.4)
    ..quadraticBezierTo(c.dx - r * 0.38, c.dy + r * 0.05, c.dx, c.dy - r * 0.42);
  canvas.drawPath(g, Paint()..color = const Color(0xFF2F77B5));
}

// ---- Tấm ảnh chung của mọi vật phẩm ----
// Vẽ gradient + clipPath cho từng vật mỗi khung là nặng khi bảng đầy (càng nhiều vật càng chậm). Mọi vật được vẽ MỘT lần vào
// một tấm ảnh chung, rồi mỗi khung cả bảng chỉ là một lệnh vẽ. Dựng sẵn khi mở màn: nếu đợi tới lúc một cấp xuất hiện lần đầu
// thì khung đó bị khựng.

const double _matDoAnh = 2.6; // điểm ảnh trên một đơn vị bảng
const double _le = 2; // lề đơn vị bảng quanh vật
const int _rongTam = 2048;

/// Một vật trong tấm ảnh: ô thân (xoay theo vật) và ô ánh sáng (đứng yên) cùng cỡ.
class _OVat {
  const _OVat(this.than, this.sang);
  final Rect than, sang;

  /// Khoảng từ góc ô tới tâm vật, tính bằng điểm ảnh.
  double get tam => than.width / 2;
}

class _TamAnh {
  _TamAnh(this.anh, this.o);
  final Image anh;

  /// Chỉ số: cấp của vật, riêng vật vạn năng là [soCap].
  final List<_OVat> o;
}

_TamAnh? _khoTamAnh;
_TamAnh get _tamAnh => _khoTamAnh ??= _dungTamAnh();

/// Dựng trước tấm ảnh chung để ván đầu không khựng.
void chuanBiAnhVat() => _tamAnh;

double _canhO(double r) => ((r + _le) * 2 * _matDoAnh).ceilToDouble();

_TamAnh _dungTamAnh() {
  final rec = PictureRecorder();
  final cv = Canvas(rec);
  var x = 0.0, y = 0.0, caoHang = 0.0;
  Rect xep(double canh) {
    if (x + canh > _rongTam) {
      x = 0;
      y += caoHang;
      caoHang = 0;
    }
    final o = Rect.fromLTWH(x, y, canh, canh);
    x += canh;
    caoHang = math.max(caoHang, canh);
    return o;
  }

  void ve(Rect o, void Function(Canvas) f) {
    cv.save();
    cv.clipRect(o);
    cv.translate(o.center.dx, o.center.dy);
    cv.scale(_matDoAnh);
    f(cv);
    cv.restore();
  }

  final ds = List<_OVat?>.filled(soCap + 1, null);
  // Xếp từ lớn tới nhỏ để các hàng kín chỗ.
  final thuTu = List<int>.generate(soCap + 1, (i) => i)..sort((a, b) => _banKinhO(b).compareTo(_banKinhO(a)));
  for (final i in thuTu) {
    final r = _banKinhO(i), canh = _canhO(r);
    final than = xep(canh), sang = xep(canh);
    ve(than, (c) => _veThan(c, i == soCap ? 0 : i, Offset.zero, r, i == soCap));
    ve(sang, (c) => _veAnhSang(c, Offset.zero, r));
    ds[i] = _OVat(than, sang);
  }
  final hinh = rec.endRecording();
  final anh = hinh.toImageSync(_rongTam, (y + caoHang).ceil());
  hinh.dispose();
  return _TamAnh(anh, [for (final o in ds) o!]);
}

/// Vật vạn năng cùng cỡ với cấp 0.
double _banKinhO(int i) => dsVatPham[i == soCap ? 0 : i].banKinh;

final Paint _paintAnh = Paint()..filterQuality = FilterQuality.medium;

/// Gom các vật của một khung rồi vẽ bằng đúng một lệnh.
class LoVat {
  LoVat(int soVat)
      : _bien = Float32List(soVat * 8),
        _o = Float32List(soVat * 8);

  final Float32List _bien, _o;
  int _n = 0;

  /// [r] là bán kính hiện tại (vật đang lớn dần thì nhỏ hơn bán kính gốc của cấp), [goc] là góc xoay (radian).
  void them(int cap, Offset c, double r, {bool vanNang = false, double goc = 0}) {
    final i = vanNang ? soCap : cap;
    final o = _tamAnh.o[i];
    final k = r / (_banKinhO(i) * _matDoAnh);
    _them(o.than, o.tam, c, k * math.cos(goc), k * math.sin(goc));
    _them(o.sang, o.tam, c, k, 0);
  }

  void _them(Rect o, double tam, Offset c, double cos, double sin) {
    _bien[_n] = cos;
    _bien[_n + 1] = sin;
    _bien[_n + 2] = c.dx - cos * tam + sin * tam;
    _bien[_n + 3] = c.dy - sin * tam - cos * tam;
    _o[_n] = o.left;
    _o[_n + 1] = o.top;
    _o[_n + 2] = o.right;
    _o[_n + 3] = o.bottom;
    _n += 4;
  }

  void ve(Canvas canvas) {
    if (_n > 0) canvas.drawRawAtlas(_tamAnh.anh, _bien, _o, null, null, null, _paintAnh);
  }
}

/// Vẽ một vật đứng riêng, có thể mờ ([doDuc] dưới 1): vật đang cầm.
void veVatNhanh(Canvas canvas, int cap, Offset c, double r, {bool vanNang = false, double doDuc = 1}) {
  final i = vanNang ? soCap : cap;
  final o = _tamAnh.o[i];
  final p = doDuc >= 1 ? _paintAnh : (Paint()..filterQuality = FilterQuality.medium..color = Color.fromARGB((255 * doDuc).round(), 255, 255, 255));
  final dich = Rect.fromCircle(center: c, radius: o.tam * r / (_banKinhO(i) * _matDoAnh));
  canvas.drawImageRect(_tamAnh.anh, o.than, dich, p);
  canvas.drawImageRect(_tamAnh.anh, o.sang, dich, p);
}
