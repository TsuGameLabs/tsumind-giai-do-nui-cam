import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/man_choi.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/ve_bang.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_ly.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_pham.dart';
import 'package:hop_nhat_hinh_tron/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

void main() {
  testWidgets('bảng nghỉ: gỡ vật dưới thì vật trên rơi; kéo ngắm vẫn tính giờ, tạm dừng thì không', (t) async {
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

    // Đồng hồ nghỉ đo giờ thật, nên phải chờ thật.
    void choThat() => sleep(const Duration(milliseconds: 100));

    // Hai vật khác cấp chồng lên nhau.
    final day = Bi(id: 901, cap: 4, x: 200, y: 600), tren = Bi(id: 902, cap: 2, x: 200, y: 480);
    van.bi.addAll([day, tren]);
    await chay(8);
    expect(t.binding.hasScheduledFrame, isFalse);
    expect(tren.y, lessThan(day.y - 20), reason: 'vật mồi phải nằm trên vật kia');

    final yTren = tren.y;
    await t.tap(find.bySemanticsLabel(RegExp('^Gậy Tre')));
    await t.pump();
    final k = t.getSize(bang).width / beRongBang;
    await t.tapAt(t.getTopLeft(bang) + Offset(day.x * k, day.y * k));
    await chay(1);
    expect(van.bi, [tren]);
    expect(tren.y, greaterThan(yTren + 20), reason: 'vòng lặp phải chạy lại để vật trên rơi');
    await chay(7);
    expect(t.binding.hasScheduledFrame, isFalse);

    final truoc = van.thoiGian;
    final tay = await t.startGesture(t.getCenter(bang));
    for (var i = 0; i < 10; i++) {
      await tay.moveBy(Offset(i.isEven ? 30 : -30, 0));
      await chay(0.4);
      expect(t.binding.hasScheduledFrame, isFalse, reason: 'ngừng kéo thì nghỉ lại');
      choThat();
    }
    await tay.moveBy(const Offset(30, 0));
    await t.pump();
    // Mười lần vẽ nối khoảng 0,3 giây, cộng mười lần nghỉ 0,1 giây giờ thật.
    expect(van.thoiGian - truoc, greaterThan(3.9), reason: 'giờ kéo ngắm không được mất');
    await tay.cancel();
    await chay(1);

    await t.tap(find.byTooltip('Tạm dừng'));
    final luc = van.thoiGian;
    await chay(1);
    for (var i = 0; i < 5; i++) {
      choThat();
    }
    expect(van.thoiGian, luc, reason: 'tạm dừng không tính giờ');
    await t.tap(find.text('Tiếp tục'));
    await chay(8);
    expect(t.binding.hasScheduledFrame, isFalse);

    await chay(1);
  });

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
    for (var i = 0; i < 20; i++) {
      await chay(0.1);
      expect(dangVe(), isTrue, reason: 'đang kéo thì vẽ liền mạch, không nghỉ giữa hai nấc');
      await tay.moveBy(Offset(i.isEven ? 4 : -4, 0));
    }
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
