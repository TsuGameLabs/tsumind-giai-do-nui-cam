import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/man_choi.dart';
import 'package:hop_nhat_hinh_tron/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

/// Mở màn chơi từ một màn khác để nút Quay lại có chỗ quay về.
Future<void> moManChoi(WidgetTester t) async {
  final n = NoiLuuBoNho();
  CaiDat(n, thongTinGame.id).daXemHuongDan = true;
  await t.pumpWidget(UngDungGame(
    thongTin: thongTinGame,
    noi: n,
    manDau: (_) => Builder(
      builder: (c) => TextButton(
        onPressed: () => Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => const ManChoi(hatGiong: 4))),
        child: const Text('mở'),
      ),
    ),
  ));
  await t.tap(find.text('mở'));
  await t.pump();
  await t.pump(const Duration(milliseconds: 800));
}

void main() {
  testWidgets('đã thả vật: nút Quay lại mở Tạm dừng, không bỏ ván', (t) async {
    await moManChoi(t);
    await t.tap(find.byKey(const ValueKey('long-khung')));
    await t.pump(const Duration(milliseconds: 100));
    await t.binding.handlePopRoute();
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Tiếp tục'), findsOneWidget);
    expect(find.byType(ManChoi), findsOneWidget);
    await t.tap(find.text('Về màn chính'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 800));
    expect(find.byType(ManChoi), findsNothing);
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('chưa thả vật nào: nút Quay lại về thẳng màn trước', (t) async {
    await moManChoi(t);
    await t.binding.handlePopRoute();
    await t.pump();
    await t.pump(const Duration(milliseconds: 800));
    expect(find.byType(ManChoi), findsNothing);
    await t.pump(const Duration(seconds: 5));
  });
}
