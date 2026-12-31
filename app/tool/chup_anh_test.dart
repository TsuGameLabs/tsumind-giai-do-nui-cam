// Ảnh chụp app cho trang giới thiệu - KHÔNG phải test CI (nằm ngoài test/).
// Dùng: flutter test --update-goldens tool/chup_anh_test.dart  -> tool/anh/*.png
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/man_choi.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/man_phu.dart';
import 'package:hop_nhat_hinh_tron/loi/bo_suu_tap.dart';
import 'package:hop_nhat_hinh_tron/loi/vi_hoa.dart';
import 'package:hop_nhat_hinh_tron/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import 'phong_chup.dart';

void main() {
  setUpAll(() async {
    await napPhong();
    // Bộ phát âm thanh không có trong môi trường test.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global/events'), (_) async => null);
  });

  Future<void> moMan(WidgetTester t, Widget man, {bool toi = false, double chu = 1, Size co = const Size(1080, 2340), double dpr = 2.625}) async {
    t.view.physicalSize = co;
    t.view.devicePixelRatio = dpr;
    t.platformDispatcher.textScaleFactorTestValue = chu;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    final n = NoiLuuBoNho();
    CaiDat(n, thongTinGame.id)
      ..daXemHuongDan = true
      ..cheDoSang = toi ? CheDoSang.toi : CheDoSang.sang;
    await BoSuuTap(n).ghiNhan(6);
    await ViHoa(n).nhanThuongNgay(DateTime.now()); // không hiện thông báo quà trên ảnh
    await SoKyLuc(n, thongTinGame.id).ghi(0, KetQuaLuot(diem: 5540, sao: 2, giay: 420, luot: 180, ngay: DateTime(2027)));
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => man));
    await t.pump(const Duration(milliseconds: 500));
  }

  Future<void> choi(WidgetTester t, {int luot = 110}) async {
    final o = t.getRect(find.byType(Scaffold).last);
    const cot = [0.12, 0.3, 0.2, 0.42, 0.15, 0.6, 0.28, 0.82];
    for (var i = 0; i < luot; i++) {
      await t.tapAt(Offset(o.left + o.width * cot[i % cot.length], o.top + o.height * 0.45));
      for (var k = 0; k < 55; k++) {
        await t.pump(const Duration(milliseconds: 16));
      }
    }
    // Chờ chữ điểm bay tan hết: chữ vẽ bằng TextPainter không có phông trong môi trường test.
    for (var k = 0; k < 220; k++) {
      await t.pump(const Duration(milliseconds: 16));
    }
  }

  testWidgets('1-man-chinh', (t) async {
    await moMan(t, const ManChinh());
    await choAnh(t);
    await chup(t, 'anh/1-man-chinh.png');
  });
  testWidgets('2-dang-choi', (t) async {
    await moMan(t, const ManChoi(hatGiong: 7));
    await choi(t);
    await chup(t, 'anh/2-dang-choi.png');
  });
  testWidgets('3-lo-trinh', (t) async {
    await moMan(t, const ManLoTrinh());
    await chup(t, 'anh/3-lo-trinh.png');
  });
  testWidgets('4-dang-choi-toi', (t) async {
    await moMan(t, const ManChoi(hatGiong: 11), toi: true);
    await choi(t, luot: 45);
    await chup(t, 'anh/4-dang-choi-toi.png');
  });
  // Ảnh rà soát, không đưa lên trang.
  testWidgets('rs chinh-chu-2', (t) async {
    await moMan(t, const ManChinh(), chu: 2, co: const Size(750, 1334), dpr: 2);
    await choAnh(t);
    await chup(t, 'anh/ra-soat/chinh-chu-2.png');
  });
  testWidgets('rs choi-nho', (t) async {
    await moMan(t, const ManChoi(hatGiong: 7), co: const Size(640, 1136), dpr: 2);
    await choi(t, luot: 30);
    await chup(t, 'anh/ra-soat/choi-nho.png');
  });
}

/// Chụp có bóng đổ thật (flutter test mặc định vẽ bóng thành khối đen).
Future<void> chup(WidgetTester t, String tep) async {
  debugDisableShadows = false;
  void veLai(RenderObject o) {
    o.markNeedsPaint();
    o.visitChildren(veLai);
  }

  veLai(t.binding.renderViews.first);
  await t.pump();
  await expectLater(find.byType(UngDungGame), matchesGoldenFile(tep));
  debugDisableShadows = true;
}
