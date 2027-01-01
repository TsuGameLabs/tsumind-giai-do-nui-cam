import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/man_choi.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/ve_bang.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_ly.dart';
import 'package:hop_nhat_hinh_tron/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

void main() {
  // Cổng cập nhật có thể gỡ màn chơi ngay sau khi thua: kỷ lục phải được ghi trước quãng chờ hộp kết quả.
  testWidgets('thua ván: kỷ lục ghi trước khi hộp kết quả hiện', (t) async {
    final n = NoiLuuBoNho();
    CaiDat(n, thongTinGame.id).daXemHuongDan = true;
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChoi(hatGiong: 4)));
    await t.pump(const Duration(milliseconds: 300));
    final kyLuc = DichVuGame.cua(t.element(find.byType(ManChoi))).kyLuc;
    final van = (t.widget<CustomPaint>(find.byKey(const ValueKey('long-khung'))).painter! as VeBang).van;
    // Xếp sẵn một chồng xen kẽ hai cấp lớn (không hợp nhất được) cao quá vạch: thua sau vài giây, không phụ thuộc may rủi của ván.
    await t.tapAt(t.getCenter(find.byKey(const ValueKey('long-khung'))));
    for (var h = 0; h < 12; h++) {
      for (var c = 0; c < 3; c++) {
        van.bi.add(Bi(id: 1000 + h * 3 + c, cap: 5 + (h + c) % 3, x: 80.0 + 160 * c, y: 60.0 + 50 * h));
      }
    }
    var i = 0;
    while (kyLuc.tot(0) == null && i < 2000) {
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
