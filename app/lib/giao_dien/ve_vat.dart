import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/painting.dart' show Alignment, RadialGradient;

import '../loi/vat_pham.dart';

/// Vẽ một vật phẩm Núi Cấm bằng nét vẽ thuần (không ảnh, không phông) tại [c] với bán kính [r].
void veVat(Canvas canvas, int cap, Offset c, double r, {bool vanNang = false, double tyLe = 1}) {
  final vp = dsVatPham[cap];
  final rr = r * tyLe;
  if (vanNang) {
    _veVanNang(canvas, c, rr);
    return;
  }
  final mau = Color(vp.mau), toi = Color(vp.mauToi);
  final nen = Paint()
    ..shader = RadialGradient(
      center: const Alignment(-0.35, -0.4),
      radius: 1.05,
      colors: [Color.lerp(mau, const Color(0xFFFFFFFF), 0.35)!, mau, toi],
      stops: const [0, 0.55, 1],
    ).createShader(Rect.fromCircle(center: c, radius: rr));
  canvas.save();
  canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: rr)));
  canvas.drawCircle(c, rr, nen);
  _hoaTiet(canvas, cap, c, rr, toi);
  canvas.restore();
  canvas.drawCircle(c, rr - 0.8, Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(1.4, rr * 0.05)
    ..color = toi.withValues(alpha: 0.85));
  // Vệt sáng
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
    case 4: // Trái bơ: hạt
      canvas.drawCircle(c.translate(0, r * 0.15), r * 0.38, Paint()..color = const Color(0xFF7A4B26));
      canvas.drawCircle(c.translate(-r * 0.1, r * 0.05), r * 0.1, Paint()..color = const Color(0x55FFFFFF));
    case 5: // Thốt nốt: ba múi
      for (var i = 0; i < 3; i++) {
        final a = -math.pi / 2 + i * 2 * math.pi / 3;
        canvas.drawLine(c, c + Offset(math.cos(a), math.sin(a)) * r, Paint()
          ..strokeWidth = r * 0.06
          ..color = toiPaint.color);
      }
      canvas.drawCircle(c, r * 0.12, toiPaint);
    case 6: // Mít rừng: gai nhỏ
      for (var i = 0; i < 26; i++) {
        final a = i * 2.399, d = r * math.sqrt((i + 0.5) / 26) * 0.9;
        canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * d, r * 0.06, toiPaint);
      }
    case 7: // Sầu riêng: gai nhọn
      for (var i = 0; i < 18; i++) {
        final a = i * 2.399, d = r * math.sqrt((i + 0.5) / 18) * 0.85;
        final o = c + Offset(math.cos(a), math.sin(a)) * d;
        canvas.drawPath(Path()
          ..moveTo(o.dx - r * 0.09, o.dy + r * 0.07)
          ..lineTo(o.dx, o.dy - r * 0.14)
          ..lineTo(o.dx + r * 0.09, o.dy + r * 0.07)
          ..close(), toiPaint);
      }
    case 8: // Bánh xèo: gập đôi + rau
      canvas.drawLine(c.translate(-r * 0.85, r * 0.05), c.translate(r * 0.85, r * 0.05), Paint()
        ..strokeWidth = r * 0.07
        ..color = toiPaint.color);
      for (var i = -2; i <= 2; i++) {
        _la(canvas, c.translate(i * r * 0.3, -r * 0.05), r * 0.38, -0.4 + i * 0.25, la);
      }
    case 9: // Nóc nhà miền Tây: núi, mặt trời, nước
      canvas.drawCircle(c.translate(r * 0.35, -r * 0.4), r * 0.18, Paint()..color = const Color(0xFFFFE08A));
      canvas.drawPath(Path()
        ..moveTo(c.dx - r, c.dy + r * 0.3)
        ..lineTo(c.dx - r * 0.3, c.dy - r * 0.35)
        ..lineTo(c.dx + r * 0.1, c.dy + r * 0.1)
        ..lineTo(c.dx + r * 0.45, c.dy - r * 0.1)
        ..lineTo(c.dx + r, c.dy + r * 0.3)
        ..close(), Paint()..color = const Color(0xFF2E6B4F));
      canvas.drawRect(Rect.fromLTRB(c.dx - r, c.dy + r * 0.3, c.dx + r, c.dy + r), Paint()..color = const Color(0xFF5FB4D1));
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
    ..shader = Gradient.sweep(c, const [Color(0xFF6FD3FF), Color(0xFFB69CFF), Color(0xFFFF9CD2), Color(0xFFFFE08A), Color(0xFF6FD3FF)])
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
