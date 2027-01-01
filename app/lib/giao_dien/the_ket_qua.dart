import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import '../loi/vat_pham.dart';
import 've_vat.dart';

/// Vẽ thẻ kết quả (PNG 1080x1350) bằng mã, không dùng mạng.
Future<ui.Image> veTheKetQua({required int diem, required int sao, required int capCaoNhat, required int soLanGop}) async {
  const w = 1080.0, h = 1350.0;
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  const khung = Rect.fromLTWH(0, 0, w, h);
  c.drawRect(
    khung,
    Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFF3D6), Color(0xFFE9C98A)]).createShader(khung),
  );
  c.drawRect(
    khung.deflate(18),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..color = const Color(0xFF7A4B26),
  );
  void chu(String t, double y, double co, {Color mau = const Color(0xFF3A2A18), FontWeight d = FontWeight.w700}) {
    final tp = TextPainter(text: TextSpan(text: t, style: TextStyle(fontSize: co, fontWeight: d, color: mau)), textDirection: TextDirection.ltr)..layout(maxWidth: w - 120);
    tp.paint(c, Offset((w - tp.width) / 2, y));
  }

  chu(dich('Hợp Nhất Hình Tròn', 'Dew to Peak'), 90, 76, d: FontWeight.w900);
  veVat(c, capCaoNhat.clamp(0, dsVatPham.length - 1), const Offset(w / 2, 470), 220);
  chu(dsVatPham[capCaoNhat.clamp(0, dsVatPham.length - 1)].tenHienThi, 710, 56);
  chu(dich('$diem điểm', '$diem points'), 810, 120, d: FontWeight.w900, mau: const Color(0xFF9A3412));
  chu('${'★' * sao}${'☆' * (3 - sao)}', 970, 110, mau: const Color(0xFFD99A00));
  chu(dich('$soLanGop lần hợp nhất', '$soLanGop merges'), 1120, 48);
  chu('TsuMIND', 1240, 40, mau: const Color(0xFF7A4B26));
  return rec.endRecording().toImage(w.toInt(), h.toInt());
}

/// Lưu thẻ vào thư mục tạm của app rồi mở bảng chia sẻ của hệ thống (không quyền thừa).
Future<void> chiaSeTheKetQua({required int diem, required int sao, required int capCaoNhat, required int soLanGop}) async {
  final img = await veTheKetQua(diem: diem, sao: sao, capCaoNhat: capCaoNhat, soLanGop: soLanGop);
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  img.dispose();
  if (bytes == null) return;
  final dir = await getTemporaryDirectory();
  final f = File('${dir.path}/the-ket-qua.png');
  await f.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
  await SharePlus.instance.share(ShareParams(files: [XFile(f.path, mimeType: 'image/png')], text: dich('Hợp Nhất Hình Tròn: $diem điểm', 'Dew to Peak: $diem points')));
}
