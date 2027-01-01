import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/foundation.dart' show Listenable;

import '../loi/van_choi.dart';
import '../loi/vat_ly.dart' show Bi, yDayKhung;
import '../loi/vat_pham.dart';
import 've_vat.dart';

/// Hiệu ứng nổi ngắn (điểm, vòng sáng khi hợp nhất).
class HieuUng {
  HieuUng(this.x, this.y, this.chu, this.cap);
  final double x, y;
  final String chu;
  final int cap;
  double tuoi = 0;

  /// Chữ điểm (kể cả bóng mờ) chỉ dựng một lần; mỗi khung chỉ đổi vị trí và độ mờ.
  ui.Image? anhChu;

  void giaiPhong() => anhChu?.dispose();
}

class VeBang extends CustomPainter {
  VeBang({required this.van, required this.hieuUng, required this.dangXoa, required this.tick, required this.giamChuyenDong, this.matDoMan = 2})
      : super(repaint: tick);

  final VanChoi van;
  final List<HieuUng> hieuUng;
  final bool dangXoa;
  final Listenable tick;
  final bool giamChuyenDong;

  /// Điểm ảnh thật trên một dp, để chọn cách lọc ảnh.
  final double matDoMan;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / beRongBang;
    canvas.save();
    canvas.scale(k);
    datTiLeVe(k * matDoMan);
    _paintNen.filterQuality = locAnh(k * matDoMan, _matDoNen);
    canvas.drawImageRect(_anhNen(), const Rect.fromLTWH(0, 0, beRongBang * _matDoNen, chieuCaoBang * _matDoNen), _khung, _paintNen);
    _vach(canvas);
    // Nội suy giữa hai bước vật lý: màn 90 Hz không chia hết cho 120 bước/giây, vẽ thẳng vị trí mới sẽ giật nhẹ.
    final f = van.phanBuoc;
    final lo = LoVat(van.bi.length);
    for (final b in van.bi) {
      lo.them(b.cap, _tam(b, f), b.banKinh, vanNang: b.vanNang, goc: giamChuyenDong ? 0 : b.gocTruoc + (b.goc - b.gocTruoc) * f);
    }
    lo.ve(canvas);
    if (dangXoa) {
      final vien = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xAAFFFFFF);
      for (final b in van.bi) {
        canvas.drawCircle(_tam(b, f), b.banKinh - 1, vien);
      }
    }
    _ngam(canvas);
    // Chỉ hiệu ứng mới có thể tràn ra ngoài lòng khung; cắt chữ nhật gần như không tốn gì.
    if (hieuUng.isNotEmpty) canvas.clipRect(_khung);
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
        final chu = h.anhChu ??= _anhChu(h.chu);
        final rong = chu.width / _matDoNen, cao = chu.height / _matDoNen;
        canvas.drawImageRect(
          chu,
          Rect.fromLTWH(0, 0, chu.width.toDouble(), chu.height.toDouble()),
          Rect.fromLTWH(h.x - rong / 2, h.y - 14 - _leChu - t * 40, rong, cao),
          Paint()
            ..filterQuality = FilterQuality.medium
            ..color = Color.fromARGB((255 * (1 - t)).round(), 255, 255, 255),
        );
      }
    }
    canvas.restore();
  }

  static Offset _tam(Bi b, double f) => Offset(b.xTruoc + (b.x - b.xTruoc) * f, b.yTruoc + (b.y - b.yTruoc) * f);

  static const Rect _khung = Rect.fromLTWH(0, 0, beRongBang, chieuCaoBang);
  static const double _matDoNen = 2;
  static final Paint _paintNen = Paint();
  static ui.Image? _khoNen;

  /// Nền không đổi (gradient và gần 60 nét đan tre) chỉ vẽ một lần ra ảnh.
  static ui.Image _anhNen() => _khoNen ??= () {
        final rec = ui.PictureRecorder();
        _nen(Canvas(rec)..scale(_matDoNen));
        return rec.endRecording().toImageSync((beRongBang * _matDoNen).round(), (chieuCaoBang * _matDoNen).round());
      }();

  static const double _leChu = 8;

  static ui.Image _anhChu(String chu) {
    final tp = TextPainter(
      text: TextSpan(text: chu, style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 26, fontWeight: FontWeight.w800, shadows: [Shadow(blurRadius: 4, color: Color(0xCC000000))])),
      textDirection: TextDirection.ltr,
    )..layout();
    final rec = ui.PictureRecorder();
    tp.paint(Canvas(rec)..scale(_matDoNen), const Offset(_leChu, _leChu));
    final hinh = rec.endRecording();
    final anh = hinh.toImageSync(((tp.width + 2 * _leChu) * _matDoNen).ceil(), ((tp.height + 2 * _leChu) * _matDoNen).ceil());
    hinh.dispose();
    tp.dispose();
    return anh;
  }

  /// Dựng trước nền để khung đầu không khựng.
  static void chuanBi() => _anhNen();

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
    final day = (3 + nguy * 3) / 2;
    _netDut(canvas, [
      for (var x = 0.0; x < beRongBang; x += 24) Rect.fromLTRB(x, yVachNguyHiem - day, x + 12, yVachNguyHiem + day),
    ], mau);
  }

  /// Vẽ cả đường nét đứt bằng một lệnh: mỗi lệnh vẽ riêng tốn thời gian của cả luồng giao diện lẫn luồng vẽ.
  static void _netDut(Canvas canvas, List<Rect> net, Color mau) {
    if (net.isEmpty) return;
    final d = Float32List(net.length * 12);
    var i = 0;
    for (final r in net) {
      for (final (x, y) in [(r.left, r.top), (r.right, r.top), (r.left, r.bottom), (r.right, r.top), (r.right, r.bottom), (r.left, r.bottom)]) {
        d[i++] = x;
        d[i++] = y;
      }
    }
    final v = ui.Vertices.raw(VertexMode.triangles, d);
    canvas.drawVertices(v, BlendMode.srcOver, Paint()..color = mau);
    v.dispose();
  }

  void _ngam(Canvas canvas) {
    if (van.ketThuc) return;
    final x = van.xNham;
    final r = van.banKinhDangCam;
    final sanSang = van.sanSang;
    // Bóng mờ điểm rơi
    final yRoiDay = yDayKhung(r);
    var yRoi = yRoiDay;
    // Đường dóng thẳng xuống
    _netDut(canvas, [
      for (var y = yThaVat + r; y < yRoiDay + r; y += 16) Rect.fromLTRB(x - 1, y, x + 1, math.min(y + 7, yRoiDay + r)),
    ], const Color(0x553A2A18));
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
    veVat(canvas, van.capDangCam, Offset(x, yThaVat), r, vanNang: van.vanNangDangCam, doDuc: (90 + 165 * sanSang) / 255);
  }

  @override
  bool shouldRepaint(covariant VeBang old) => true;
}
