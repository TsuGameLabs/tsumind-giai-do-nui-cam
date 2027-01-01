import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_ly.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_pham.dart';

/// Thả vật cấp [ca] rơi với tốc độ [v] trúng vật cấp [cb] nằm yên giữa không trung, tâm lệch [lech] lần tổng bán kính.
/// Trả về hai vật ngay sau bước va chạm, cùng vận tốc vật rơi ngay trước va chạm (đã gồm trọng lực của bước).
/// [ho] là khe hở ban đầu, [xoay] là tốc độ xoay sẵn của vật rơi.
(Bi, Bi) vaCham(int ca, int cb, {double v = 1000, double lech = 0.5, double ho = 2, double xoay = 0}) {
  final ra = dsVatPham[ca].banKinh, rb = dsVatPham[cb].banKinh, tong = ra + rb;
  final b = Bi(id: 0, cap: cb, x: 240, y: 450);
  final a = Bi(id: 1, cap: ca, x: 240 + lech * tong, y: 450 - tong * math.sqrt(1 - lech * lech) - ho, vy: v)..vGoc = xoay;
  final the = ThePhysics()..danhSach.addAll([b, a]);
  for (var i = 0; i < 3 && b.vy < 40; i++) {
    the.buoc();
  }
  return (a, b);
}

double khoi(Bi b) => b.khoiLuong;

void main() {
  test('rơi lệch bên nào thì văng sang bên đó, vật bị trúng dạt sang bên kia', () {
    for (final l in [0.2, 0.5, 0.8]) {
      final (a, b) = vaCham(3, 4, lech: l);
      final (a2, b2) = vaCham(3, 4, lech: -l);
      expect(a.vx, greaterThan(50));
      expect(b.vx, lessThan(-30));
      expect(a2.vx, closeTo(-a.vx, 1e-6));
      expect(b2.vx, closeTo(-b.vx, 1e-6));
      expect(a.vGoc, greaterThan(0), reason: 'văng sang phải thì lăn theo chiều kim đồng hồ');
      expect(b.vGoc, greaterThan(0), reason: 'ma sát tại điểm chạm xoay cả hai vật cùng chiều');
    }
  });

  test('rơi càng nhanh thì cả hai vật văng càng nhanh', () {
    final (a1, b1) = vaCham(3, 4, v: 400);
    final (a2, b2) = vaCham(3, 4, v: 800);
    final (a3, b3) = vaCham(3, 4, v: 1300);
    expect(a2.vx / a1.vx, closeTo(2, .35));
    expect(a3.vx, greaterThan(a2.vx * 1.4));
    expect(b2.vx / b1.vx, closeTo(2, .35));
    expect(b3.vx, lessThan(b2.vx * 1.4));
  });

  test('vật rơi càng lớn thì vật bị trúng văng càng mạnh, vật rơi nhỏ thì bật lại nhiều hơn', () {
    final ngang = [for (final c in [0, 2, 5, 8]) vaCham(c, 4).$2.vx.abs()];
    for (var i = 1; i < ngang.length; i++) {
      expect(ngang[i], greaterThan(ngang[i - 1] * 1.2), reason: '$ngang');
    }
    expect(vaCham(0, 8, lech: .1).$1.vy, lessThan(0), reason: 'vật nhỏ nảy lên khỏi vật lớn');
    expect(vaCham(8, 0, lech: .1).$1.vy, greaterThan(700), reason: 'vật lớn gần như không chậm lại');
  });

  test('góc va chạm quyết định hướng: trúng giữa thì ít dạt, trúng mép thì lướt qua và còn giữ tốc độ rơi', () {
    final (giua, _) = vaCham(3, 4, lech: 0.05);
    final (lech, _) = vaCham(3, 4, lech: 0.5);
    final (mep, bMep) = vaCham(3, 4, lech: 0.95);
    expect(giua.vx.abs(), lessThan(lech.vx * .3));
    expect(mep.vy, greaterThan(800));
    expect(bMep.vy, lessThan(lech.vy.abs() + 400));
  });

  test('hướng văng không phụ thuộc lúc bước mô phỏng bắt gặp va chạm', () {
    for (final l in [0.3, 0.6, 0.9]) {
      final ngang = [for (var p = 0; p < 20; p++) vaCham(4, 5, v: 1300, lech: l, ho: .5 + p * .5).$1.vx];
      final be = ngang.reduce(math.min), lon = ngang.reduce(math.max);
      expect(lon / be, lessThan(1.02), reason: 'lệch $l: $ngang');
    }
  });

  test('cú va mạnh chỉ đổi xoay bằng ma sát, không bị cản lăn hãm thêm', () {
    // Quả cầu đặc: ma sát đổi vận tốc mặt do xoay gấp 2,5 lần vận tốc ngang.
    final (a, _) = vaCham(4, 5, lech: 0, xoay: 30);
    expect((30 - a.vGoc) * a.banKinh, closeTo(2.5 * a.vx.abs(), a.vx.abs() * .1));
    final r = dsVatPham[4].banKinh;
    final n = Bi(id: 0, cap: 4, x: 240, y: yDayKhung(r) - 2, vy: 1000)..vGoc = 30;
    (ThePhysics()..danhSach.add(n)).buoc();
    expect(n.vy, lessThan(0), reason: 'đã chạm đáy');
    expect((30 - n.vGoc) * r, closeTo(2.5 * n.vx.abs(), n.vx.abs() * .1));
  });

  test('bảo toàn động lượng và không tự sinh năng lượng ở mọi cỡ, góc, tốc độ', () {
    for (var ca = 0; ca < soCap; ca++) {
      for (var cb = 0; cb < soCap; cb++) {
        if (ca == cb) continue;
        for (final l in [0.0, 0.3, 0.7, 0.95]) {
          for (final v in [200.0, 700.0, 1300.0]) {
            final ra = dsVatPham[ca].banKinh, rb = dsVatPham[cb].banKinh, tong = ra + rb;
            final b = Bi(id: 0, cap: cb, x: 240, y: 350);
            // Hai vật vừa lấn nhẹ nên va ngay ở bước đầu, xa thành khung.
            final lt = tong > 150 ? l * .3 : l;
            final a = Bi(id: 1, cap: ca, x: 240 + lt * (tong - 1), y: 0, vy: v);
            final dx = a.x - b.x;
            a.y = 350 - math.sqrt((tong - 1) * (tong - 1) - dx * dx);
            if (a.y < ra || a.x + ra > beRongBang) continue;
            final the = ThePhysics()..danhSach.addAll([b, a]);
            final g = 1900 * buocMoPhong, k = 1 - .15 * buocMoPhong;
            final va = (v + g) * k, vb = g * k;
            final py = khoi(a) * va + khoi(b) * vb, e = .5 * khoi(a) * va * va + .5 * khoi(b) * vb * vb;
            the.buoc();
            final nhan = '$ca rơi trúng $cb, lệch $lt, tốc độ $v';
            expect(khoi(a) * a.vx + khoi(b) * b.vx, closeTo(0, py * 1e-3), reason: nhan);
            expect(khoi(a) * a.vy + khoi(b) * b.vy, closeTo(py, py * 1e-3), reason: nhan);
            double dong(Bi q) => .5 * khoi(q) * (q.vx * q.vx + q.vy * q.vy + .4 * q.banKinh * q.banKinh * q.vGoc * q.vGoc);
            expect(dong(a) + dong(b), lessThan(e * 1.001), reason: nhan);
          }
        }
      }
    }
  });

  test('trúng lệch thì vật nằm đáy lăn đi thấy rõ, vật rơi lăn xa rồi cả hai dừng hẳn', () {
    for (final (ca, cb) in [(3, 4), (6, 4), (8, 2)]) {
      final ra = dsVatPham[ca].banKinh, rb = dsVatPham[cb].banKinh;
      final b = Bi(id: 0, cap: cb, x: 200, y: yDayKhung(rb));
      final a = Bi(id: 1, cap: ca, x: 200 + .6 * (ra + rb), y: ra + 10, vy: 120);
      final the = ThePhysics()..danhSach.addAll([b, a]);
      final xa = a.x;
      var xaNhat = 0.0, daB = 0.0;
      for (var i = 0; i < 120 * 12; i++) {
        the.buoc();
        xaNhat = math.max(xaNhat, (a.x - xa).abs());
        daB = math.max(daB, (b.x - 200).abs());
      }
      expect(daB, greaterThan(rb * .5), reason: 'cấp $ca trúng cấp $cb');
      expect(xaNhat, greaterThan(60));
      expect(a.vx.abs() + b.vx.abs(), lessThan(2));
    }
  });

  test('vật đặt trên sườn 10 độ của vật lớn thì tự lăn xuống, không đứng kẹt', () {
    for (var cap = 0; cap < 4; cap++) {
      final r = dsVatPham[cap].banKinh, d = 100 + r - .1, goc = 10 * math.pi / 180;
      final n = Bi(id: 1, cap: cap, x: 240 + d * math.sin(goc), y: 580 - d * math.cos(goc));
      final the = ThePhysics()..danhSach.addAll([Bi(id: 0, cap: 9, x: 240, y: 580), n]);
      for (var i = 0; i < 240; i++) {
        the.buoc();
      }
      expect(n.y, greaterThan(560), reason: 'cấp $cap');
    }
  });
}
