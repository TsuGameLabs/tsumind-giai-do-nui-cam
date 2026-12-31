import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/loi/van_choi.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_ly.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_pham.dart';
import 'package:hop_nhat_hinh_tron/loi/vi_hoa.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

void chay(VanChoi v, double giay) {
  for (var i = 0; i < giay * 60; i++) {
    v.tien(1 / 60);
  }
}

void main() {
  test('bảng 10 cấp: bán kính, điểm đúng đặc tả', () {
    expect(dsVatPham.length, 10);
    expect(dsVatPham.map((e) => e.banKinh), [20, 25, 31, 38, 46, 55, 65, 76, 88, 100]);
    expect(dsVatPham.map((e) => e.diem), [0, 2, 4, 8, 16, 32, 64, 128, 256, 512]);
    expect(trongSoTha, [40, 30, 20, 10]);
  });

  test('thả: có hồi 600 ms, không thả đúp', () {
    final v = VanChoi(hatGiong: 1);
    expect(v.tha(), isTrue);
    expect(v.tha(), isFalse);
    chay(v, 0.7);
    expect(v.thaDuoc, isTrue);
  });

  test('cùng hạt giống cho cùng chuỗi vật thả', () {
    final a = VanChoi(hatGiong: 7), b = VanChoi(hatGiong: 7);
    for (var i = 0; i < 10; i++) {
      expect(a.capDangCam, b.capDangCam);
      a.tha();
      b.tha();
      chay(a, 0.7);
      chay(b, 0.7);
    }
  });

  test('vị trí ngắm kẹp trong tường theo bán kính', () {
    final v = VanChoi(hatGiong: 2)..ngam(-50);
    expect(v.xNham, v.banKinhDangCam);
    v.ngam(9999);
    expect(v.xNham, beRongBang - v.banKinhDangCam);
  });

  test('hai vật cùng cấp chạm nhau thì hợp nhất đúng một lần, cộng điểm', () {
    final v = VanChoi(hatGiong: 3);
    final the = ThePhysics();
    expect(the.danhSach, isEmpty);
    v.bi
      ..add(Bi(id: 900, cap: 2, x: 200, y: 640))
      ..add(Bi(id: 901, cap: 2, x: 240, y: 640));
    chay(v, 0.5);
    final cap3 = v.bi.where((b) => b.cap == 3).toList();
    expect(cap3.length, 1);
    expect(v.bi.where((b) => b.cap == 2), isEmpty);
    expect(v.diem, dsVatPham[3].diem);
    expect(v.soLanGop, 1);
  });

  test('ba vật cùng cấp chạm cùng lúc: chỉ một cặp gộp (không gộp đúp)', () {
    final v = VanChoi(hatGiong: 3);
    v.bi
      ..add(Bi(id: 900, cap: 1, x: 200, y: 650))
      ..add(Bi(id: 901, cap: 1, x: 230, y: 650))
      ..add(Bi(id: 902, cap: 1, x: 215, y: 620));
    v.tien(buocMoPhong * 1.01);
    expect(v.bi.where((b) => b.cap == 2).length, 1);
    expect(v.bi.length, 2);
  });

  test('hai vật cấp cuối chạm nhau: biến mất, +1024', () {
    final v = VanChoi(hatGiong: 3);
    v.bi
      ..add(Bi(id: 900, cap: 9, x: 150, y: 580))
      ..add(Bi(id: 901, cap: 9, x: 330, y: 580));
    chay(v, 3);
    expect(v.bi.where((b) => b.cap == 9), isEmpty);
    expect(v.diem, diemHaiCapCuoi);
  });

  test('vạn năng gộp với vật khác cấp lên một cấp', () {
    final v = VanChoi(hatGiong: 3);
    v.bi
      ..add(Bi(id: 900, cap: 4, x: 200, y: 600))
      ..add(Bi(id: 901, cap: 0, x: 200, y: 540, vanNang: true));
    chay(v, 2);
    expect(v.bi.length, 1);
    expect(v.bi.single.cap, 5);
  });

  test('vật phẩm: đổi vật, vạn năng, gậy tre', () {
    final v = VanChoi(hatGiong: 5);
    expect(v.datVanNang(), isTrue);
    expect(v.vanNangDangCam, isTrue);
    v.tha();
    expect(v.bi.single.vanNang, isTrue);
    chay(v, 0.7);
    expect(v.doiVat(), isTrue);
    final w = VanChoi(hatGiong: 3);
    expect(w.datVanNang(), isTrue);
    expect(w.doiVat(), isFalse);
    expect(w.vanNangDangCam, isTrue);
    final id = v.bi.single.id;
    expect(v.xoaBi(id), isTrue);
    expect(v.bi, isEmpty);
    expect(v.xoaBi(id), isFalse);
  });

  test('vật nằm trên vạch quá 2,5 s thì thua; ân hạn không tính', () {
    final v = VanChoi(hatGiong: 9);
    final b = Bi(id: 800, cap: 3, x: 240, y: 80)..anHan = 1.0;
    v.bi.add(b);
    void giu() {
      b
        ..y = 80
        ..vy = 0
        ..vx = 0;
      v.tien(buocMoPhong + 1e-9);
    }

    for (var i = 0; i < 120; i++) {
      giu();
    }
    expect(v.mucNguy, 0, reason: 'còn ân hạn 1 s');
    for (var i = 0; i < 120; i++) {
      giu();
    }
    expect(v.ketThuc, isFalse);
    expect(v.mucNguy, greaterThan(0.3));
    for (var i = 0; i < 200 && !v.ketThuc; i++) {
      giu();
    }
    expect(v.ketThuc, isTrue);
    expect(v.laySuKien().any((e) => e.loai == LoaiSuKien.thua), isTrue);
  });

  test('mô phỏng dài: không NaN, mọi vật nằm trong bảng', () {
    final v = VanChoi(hatGiong: 11);
    for (var i = 0; i < 40 && !v.ketThuc; i++) {
      v.ngam(30.0 + (i * 53) % 420);
      v.tha();
      chay(v, 0.8);
    }
    for (final b in v.bi) {
      expect(b.x.isFinite && b.y.isFinite, isTrue);
      expect(b.x, inInclusiveRange(b.banKinh - 0.5, beRongBang - b.banKinh + 0.5));
      expect(b.y, lessThanOrEqualTo(chieuCaoBang - b.banKinh + 0.5));
    }
  });

  test('sao theo điểm', () {
    expect([saoTheoDiem(0), saoTheoDiem(2000), saoTheoDiem(5000), saoTheoDiem(9000)], [0, 1, 2, 3]);
  });

  group('ví Hoa Núi', () {
    test('khởi đầu 15, tiêu 5, thưởng cuối ván, thưởng ngày một lần', () async {
      final noi = NoiLuuBoNho();
      final vi = ViHoa(noi);
      expect(vi.hoa, 15);
      expect(await vi.tieu(), isTrue);
      expect(vi.hoa, 10);
      expect(hoaCuoiVan(399), 0);
      expect(hoaCuoiVan(850), 2);
      expect(hoaCuoiVan(999999), 20);
      final ngay = DateTime(2026, 12, 31);
      expect(await vi.nhanThuongNgay(ngay), 5);
      expect(await vi.nhanThuongNgay(ngay), 0);
      expect(ViHoa(noi).hoa, 15);
      expect(await vi.tieu(100), isFalse);
    });
  });
}
