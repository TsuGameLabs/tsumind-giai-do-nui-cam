import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/ve_bang.dart';
import 'package:hop_nhat_hinh_tron/loi/van_choi.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_pham.dart';

const double _le = 40; // vùng ngoài lòng khung để thấy phần vẽ tràn

void main() {
  // Lòng khung góc vuông phải kín màu tới tận bốn góc, và hiệu ứng ở góc không được vẽ tràn ra thành khung.
  for (final dangXoa in [false, true]) {
    testWidgets('lòng khung vuông góc, hiệu ứng ở sát góc không tràn ra ngoài (xoá: $dangXoa)', (t) async {
      await t.runAsync(() async {
        final tick = ValueNotifier(0);
        final hieuUng = [
          for (final cap in [3, 7]) HieuUng(dsVatPham[cap].banKinh, chieuCaoBang - dsVatPham[cap].banKinh, '+8', cap)..tuoi = 0.3,
        ];
        final rec = PictureRecorder();
        VeBang(van: VanChoi(hatGiong: 1), hieuUng: hieuUng, dangXoa: dangXoa, tick: tick, giamChuyenDong: false)
            .paint(Canvas(rec)..translate(_le, _le), const Size(beRongBang, chieuCaoBang));
        final anh = await rec.endRecording().toImage((beRongBang + 2 * _le).round(), (chieuCaoBang + 2 * _le).round());
        final Uint8List d = (await anh.toByteData())!.buffer.asUint8List();
        int duc(num x, num y) => d[((y + _le).floor() * anh.width + (x + _le).floor()) * 4 + 3];
        const w = beRongBang, h = chieuCaoBang;
        for (final (x, y) in [(-3, h - 3), (3, h + 3), (-3, h + 3), (-3, h / 2), (w + 3, h / 2), (w / 2, -3)]) {
          expect(duc(x, y), 0, reason: 'điểm ($x, $y) nằm ngoài lòng khung');
        }
        for (final (x, y) in [(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1), (w / 2, h / 2)]) {
          expect(duc(x, y), 255, reason: 'điểm ($x, $y) nằm trong lòng khung');
        }
        anh.dispose();
        tick.dispose();
      });
    });
  }
}
