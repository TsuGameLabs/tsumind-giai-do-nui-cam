import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/loi/van_choi.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_ly.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_pham.dart';

/// Phần vật lòi ra ngoài lòng khung góc vuông; <= 0 là nằm trọn bên trong.
double phanLoi(double x, double y, double r) => math.max(r - x, math.max(x + r - beRongBang, y + r - chieuCaoBang));

void main() {
  for (final trai in [true, false]) {
    test('thả sát thành ${trai ? "trái" : "phải"}: mọi cấp luôn thấy trọn và nằm gọn đúng góc', () {
      for (var cap = 0; cap < soCap; cap++) {
        final r = dsVatPham[cap].banKinh;
        final the = ThePhysics();
        final b = Bi(id: 1, cap: cap, x: trai ? r : beRongBang - r, y: math.max(yThaVat, r), vy: 120);
        the.danhSach.add(b);
        for (var i = 0; i < 120 * 6; i++) {
          the.buoc();
          expect(phanLoi(b.x, b.y, b.banKinh), lessThan(1e-6), reason: 'cấp $cap bước $i');
        }
        // Góc vuông: thả sát thành thì nằm gọn đúng góc, không bị đẩy vào trong.
        expect(trai ? b.x : beRongBang - b.x, closeTo(r, 0.5), reason: 'cấp $cap phải nằm sát thành');
        expect(b.y, closeTo(yDayKhung(r), 0.5), reason: 'cấp $cap phải chạm đáy');
        expect(b.vx.abs() + b.vy.abs(), lessThan(2), reason: 'cấp $cap phải dừng');
      }
    });
  }

  test('đập ngang vào thành: nảy ngược vào trong, chậm hơn lúc tới và bị xoay', () {
    final the = ThePhysics();
    final b = Bi(id: 1, cap: 2, x: 100, y: 200, vx: -600, vy: 200);
    the.danhSach.add(b);
    while (b.vx < 0) {
      the.buoc();
    }
    expect(b.vx, inInclusiveRange(60, 300));
    expect(b.vGoc.abs(), greaterThan(1));
  });

  test('lăn trên đáy: chuyển từ trượt sang lăn không trượt rồi dừng', () {
    final the = ThePhysics();
    final b = Bi(id: 1, cap: 3, x: 120, y: chieuCaoBang - 38, vx: 300);
    the.danhSach.add(b);
    for (var i = 0; i < 60; i++) {
      the.buoc();
    }
    expect(b.vx, greaterThan(50));
    expect(b.vGoc * b.banKinh, closeTo(b.vx, 8));
    for (var i = 0; i < 120 * 6; i++) {
      the.buoc();
    }
    expect(b.vx.abs(), lessThan(2));
  });

  test('hợp nhất sát thành: vật mới lớn dần và không lòi ra ở bất kỳ bước nào', () {
    for (var cap = 0; cap < soCap - 1; cap++) {
      final r = dsVatPham[cap].banKinh;
      final v = VanChoi(hatGiong: 1);
      v.bi
        ..add(Bi(id: 900, cap: cap, x: r, y: 500))
        ..add(Bi(id: 901, cap: cap, x: r, y: 500 - 1.9 * r));
      for (var i = 0; i < 240; i++) {
        v.tien(buocMoPhong + 1e-9);
        for (final b in v.bi) {
          expect(phanLoi(b.x, b.y, b.banKinh), lessThan(1e-6), reason: 'cấp $cap bước $i');
        }
      }
      expect(v.bi.single.cap, cap + 1);
      expect(v.bi.single.banKinh, dsVatPham[cap + 1].banKinh);
    }
  });

  for (var hat = 0; hat < 12; hat++) {
    test('chồng vật nằm yên: không rung, không trôi (thế chồng $hat)', () {
      final r = math.Random(hat);
      final the = ThePhysics();
      for (var i = 0; i < 24; i++) {
        // Xen cấp để ít cặp cùng cấp chạm nhau (lớp vật lý không tự gộp).
        final bk = dsVatPham[i % 5].banKinh;
        the.danhSach.add(Bi(id: i, cap: i % 5, x: bk + r.nextDouble() * (beRongBang - 2 * bk), y: 60.0 + (i ~/ 5) * 130));
      }
      for (var i = 0; i < 120 * 12; i++) {
        the.buoc();
      }
      // Đo thứ người chơi nhìn thấy: trong 1 giây kế tiếp vật dịch bao nhiêu, và mỗi bước rung không quá nửa điểm ảnh
      // (màn hình khoảng 2 điểm ảnh một đơn vị). Vật bị chèn giữa hai vật nặng có thể còn rung dưới mức đó; vòng lặp nghỉ sẽ dừng hẳn nó.
      final truoc = [for (final b in the.danhSach) (b.x, b.y)];
      for (var i = 0; i < 120; i++) {
        the.buoc();
        for (final b in the.danhSach) {
          expect(math.max((b.x - b.xTruoc).abs(), (b.y - b.yTruoc).abs()), lessThan(0.25), reason: 'vật ${b.id} rung');
        }
      }
      for (final (i, b) in the.danhSach.indexed) {
        expect(math.max((b.x - truoc[i].$1).abs(), (b.y - truoc[i].$2).abs()), lessThan(0.5), reason: 'vật ${b.id} trôi');
        expect(phanLoi(b.x, b.y, b.banKinh), lessThan(1e-6));
      }
    });
  }

  test('vật trên dốc vẫn lăn xuống, không bị giữ lại', () {
    final the = ThePhysics();
    const goc = 15 * math.pi / 180;
    final to = Bi(id: 0, cap: 9, x: 240, y: 580);
    final nho = Bi(id: 1, cap: 0, x: 240 + 119.9 * math.sin(goc), y: 580 - 119.9 * math.cos(goc));
    the.danhSach.addAll([to, nho]);
    for (var i = 0; i < 240; i++) {
      the.buoc();
    }
    expect(nho.y, greaterThan(560));
  });

  test('yDayKhung là tâm vật khi nằm trên đáy', () {
    for (final v in dsVatPham) {
      expect(phanLoi(240, yDayKhung(v.banKinh), v.banKinh), closeTo(0, 1e-9));
    }
  });
}
