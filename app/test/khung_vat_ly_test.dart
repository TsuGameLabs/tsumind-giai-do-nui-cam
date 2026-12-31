import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/loi/van_choi.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_ly.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_pham.dart';

/// Phần vật lòi ra ngoài lòng khung (kể cả góc bo); <= 0 là nằm trọn bên trong.
double phanLoi(double x, double y, double r) {
  var loi = math.max(r - x, math.max(x + r - beRongBang, y + r - chieuCaoBang));
  if (y > chieuCaoBang - boGocDay && (x < boGocDay || x > beRongBang - boGocDay) && r < boGocDay) {
    final cx = x < boGocDay ? boGocDay : beRongBang - boGocDay;
    final dx = x - cx, dy = y - (chieuCaoBang - boGocDay);
    loi = math.max(loi, math.sqrt(dx * dx + dy * dy) + r - boGocDay);
  }
  return loi;
}

void main() {
  for (final trai in [true, false]) {
    test('thả sát thành ${trai ? "trái" : "phải"}: mọi cấp luôn thấy trọn, vật nhỏ lăn vào trong', () {
      for (var cap = 0; cap < soCap; cap++) {
        final r = dsVatPham[cap].banKinh;
        final the = ThePhysics();
        final b = Bi(id: 1, cap: cap, x: trai ? r : beRongBang - r, y: math.max(yThaVat, r), vy: 120);
        the.danhSach.add(b);
        for (var i = 0; i < 120 * 6; i++) {
          the.buoc();
          expect(phanLoi(b.x, b.y, b.banKinh), lessThan(1e-6), reason: 'cấp $cap bước $i');
        }
        final cach = (trai ? b.x : beRongBang - b.x) - r;
        if (r < boGocDay - 20) {
          expect(cach, greaterThan(boGocDay - r), reason: 'cấp $cap phải lăn khỏi góc bo');
          expect(trai ? b.goc : -b.goc, greaterThan(0.5), reason: 'cấp $cap lăn chứ không trượt');
        }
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

  test('chồng vật nằm yên: không rung, không tự xoay', () {
    final the = ThePhysics();
    for (var i = 0; i < 24; i++) {
      // Xen cấp để không có cặp nào gộp ở tầng luật (lớp vật lý không tự gộp).
      the.danhSach.add(Bi(id: i, cap: i % 5, x: 60.0 + (i * 97) % 360, y: 60.0 + (i ~/ 6) * 110));
    }
    for (var i = 0; i < 120 * 12; i++) {
      the.buoc();
    }
    // Đo thứ người chơi nhìn thấy: trong 1 giây kế tiếp vật dịch bao nhiêu, và mỗi bước có rung không.
    final truoc = [for (final b in the.danhSach) (b.x, b.y)];
    for (var i = 0; i < 120; i++) {
      the.buoc();
      for (final b in the.danhSach) {
        expect(math.max((b.x - b.xTruoc).abs(), (b.y - b.yTruoc).abs()), lessThan(0.1), reason: 'vật ${b.id} rung');
      }
    }
    for (final (i, b) in the.danhSach.indexed) {
      expect(math.max((b.x - truoc[i].$1).abs(), (b.y - truoc[i].$2).abs()), lessThan(1), reason: 'vật ${b.id} trôi');
      expect(phanLoi(b.x, b.y, b.banKinh), lessThan(1e-6));
    }
  });

  test('yDayKhung khớp chỗ vật thật sự nằm', () {
    expect(yDayKhung(240, 20), chieuCaoBang - 20);
    expect(phanLoi(20.5, yDayKhung(20.5, 20), 20), closeTo(0, 1e-6));
    expect(yDayKhung(100, 100), chieuCaoBang - 100);
  });
}
