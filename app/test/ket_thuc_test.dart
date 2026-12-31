import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/man_choi.dart';
import 'package:hop_nhat_hinh_tron/main.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

void main() {
  // Cổng cập nhật có thể gỡ màn chơi ngay sau khi thua: kỷ lục phải được ghi trước quãng chờ hộp kết quả.
  testWidgets('thua ván: kỷ lục ghi trước khi hộp kết quả hiện', (t) async {
    final n = NoiLuuBoNho();
    CaiDat(n, thongTinGame.id).daXemHuongDan = true;
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChoi(hatGiong: 4)));
    await t.pump(const Duration(milliseconds: 300));
    final kyLuc = DichVuGame.cua(t.element(find.byType(ManChoi))).kyLuc;
    var i = 0;
    while (kyLuc.tot(0) == null && i < 20000) {
      if (i % 30 == 0) await t.tapAt(Offset(300 + 50.0 * (i ~/ 30 % 5), 300));
      await t.pump(const Duration(milliseconds: 16));
      i++;
    }
    expect(kyLuc.tot(0), isNotNull, reason: 'chưa thua sau $i khung');
    expect(find.text('Chơi lại'), findsNothing);
    await t.pump(const Duration(milliseconds: 800));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Chơi lại'), findsOneWidget);
  });
}
