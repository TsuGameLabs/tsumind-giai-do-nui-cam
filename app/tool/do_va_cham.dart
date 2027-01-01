// ignore_for_file: avoid_print
// Đo phản ứng khi vật rơi trúng vật khác, so với công thức va chạm vật rắn: `dart run tool/do_va_cham.dart`.
import 'dart:math' as math;

import 'package:hop_nhat_hinh_tron/loi/vat_ly.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_pham.dart';

String s(double v) => v.toStringAsFixed(0).padLeft(6);

double tA = 0, tA2 = 0, tB = 0, tW = 0;

void main(List<String> a) {
  if (a.isNotEmpty) {
    pCanLan = double.parse(a[0]); pCham = double.parse(a[1]); pBam = double.parse(a[2]); pNay = double.parse(a[3]); pMu = double.parse(a[4]); pLap = int.parse(a[5]); pGiu = int.parse(a[6]); pBamDap = double.parse(a[7]);
  }
  print('Thả vật A rơi trúng vật B nằm ở đáy, lệch tâm = f x (rA + rB). Tốc độ: đơn vị/giây.');
  print(' A  B    f | trước |  A ngay sau: ngang  dọc  mép xoay | B ngang | sau 0,5 s: A ngang  B ngang | quãng lăn A   B');
  for (final (ca, cb) in [(0, 4), (3, 4), (3, 7), (6, 4), (6, 7), (8, 2), (2, 9)]) {
    for (final f in [0.1, 0.3, 0.6]) {
      final ra = dsVatPham[ca].banKinh, rb = dsVatPham[cb].banKinh;
      final the = ThePhysics();
      // Khung hẹp hơn quãng lăn nên đặt B sát bên trái, A lệch phải.
      final b = Bi(id: 0, cap: cb, x: rb + 60, y: yDayKhung(rb));
      final a = Bi(id: 1, cap: ca, x: rb + 60 + f * (ra + rb), y: math.max(ra, yThaVat), vy: 120);
      the.danhSach.addAll([b, a]);
      var truoc = 0.0;
      while (true) {
        final v = a.vy;
        the.buoc();
        if (a.vy < v - 1) {
          truoc = v;
          break;
        }
      }
      final (vx, vy, w, bx) = (a.vx, a.vy, a.vGoc * ra, b.vx);
      final xa = a.x, xb = b.x;
      for (var i = 0; i < 60; i++) {
        the.buoc();
      }
      final (vx2, bx2) = (a.vx, b.vx);
      var da = (a.x - xa).abs(), db = (b.x - xb).abs();
      for (var i = 0; i < 480; i++) {
        the.buoc();
        da = math.max(da, (a.x - xa).abs());
        db = math.max(db, (b.x - xb).abs());
      }
      tA += vx.abs() / 21; tA2 += vx2.abs() / 21; tB += bx.abs() / 21; tW += w.abs() / 21;
      print('${ca + 1}'.padLeft(2) + '${cb + 1}'.padLeft(3) + '  ${f.toStringAsFixed(1)} |${s(truoc)} |${' ' * 14}${s(vx)}${s(vy)}${s(w)}    |${s(bx)}  |${' ' * 9}${s(vx2)} ${s(bx2)}       |${s(da)}${s(db)}');
    }
  }
  print('TB: A ngang ${s(tA)}, sau 0,5 s ${s(tA2)}, mép xoay ${s(tW)}, B ngang ${s(tB)}');
  print('Lăn trên dốc (vật cấp 1-4 đặt đứng yên trên vật cấp 10, lệch góc): giây tới khi chạm đáy; "-" là kẹt.');
  for (final cap in [0, 1, 2, 3]) {
    final dong = StringBuffer(' cấp ${cap + 1}:');
    for (final g in [2, 4, 6, 8, 10, 15, 25]) {
      final r = dsVatPham[cap].banKinh, goc = g * math.pi / 180, d = 100 + r - 0.1;
      final the = ThePhysics();
      final n = Bi(id: 1, cap: cap, x: 240 + d * math.sin(goc), y: 580 - d * math.cos(goc));
      the.danhSach.addAll([Bi(id: 0, cap: 9, x: 240, y: 580), n]);
      var t = 0;
      while (t < 600 && n.y < 560) {
        the.buoc();
        t++;
      }
      dong.write('  $g°=${t >= 600 ? '-' : (t / 120).toStringAsFixed(2)}');
    }
    print(dong);
  }
}
