import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/foundation.dart' show Listenable;

import '../loi/van_choi.dart';
import '../loi/vat_ly.dart' show yDayKhung;
import '../loi/vat_pham.dart';
import 've_vat.dart';

/// Hiệu ứng nổi ngắn (điểm, vòng sáng khi hợp nhất).
class HieuUng {
  HieuUng(this.x, this.y, this.chu, this.cap);
  final double x, y;
  final String chu;
  final int cap;
  double tuoi = 0;
  TextPainter? vanBan;
}

class VeBang extends CustomPainter {
  VeBang({required this.van, required this.hieuUng, required this.dangXoa, required this.tick, required this.giamChuyenDong})
      : super(repaint: tick);

  final VanChoi van;
  final List<HieuUng> hieuUng;
  final bool dangXoa;
  final Listenable tick;
  final bool giamChuyenDong;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / beRongBang;
    canvas.save();
    canvas.scale(k);
    canvas.drawImageRect(_anhNen(), const Rect.fromLTWH(0, 0, beRongBang * _matDoNen, chieuCaoBang * _matDoNen), _khung, _paintNen);
    _vach(canvas);
    // Nội suy giữa hai bước vật lý: màn 90 Hz không chia hết cho 120 bước/giây, vẽ thẳng vị trí mới sẽ giật nhẹ.
    final f = van.phanBuoc;
    for (final b in van.bi) {
      final tam = Offset(b.xTruoc + (b.x - b.xTruoc) * f, b.yTruoc + (b.y - b.yTruoc) * f);
      veVatNhanh(canvas, b.cap, tam, b.banKinh, vanNang: b.vanNang, goc: giamChuyenDong ? 0 : b.gocTruoc + (b.goc - b.gocTruoc) * f);
      if (dangXoa) {
        canvas.drawCircle(tam, b.banKinh - 1, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0xAAFFFFFF));
      }
    }
    _ngam(canvas);
    for (final h in hieuUng) {
      final t = (h.tuoi / 0.7).clamp(0.0, 1.0);
      final r = dsVatPham[h.cap].banKinh * (1 + t * 0.9);
      canvas.drawCircle(Offset(h.x, h.y), r, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * (1 - t)
        ..color = const Color(0xFFFFF3C4).withValues(alpha: 1 - t));
      if (h.chu.isNotEmpty && !giamChuyenDong) {
        for (var i = 0; i < 8; i++) {
          final ag = i * math.pi / 4 + h.cap;
          final d = dsVatPham[h.cap].banKinh * (0.5 + t * 1.3);
          canvas.save();
          canvas.translate(h.x + math.cos(ag) * d, h.y + math.sin(ag) * d + t * 14);
          canvas.rotate(ag + t * 3);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 10, height: 5),
            Paint()..color = const Color(0xFFFFB7C5).withValues(alpha: 1 - t),
          );
          canvas.restore();
        }
      }
      if (h.chu.isNotEmpty) {
        final tp = h.vanBan ??= TextPainter(
          text: TextSpan(text: h.chu, style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 26, fontWeight: FontWeight.w800, shadows: [Shadow(blurRadius: 4, color: Color(0xCC000000))])),
          textDirection: TextDirection.ltr,
        )..layout();
        final goc = Offset(h.x - tp.width / 2, h.y - 14 - t * 40);
        canvas.saveLayer(goc & Size(tp.width, tp.height), Paint()..color = Color.fromARGB((255 * (1 - t)).round(), 255, 255, 255));
        tp.paint(canvas, goc);
        canvas.restore();
      }
    }
    canvas.restore();
  }

  static const Rect _khung = Rect.fromLTWH(0, 0, beRongBang, chieuCaoBang);
  static const double _matDoNen = 2;
  static final Paint _paintNen = Paint()..filterQuality = FilterQuality.medium;
  static ui.Image? _khoNen;

  /// Nền không đổi (gradient và gần 60 nét đan tre) chỉ vẽ một lần ra ảnh.
  static ui.Image _anhNen() => _khoNen ??= () {
        final rec = ui.PictureRecorder();
        _nen(Canvas(rec)..scale(_matDoNen));
        return rec.endRecording().toImageSync((beRongBang * _matDoNen).round(), (chieuCaoBang * _matDoNen).round());
      }();

  static void _nen(Canvas canvas) {
    canvas.drawRect(_khung, Paint()
      ..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFF3D6), Color(0xFFE9C98A)])
          .createShader(_khung));
    // Họa tiết đan tre nhẹ
    final l = Paint()
      ..color = const Color(0x22A8743B)
      ..strokeWidth = 1.2;
    for (var x = -chieuCaoBang; x < beRongBang + chieuCaoBang; x += 34) {
      canvas.drawLine(Offset(x, 0), Offset(x + chieuCaoBang, chieuCaoBang), l);
      canvas.drawLine(Offset(x + chieuCaoBang, 0), Offset(x, chieuCaoBang), l);
    }
  }

  void _vach(Canvas canvas) {
    final nguy = van.mucNguy;
    final mau = Color.lerp(const Color(0x88D32F2F), const Color(0xFFD32F2F), nguy)!;
    final p = Paint()
      ..color = mau
      ..strokeWidth = 3 + nguy * 3;
    for (var x = 0.0; x < beRongBang; x += 24) {
      canvas.drawLine(Offset(x, yVachNguyHiem), Offset(x + 12, yVachNguyHiem), p);
    }
  }

  void _ngam(Canvas canvas) {
    if (van.ketThuc) return;
    final x = van.xNham;
    final r = van.banKinhDangCam;
    final sanSang = van.sanSang;
    // Bóng mờ điểm rơi
    final yRoiDay = yDayKhung(x, r);
    var yRoi = yRoiDay;
    // Đường dóng thẳng xuống
    final p = Paint()
      ..color = const Color(0x553A2A18)
      ..strokeWidth = 2;
    for (var y = yThaVat + r; y < yRoiDay + r; y += 16) {
      canvas.drawLine(Offset(x, y), Offset(x, math.min(y + 7, yRoiDay + r)), p);
    }
    for (final b in van.bi) {
      final dx = (b.x - x).abs(), tong = b.banKinh + r;
      if (dx < tong) yRoi = math.min(yRoi, b.y - math.sqrt(tong * tong - dx * dx));
    }
    if (yRoi > yThaVat + r) {
      canvas.drawCircle(
        Offset(x, yRoi),
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0x553A2A18),
      );
    }
    veVatNhanh(canvas, van.capDangCam, Offset(x, yThaVat), r, vanNang: van.vanNangDangCam, doDuc: (90 + 165 * sanSang) / 255);
  }

  @override
  bool shouldRepaint(covariant VeBang old) => true;
}
