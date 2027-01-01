import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/man_choi.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/ve_bang.dart';
import 'package:hop_nhat_hinh_tron/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

void main() {
  testWidgets('mọi vật nằm yên thì thôi vẽ; chạm, ngắm, tạm dừng rồi chơi tiếp đều chạy lại', (t) async {
    final n = NoiLuuBoNho();
    CaiDat(n, thongTinGame.id).daXemHuongDan = true;
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChoi(hatGiong: 4)));
    final bang = find.byKey(const ValueKey('long-khung'));
    final van = (t.widget<CustomPaint>(bang).painter! as VeBang).van;
    Future<void> chay(double giay) async {
      for (var i = 0; i < giay * 60; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
    }

    bool dangVe() => t.binding.hasScheduledFrame;

    await chay(6);
    expect(dangVe(), isFalse, reason: 'bảng trống, chưa ai chạm');

    await t.tap(bang);
    expect(dangVe(), isTrue, reason: 'vừa thả');
    await chay(1);
    final y = van.bi.single.y;
    expect(y, greaterThan(300), reason: 'vật phải rơi thật sau khi vòng lặp chạy lại');
    await chay(6);
    expect(dangVe(), isFalse, reason: 'vật đã lắng');

    // Kéo để ngắm: vật đang cầm phải đi theo tay.
    final tay = await t.startGesture(t.getCenter(bang));
    await tay.moveBy(const Offset(60, 0));
    await tay.moveBy(const Offset(20, 0));
    expect(dangVe(), isTrue, reason: 'đang ngắm');
    await chay(0.1);
    await tay.up();
    expect(van.bi.length, 2);

    // Tạm dừng khi vật còn đang rơi, chơi tiếp thì vật rơi tiếp.
    await chay(0.1);
    final giuaChung = van.bi.last.y;
    await t.tap(find.byTooltip('Tạm dừng'));
    await chay(1);
    expect(van.bi.last.y, closeTo(giuaChung, 30));
    await t.tap(find.text('Tiếp tục'));
    await chay(1.5);
    expect(van.bi.last.y, greaterThan(giuaChung + 100));

    await chay(8);
    expect(dangVe(), isFalse);
    await t.tap(find.byTooltip('Tạm dừng'));
    await chay(1);
    await t.tap(find.text('Chơi lại'));
    await chay(1);
    final vanMoi = (t.widget<CustomPaint>(bang).painter! as VeBang).van;
    expect(vanMoi.bi, isEmpty);
    await t.tap(bang);
    await chay(1);
    expect(vanMoi.bi.single.y, greaterThan(300), reason: 'ván mới phải chạy');
    await chay(1);
  });
}
