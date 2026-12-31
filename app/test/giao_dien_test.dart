import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/man_choi.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/man_phu.dart';
import 'package:hop_nhat_hinh_tron/main.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

NoiLuuBoNho noiDaXemHuongDan() {
  final n = NoiLuuBoNho();
  CaiDat(n, thongTinGame.id).daXemHuongDan = true;
  return n;
}

void main() {
  testWidgets('màn chính hiện tên game và các nút', (t) async {
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManChinh()));
    await t.pumpAndSettle();
    expect(find.text('Hợp Nhất Hình Tròn'), findsOneWidget);
    expect(find.text('Chơi ngay'), findsOneWidget);
    expect(find.text('Lộ trình hợp thành'), findsOneWidget);
    expect(find.text('Kỷ lục'), findsOneWidget);
  });

  testWidgets('lộ trình hợp thành liệt kê vật phẩm', (t) async {
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManLoTrinh()));
    await t.pumpAndSettle();
    expect(find.text('1. Giọt Sương'), findsOneWidget);
  });

  testWidgets('màn chơi: thả vật, dùng Gió Bảy Núi trừ 5 Hoa, tạm dừng', (t) async {
    final n = noiDaXemHuongDan();
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChoi(hatGiong: 4)));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Điểm'), findsOneWidget);
    // Hoa: 15 khởi đầu + 5 thưởng ngày = 20
    expect(find.text('20'), findsOneWidget);
    await t.tapAt(const Offset(200, 300));
    await t.pump(const Duration(milliseconds: 800));
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(seconds: 1)); // chờ thông báo quà ngày tự tắt
    }
    await t.tap(find.bySemanticsLabel(RegExp('^Gió Bảy Núi')));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('15'), findsOneWidget);
    await t.tap(find.byTooltip('Tạm dừng'));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Tạm dừng'), findsOneWidget);
    await t.tap(find.text('Tiếp tục'));
    await t.pump(const Duration(milliseconds: 500));
  });
}
