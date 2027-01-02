import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/loi/bo_suu_tap.dart';
import 'package:hop_nhat_hinh_tron/loi/vi_hoa.dart';
import 'package:hop_nhat_hinh_tron/main.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

Map<String, Object?> vi(int hoa, int lan, [String ngay = '']) => {'hoa': hoa, 'ngay_thuong': ngay, 'lan': lan};

void main() {
  test('Hoa Núi: bản đổi nhiều lần hơn thắng dù ít Hoa hơn, nên Hoa đã tiêu không quay lại', () {
    final a = vi(5, 9, '2027-01-02'), b = vi(50, 3, '2027-01-01');
    expect(ViHoa.ghep(a, b), a);
    expect(ViHoa.ghep(b, a), a);
    expect(ViHoa.ghep(a, a), a);
    expect(ViHoa.ghep(vi(5, 3), vi(8, 3, '2027-01-01')), vi(8, 3, '2027-01-01'));
  });

  test('Hoa Núi: bản 1.0.1 chưa có số lần đổi vẫn đọc và ghép được', () async {
    final n = NoiLuuBoNho();
    await KhoLuu(noi: n, tienTo: ViHoa.kho.tienTo, phienBan: 1).ghi({'hoa': 40, 'ngay_thuong': '2027-01-01'});
    final v = ViHoa(n);
    expect(v.hoa, 40);
    await v.tieu();
    final d = KhoLuu(noi: n, tienTo: ViHoa.kho.tienTo, phienBan: 1).doc();
    expect(d, vi(35, 1, '2027-01-01'));
  });

  test('bản sao lưu có trường sai thì ném lỗi, không đoán', () {
    for (final xau in [
      vi(-1, 0),
      vi(1, -1),
      vi(2000000000, 0),
      vi(1, 0, 'hôm qua'),
      {'hoa': '5'},
    ]) {
      expect(() => ViHoa.ghep(vi(1, 1), xau), throwsFormatException);
    }
    expect(() => BoSuuTap.ghep({'cap_cao_nhat': 2}, {'cap_cao_nhat': 99}), throwsFormatException);
  });

  test('bộ sưu tập lấy cấp cao hơn', () {
    expect(BoSuuTap.ghep({'cap_cao_nhat': 2}, {'cap_cao_nhat': 7}), {'cap_cao_nhat': 7});
    expect(BoSuuTap.ghep({'cap_cao_nhat': 7}, {}), {'cap_cao_nhat': 7});
  });

  test('danh sách kho khớp nơi trò chơi thật sự ghi', () async {
    final n = NoiLuuBoNho();
    await SoKyLuc(n, thongTinGame.id).ghi(0, KetQuaLuot(diem: 9, sao: 1, giay: 1, luot: 1, ngay: DateTime(2027)));
    await ViHoa(n).hoanLai();
    await BoSuuTap(n).ghiNhan(3);
    expect(khoTienDo.map((k) => k.khoa).toSet(), n.du.keys.toSet());
  });
}
