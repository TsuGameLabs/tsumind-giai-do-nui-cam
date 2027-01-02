import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/man_choi.dart';
import 'package:hop_nhat_hinh_tron/loi/vi_hoa.dart';
import 'package:hop_nhat_hinh_tron/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

Future<void> moMan(WidgetTester t, {required int hoa}) async {
  final n = NoiLuuBoNho();
  CaiDat(n, thongTinGame.id).daXemHuongDan = true;
  final vi = ViHoa(n);
  await vi.nhanThuongNgay(DateTime.now());
  await vi.hoanLai(hoa - vi.hoa);
  await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChoi(hatGiong: 4)));
  await t.pump(const Duration(milliseconds: 300));
}

Finder oHoa(int n) => find.bySemanticsLabel('Đang có $n Hoa Núi');

void main() {
  testWidgets('dùng công cụ: ô Hoa Núi đổi ngay khung sau, giá không đổi, hết 3 lượt thì báo trên nút', (t) async {
    await moMan(t, hoa: 40);
    expect(oHoa(40), findsOneWidget);
    expect(find.text('Giá 5'), findsNWidgets(3));
    for (final con in [35, 30, 25]) {
      await t.tap(find.text('Gió Bảy Núi'));
      await t.pump();
      expect(oHoa(con), findsOneWidget);
      await t.pump(const Duration(seconds: 1));
    }
    expect(find.text('Hết lượt'), findsNWidgets(3));
    await t.tap(find.text('Gió Bảy Núi'));
    await t.pump(const Duration(milliseconds: 300));
    expect(oHoa(25), findsOneWidget);
    expect(find.textContaining('Đã dùng hết 3 lần'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('không đủ Hoa: nút báo Thiếu Hoa và không trừ', (t) async {
    await moMan(t, hoa: 4);
    expect(find.text('Thiếu Hoa'), findsNWidgets(3));
    await t.tap(find.text('Nước Suối'));
    await t.pump(const Duration(milliseconds: 300));
    expect(oHoa(4), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('đang chờ chạm Gậy Tre mà dùng công cụ khác thì vẫn không quá 3 lượt', (t) async {
    await moMan(t, hoa: 40);
    await t.tapAt(const Offset(400, 300));
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Gậy Tre'));
    await t.pump();
    expect(find.text('Chạm vật'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await t.tap(find.text('Gió Bảy Núi'));
      await t.pump(const Duration(seconds: 1));
    }
    expect(oHoa(25), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('máy hẹp 320 dp, chữ phóng 2 lần: hàng công cụ không tràn', (t) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    await moMan(t, hoa: 20);
    expect(t.takeException(), isNull);
    expect(t.getSize(find.ancestor(of: find.text('Gậy Tre'), matching: find.byType(InkWell)).first).height, greaterThanOrEqualTo(48));
    await t.pump(const Duration(seconds: 5));
  });
}
