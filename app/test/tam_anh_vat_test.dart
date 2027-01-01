import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/ve_vat.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_pham.dart';

const double _k = 2;
const int _canh = 480;
const Offset _tam = Offset(_canh / 2 / _k, _canh / 2 / _k);

Future<Uint8List> _diemAnh(void Function(Canvas) ve) async {
  final rec = PictureRecorder();
  ve(Canvas(rec)..scale(_k));
  final anh = await rec.endRecording().toImage(_canh, _canh);
  final d = (await anh.toByteData())!.buffer.asUint8List();
  anh.dispose();
  return d;
}

/// Sai khác trung bình mỗi kênh màu (0..255), chỉ tính vùng bao quanh vật.
double _lech(Uint8List a, Uint8List b, double r) {
  var tong = 0, n = 0;
  final bien = ((r + 3) * _k).round();
  for (var y = _canh ~/ 2 - bien; y < _canh ~/ 2 + bien; y++) {
    for (var x = _canh ~/ 2 - bien; x < _canh ~/ 2 + bien; x++) {
      for (var c = 0; c < 4; c++) {
        final i = (y * _canh + x) * 4 + c;
        tong += (a[i] - b[i]).abs();
        n++;
      }
    }
  }
  return tong / n;
}

void main() {
  // Vẽ gộp từ tấm ảnh chung phải giống vẽ trực tiếp: sai ô, lệch tâm hay dính hình của ô bên cạnh đều làm số đo vọt lên.
  for (var i = 0; i <= soCap; i++) {
    final vanNang = i == soCap;
    final cap = vanNang ? 0 : i;
    testWidgets('vật ${vanNang ? 'vạn năng' : dsVatPham[cap].ten} trong tấm ảnh chung giống bản vẽ trực tiếp', (t) async {
      await t.runAsync(() async {
        final r = dsVatPham[cap].banKinh;
        final goc = await _diemAnh((c) => veVat(c, cap, _tam, r, vanNang: vanNang));
        final gop = await _diemAnh((c) => (LoVat(1)..them(cap, _tam, r, vanNang: vanNang)).ve(c));
        final don = await _diemAnh((c) => veVatNhanh(c, cap, _tam, r, vanNang: vanNang));
        expect(_lech(goc, gop, r), lessThan(4));
        expect(_lech(goc, don, r), lessThan(4));
      });
    });
  }

  testWidgets('xoay quanh đúng tâm: vật xoay không lệch chỗ', (t) async {
    await t.runAsync(() async {
      for (final goc in [0.7, math.pi / 2, math.pi]) {
        final r = dsVatPham[6].banKinh;
        final d = await _diemAnh((c) => (LoVat(1)..them(6, _tam, r, goc: goc)).ve(c));
        int mo(double x, double y) => d[((y * _k).round() * _canh + (x * _k).round()) * 4 + 3];
        for (var a = 0; a < 16; a++) {
          final h = Offset(math.cos(a * math.pi / 8), math.sin(a * math.pi / 8));
          expect(mo(_tam.dx + h.dx * (r - 1.5), _tam.dy + h.dy * (r - 1.5)), greaterThan(200));
          expect(mo(_tam.dx + h.dx * (r + 1.5), _tam.dy + h.dy * (r + 1.5)), lessThan(40));
        }
      }
    });
  });
}
