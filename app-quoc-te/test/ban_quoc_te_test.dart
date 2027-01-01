// Chạy: flutter test --dart-define=TSU_BAN_QUOC_TE=true
import 'dart:io';

import 'package:dew_to_peak/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/man_phu.dart';
import 'package:hop_nhat_hinh_tron/loi/bo_suu_tap.dart';
import 'package:hop_nhat_hinh_tron/loi/tai_nguyen.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_pham.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

final chuViet = RegExp('[ăâđêôơưàáảãạằắẳẵặầấẩẫậèéẻẽẹềếểễệìíỉĩịòóỏõọồốổỗộờớởỡợùúủũụừứửữựỳýỷỹỵ]', caseSensitive: false);

void main() {
  const t = thongTinBanQuocTe;

  test('dựng đúng cờ bản quốc tế', () => expect(banQuocTe, isTrue, reason: 'thiếu --dart-define=TSU_BAN_QUOC_TE=true'));

  test('phienBan khớp pubspec', () {
    expect(File('pubspec.yaml').readAsStringSync(), contains('\nversion: ${t.phienBan}+'));
  });

  test('tên, hướng dẫn, vật phẩm không còn tiếng Việt', () {
    expect(t.trangWeb, isNull);
    expect(gioiThieuCap, hasLength(dsVatPham.length));
    for (final c in [t.ten, t.moTa, for (final (a, b, _) in t.cachChoi) '$a $b', ...gioiThieuCap, for (final v in dsVatPham) v.tenHienThi]) {
      expect(chuViet.hasMatch(c), isFalse, reason: c);
    }
  });

  testWidgets('tài nguyên của gói trò chơi có trong app', (_) async {
    for (final tep in ['logo.png', 'vat_pham.webp', 'am_thanh/nen_1.ogg']) {
      expect((await rootBundle.load('$gocTaiNguyen/$tep')).lengthInBytes, greaterThan(0), reason: tep);
    }
  });

  testWidgets('màn chính, cài đặt, giới thiệu, lộ trình chỉ có tiếng Anh', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    void kiem() {
      for (final w in tester.widgetList<Text>(find.byType(Text))) {
        final c = w.data ?? w.textSpan?.toPlainText() ?? '';
        expect(chuViet.hasMatch(c), isFalse, reason: c);
      }
    }

    await tester.pumpWidget(UngDungGame(thongTin: t, noi: NoiLuuBoNho(), manDau: (_) => const ManChinh()));
    await tester.pumpAndSettle();
    expect(find.text('Dew to Peak'), findsWidgets);
    kiem();
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    for (final man in <Widget>[const ManCaiDat(), const ManGioiThieu(), const ManLoTrinh(), const ManKyLuc()]) {
      nav.push(MaterialPageRoute<void>(builder: (_) => man)).ignore();
      await tester.pumpAndSettle();
      kiem();
      nav.pop();
      await tester.pumpAndSettle();
    }
  });
}
