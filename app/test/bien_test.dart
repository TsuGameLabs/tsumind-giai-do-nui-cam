import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/loi/van_choi.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_ly.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_pham.dart';

void chay(VanChoi v, double giay) {
  for (var i = 0; i < giay * 60; i++) {
    v.tien(1 / 60);
  }
}

void main() {
  test('hợp nhất sát tường trái: vật mới nằm trọn trong bảng', () {
    final v = VanChoi(hatGiong: 5);
    v.bi
      ..add(Bi(id: 900, cap: 5, x: 56, y: 620))
      ..add(Bi(id: 901, cap: 5, x: 112, y: 620));
    chay(v, 0.5);
    final moi = v.bi.where((b) => b.cap == 6).toList();
    expect(moi.length, 1);
    expect(moi.first.x - moi.first.banKinh, greaterThanOrEqualTo(-0.001));
  });

  test('hợp nhất sát tường phải: vật mới nằm trọn trong bảng', () {
    final v = VanChoi(hatGiong: 5);
    v.bi
      ..add(Bi(id: 900, cap: 6, x: beRongBang - 66, y: 600))
      ..add(Bi(id: 901, cap: 6, x: beRongBang - 130, y: 600));
    chay(v, 0.5);
    final moi = v.bi.where((b) => b.cap == 7).toList();
    expect(moi.length, 1);
    expect(moi.first.x + moi.first.banKinh, lessThanOrEqualTo(beRongBang + 0.001));
  });

  test('hai vật cấp cuối chạm nhau: biến mất, cộng điểm thưởng, có sự kiện', () {
    final v = VanChoi(hatGiong: 6);
    v.bi
      ..add(Bi(id: 900, cap: soCap - 1, x: 150, y: 570))
      ..add(Bi(id: 901, cap: soCap - 1, x: 340, y: 570));
    chay(v, 3);
    expect(v.bi.where((b) => b.cap == soCap - 1), isEmpty);
    expect(v.diem, diemHaiCapCuoi);
    expect(v.laySuKien().any((e) => e.loai == LoaiSuKien.haiCapCuoi), isTrue);
  });

  test('thả vật cấp cao nhất từ trên cao không xuyên đáy, không ra ngoài bảng', () {
    final v = VanChoi(hatGiong: 8);
    v.bi.add(Bi(id: 900, cap: soCap - 1, x: 240, y: yThaVat, vy: 1500));
    chay(v, 3);
    final b = v.bi.single;
    expect(b.y + b.banKinh, lessThanOrEqualTo(chieuCaoBang + 0.001));
    expect(b.x - b.banKinh, greaterThanOrEqualTo(-0.001));
  });

  test('chồng nhiều vật: không vật nào lọt ra ngoài bảng, mô phỏng hữu hạn', () {
    final v = VanChoi(hatGiong: 9);
    for (var i = 0; i < 40 && !v.ketThuc; i++) {
      v.ngam(30.0 + (i * 97) % 420);
      v.tha();
      chay(v, 0.7);
    }
    for (final b in v.bi) {
      expect(b.x.isFinite && b.y.isFinite, isTrue);
      expect(b.x, inInclusiveRange(-0.5, beRongBang + 0.5));
      expect(b.y, lessThanOrEqualTo(chieuCaoBang + 0.5));
    }
  });

  test('vật vạn năng không gộp được với vật cấp cuối', () {
    final v = VanChoi(hatGiong: 10);
    v.bi
      ..add(Bi(id: 900, cap: soCap - 1, x: 200, y: 560))
      ..add(Bi(id: 901, cap: 0, x: 260, y: 560, vanNang: true));
    chay(v, 0.5);
    expect(v.bi.length, 2);
  });
}
