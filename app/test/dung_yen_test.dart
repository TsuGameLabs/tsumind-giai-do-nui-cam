import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/loi/van_choi.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_ly.dart';

void main() {
  test('vật đã nằm yên thì không tự xoay tại chỗ', () {
    final v = VanChoi(hatGiong: 1);
    for (var i = 0; i < 40 && !v.ketThuc; i++) {
      v.ngam(40.0 + (i * 137) % 400);
      v.tha();
      for (var j = 0; j < 84; j++) {
        v.tien(buocMoPhong);
      }
    }
    for (var j = 0; j < 20 * 120; j++) {
      v.tien(buocMoPhong);
    }
    expect(v.ketThuc, isFalse, reason: 'ván thua thì vật bất động, phép thử mất nghĩa');
    expect(v.bi.length, greaterThan(5));
    final truoc = {for (final b in v.bi) b.id: (b.x, b.y, b.goc)};
    for (var j = 0; j < 120; j++) {
      v.tien(buocMoPhong);
    }
    for (final b in v.bi) {
      final (x, y, goc) = truoc[b.id]!;
      final doi = (b.x - x).abs() + (b.y - y).abs();
      // Lăn thì mép xoay đi đôi với quãng dời; xoay mà không dời là lỗi.
      expect((b.goc - goc).abs() * b.banKinh, lessThan(0.3 + 3 * doi), reason: 'vật ${b.id} cấp ${b.cap}');
    }
  });

  test('vật trở về đúng chỗ cũ nhưng còn đà thì chưa phải đứng yên', () {
    final b = Bi(id: 1, cap: 3, x: 100, y: 500);
    expect(b.yenTuMoc(), isFalse, reason: 'vật mới chưa có mốc');
    expect(b.yenTuMoc(), isTrue);
    b.xTruoc = b.x - 0.2;
    expect(b.yenTuMoc(), isFalse, reason: 'đang lăn 24 đơn vị/giây');
  });

  test('đứng yên chỉ bật khi mọi vật đã lắng, và tắt ngay khi bảng đổi', () {
    final v = VanChoi(hatGiong: 3);
    void chay(double giay) {
      for (var j = 0; j < giay * 120; j++) {
        v.tien(buocMoPhong);
      }
    }

    v.tha();
    expect(v.dungYen, isFalse);
    chay(0.3);
    expect(v.dungYen, isFalse, reason: 'vật đang rơi');
    chay(6);
    expect(v.dungYen, isTrue);
    final t = v.thoiGian;
    v.nghi(2);
    expect(v.thoiGian, closeTo(t + 2, 1e-9));
    v.xoaBi(v.bi.single.id);
    expect(v.dungYen, isFalse, reason: 'vừa gỡ một vật');
    chay(1.1);
    v.tha();
    expect(v.dungYen, isFalse, reason: 'vừa thả vật mới');
  });
}
