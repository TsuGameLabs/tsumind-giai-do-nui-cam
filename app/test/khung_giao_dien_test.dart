import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/man_choi.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/ve_bang.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_pham.dart';
import 'package:hop_nhat_hinh_tron/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

void main() {
  testWidgets('thành khung nằm ngoài lòng bảng, chạm mép ngắm đúng sát thành', (t) async {
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 2.8125;
    addTearDown(t.view.reset);
    final n = NoiLuuBoNho();
    CaiDat(n, thongTinGame.id).daXemHuongDan = true;
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChoi(hatGiong: 4)));
    await t.pump(const Duration(milliseconds: 300));
    final long = find.byKey(const ValueKey('long-khung'));
    final r = t.getRect(long);
    final ngoai = t.getRect(find.ancestor(of: long, matching: find.byType(DecoratedBox)).first);
    expect(r.width / r.height, closeTo(beRongBang / chieuCaoBang, 1e-6));
    expect(ngoai.left, closeTo(r.left - beDayKhung, 1e-6));
    expect(ngoai.right, closeTo(r.right + beDayKhung, 1e-6));
    expect(ngoai.bottom, closeTo(r.bottom + beDayKhung, 1e-6));
    // Không lớp nào vẽ đè lên lòng bảng.
    for (final d in t.widgetList<DecoratedBox>(find.ancestor(of: long, matching: find.byType(DecoratedBox)))) {
      expect(d.position, DecorationPosition.background);
    }
    final van = (t.widget<CustomPaint>(long).painter! as VeBang).van;
    final k = r.width / beRongBang;
    await t.tapAt(Offset(r.left + 200 * k, r.top + 300));
    // Vật thả lệch tay tối đa 4 đơn vị so với chỗ ngắm.
    expect(van.bi.single.x, closeTo(200, 4));
    await t.pump(const Duration(milliseconds: 16));
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    await t.tapAt(Offset(ngoai.left + 1, r.top + 300));
    expect(van.bi.last.x, closeTo(van.bi.last.banKinhDu, 4));
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('máy hẹp 320 dp: tên trò chơi hiện trọn trên thanh tiêu đề', (t) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final n = NoiLuuBoNho();
    CaiDat(n, thongTinGame.id).daXemHuongDan = true;
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChoi(hatGiong: 4)));
    await t.pump(const Duration(milliseconds: 300));
    final ten = find.descendant(of: find.byType(AppBar), matching: find.text(thongTinGame.ten));
    final chu = t.renderObject<RenderParagraph>(find.descendant(of: ten, matching: find.byType(RichText)));
    expect(chu.size.width, greaterThanOrEqualTo(chu.getMaxIntrinsicWidth(double.infinity)));
    expect(t.getRect(ten).right, lessThanOrEqualTo(t.getRect(find.byTooltip('Tắt nhạc nền')).left));
    await t.pump(const Duration(seconds: 1));
  });
}
