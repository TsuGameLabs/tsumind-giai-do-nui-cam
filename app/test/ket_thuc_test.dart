import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/man_choi.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/ve_bang.dart';
import 'package:hop_nhat_hinh_tron/loi/vi_hoa.dart';
import 'package:hop_nhat_hinh_tron/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

/// Cổng không gọi mạng (phiên bản sai khuôn), chỉ ghi lại lời báo bận/rảnh của màn chơi.
class _CongGhi extends CongCapNhat {
  _CongGhi(NoiLuu kho) : super(sanPham: thongTinGame.id, phienBan: '-', kho: kho, vanTayChinhThuc: '');
  final bao = <bool>[];
  Future<void> Function()? ghiVan;
  @override
  void datBan(Object chu, bool ban, {Future<void> Function()? ghi}) {
    bao.add(ban);
    ghiVan = ghi;
  }
}

void main() {
  testWidgets('giữ ván: bận từ lần thả đầu, Chơi lại thì rảnh; ghi ván dở đúng một lần', (t) async {
    final n = NoiLuuBoNho();
    CaiDat(n, thongTinGame.id).daXemHuongDan = true;
    final cong = _CongGhi(n);
    addTearDown(cong.dispose);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, cong: cong, manDau: (_) => const ManChoi(hatGiong: 4)));
    await t.pump(const Duration(milliseconds: 300));
    expect(cong.bao, everyElement(isFalse), reason: 'chưa thả thì khoá ngay được');
    final long = find.byKey(const ValueKey('long-khung'));
    await t.tapAt(t.getCenter(long));
    await t.pump();
    await t.pump();
    expect(cong.bao.last, isTrue);

    final van = (t.widget<CustomPaint>(long).painter! as VeBang).van..diem = 1234;
    final kyLuc = DichVuGame.cua(t.element(find.byType(ManChoi))).kyLuc;
    await cong.ghiVan!();
    await cong.ghiVan!();
    expect(kyLuc.top(0).map((k) => k.diem), [1234]);
    expect(van.ketThuc, isFalse);

    await t.tap(find.byTooltip('Tạm dừng'));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.text('Chơi lại'));
    await t.pump(const Duration(milliseconds: 500));
    expect(cong.bao.last, isFalse);
  });

  // Cổng cập nhật có thể gỡ màn chơi ngay sau khi thua: kỷ lục phải được ghi trước quãng chờ hộp kết quả.
  testWidgets('thua ván: kỷ lục ghi trước khi hộp kết quả hiện, hộp đóng mới rảnh, ván sau ghi riêng', (t) async {
    final n = NoiLuuBoNho();
    CaiDat(n, thongTinGame.id).daXemHuongDan = true;
    final cong = _CongGhi(n);
    addTearDown(cong.dispose);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, cong: cong, manDau: (_) => const ManChoi(hatGiong: 4)));
    await t.pump(const Duration(milliseconds: 300));
    final kyLuc = DichVuGame.cua(t.element(find.byType(ManChoi))).kyLuc;
    final van = (t.widget<CustomPaint>(find.byKey(const ValueKey('long-khung'))).painter! as VeBang).van;
    // Giữ một vật lơ lửng trên vạch: chắc chắn thua sau vài giây, không phụ thuộc may rủi của ván hay thông số vật lý.
    van.diem = 500;
    await t.tapAt(t.getCenter(find.byKey(const ValueKey('long-khung'))));
    var i = 0;
    while (kyLuc.tot(0) == null && i < 2000) {
      if (!van.ketThuc && van.bi.isNotEmpty) {
        van.bi.first
          ..y = 60
          ..vy = 0;
      }
      await t.pump(const Duration(milliseconds: 16));
      i++;
    }
    expect(kyLuc.tot(0), isNotNull, reason: 'chưa thua sau $i khung');
    expect(find.text('Chơi lại'), findsNothing);
    // Số Hoa trên màn chơi cập nhật ngay, trước khi hộp kết quả mở (không dồn hai việc vào một khung).
    await t.pump();
    expect(find.text('${ViHoa(n).hoa}'), findsOneWidget);
    expect(find.text('Chơi lại'), findsNothing);
    await t.pump(const Duration(milliseconds: 800));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Chơi lại'), findsOneWidget);
    expect(cong.bao.last, isTrue, reason: 'hộp kết quả còn mở thì chưa được khoá');
    final hoa = ViHoa(n).hoa;
    await cong.ghiVan!();
    expect(kyLuc.top(0), hasLength(1));
    expect(ViHoa(n).hoa, hoa);

    await t.tap(find.text('Chơi lại'));
    await t.pump(const Duration(milliseconds: 500));
    expect(cong.bao.last, isFalse);
    await t.tapAt(t.getCenter(find.byKey(const ValueKey('long-khung'))));
    await t.pump();
    await t.pump();
    expect(cong.bao.last, isTrue);
    (t.widget<CustomPaint>(find.byKey(const ValueKey('long-khung'))).painter! as VeBang).van.diem = 777;
    await cong.ghiVan!();
    expect(kyLuc.top(0).map((k) => k.diem), contains(777), reason: 'ván thứ hai có kết quả riêng');
  });
}
