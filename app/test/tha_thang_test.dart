import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/loi/van_choi.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_pham.dart';

void _cho(VanChoi v, double giay) {
  for (var t = 0.0; t < giay; t += 1 / 60) {
    v.tien(1 / 60);
  }
}

void main() {
  test('thả mãi một chỗ thì vật lăn xuống, không dựng thành cột', () {
    for (final x in [beRongBang / 2, 0.0, beRongBang]) {
      for (var hat = 1; hat <= 20; hat++) {
        final v = VanChoi(hatGiong: hat);
        for (var i = 0; i < 8; i++) {
          v.ngam(x);
          expect(v.tha(), isTrue);
          _cho(v, 1.2);
        }
        _cho(v, 3);
        final ngang = [for (final b in v.bi) b.x]..sort();
        expect(ngang.last - ngang.first, greaterThan(30), reason: 'x=$x hạt $hat: $ngang');
        for (final b in v.bi) {
          expect(b.x, inInclusiveRange(b.banKinh - .01, beRongBang - b.banKinh + .01));
        }
      }
    }
  });

  test('cùng hạt giống thì lệch như nhau', () {
    List<(double, double)> chay() {
      final v = VanChoi(hatGiong: 7);
      for (var i = 0; i < 4; i++) {
        v.tha();
        _cho(v, 1);
      }
      return [for (final b in v.bi) (b.x, b.y)];
    }

    expect(chay(), chay());
  });
}
