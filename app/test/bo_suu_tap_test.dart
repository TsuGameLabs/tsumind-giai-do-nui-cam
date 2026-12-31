import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/loi/bo_suu_tap.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_pham.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

void main() {
  test('giới thiệu đủ 10 cấp', () => expect(gioiThieuCap.length, dsVatPham.length));

  test('ghi nhận cấp mới, giữ qua lần mở lại, không hạ cấp', () async {
    final noi = NoiLuuBoNho();
    final b = BoSuuTap(noi);
    expect(b.capCaoNhat, -1);
    expect(await b.ghiNhan(3), isTrue);
    expect(await b.ghiNhan(2), isFalse);
    expect(b.daMo(3), isTrue);
    expect(b.daMo(4), isFalse);
    expect(BoSuuTap(noi).capCaoNhat, 3);
  });
}
