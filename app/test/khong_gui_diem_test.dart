import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dang_nhap_google/dang_nhap_google.dart';
import 'package:dang_nhap_google/src/kho_drive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/man_choi.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/ve_bang.dart';
import 'package:hop_nhat_hinh_tron/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

// ADR-0072 mục 2.7 của bộ quy ước: cổng quét tên miền không thấy hết mọi lối gửi, nên trò chơi phải tự có phép thử rằng điểm không đi đâu.

class _CongTat extends CongCapNhat {
  _CongTat(NoiLuu kho) : super(sanPham: thongTinGame.id, phienBan: '-', kho: kho, vanTayChinhThuc: '');
}

/// Mở bất kỳ kết nối HTTP nào ngoài lớp Google cũng bị ghi lại.
class _GhiMang extends HttpOverrides {
  int mo = 0;
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    mo++;
    throw const SocketException('test không có mạng');
  }
}

class _Quyen implements CapQuyen {
  int goi = 0;
  @override
  Future<String?> layThe({required bool hoi}) async {
    goi++;
    return 'the';
  }

  @override
  Future<void> boThe(String the) async => goi++;
  @override
  Future<void> dangXuat() async => goi++;
}

void main() {
  late _GhiMang mang;
  late _Quyen quyen;
  late List<Uri> toi;
  late List<String> gui;
  late NoiLuuBoNho may;
  late PhienChoi phien;

  // Gọi trong thân test, không ở setUp: Future tạo ngoài vùng giờ giả của testWidgets thì chờ mãi không xong.
  void dung() {
    mang = _GhiMang();
    quyen = _Quyen();
    toi = [];
    gui = [];
    may = NoiLuuBoNho();
    String? tep;
    phien = PhienChoi(
      goc: may,
      idGame: thongTinGame.id,
      kho: khoTienDo,
      cach: CachDangNhapGoogle(
        idGame: thongTinGame.id,
        quyen: quyen,
        sanSang: true,
        goi: (cach, u, dau, than) async {
          toi.add(u);
          TraLoi tra(String s) => (ma: 200, than: utf8.encode(s));
          if (cach == 'GET') {
            if (u.queryParameters['alt'] == 'media') return tra(tep!);
            return tra(jsonEncode({'files': [if (tep != null) {'id': 'x'}]}));
          }
          final s = utf8.decode(than ?? Uint8List(0));
          gui.add(s);
          tep = cach == 'PATCH' ? s : s.split('\r\n').firstWhere((d) => d.startsWith('{"v"'));
          return tra('{"id":"x"}');
        },
      ),
    );
  }

  Future<void> choiToiThua(WidgetTester t) async {
    final cu = HttpOverrides.current;
    HttpOverrides.global = mang;
    addTearDown(() => HttpOverrides.global = cu);
    CaiDat(may, thongTinGame.id).daXemHuongDan = true;
    final cong = _CongTat(may);
    addTearDown(cong.dispose);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: may, cong: cong, phien: phien, manDau: (_) => const ManChoi(hatGiong: 4)));
    await t.pump(const Duration(milliseconds: 300));
    final long = find.byKey(const ValueKey('long-khung'));
    final kyLuc = DichVuGame.cua(t.element(find.byType(ManChoi))).kyLuc;
    final van = (t.widget<CustomPaint>(long).painter! as VeBang).van..diem = 500;
    await t.tapAt(t.getCenter(long));
    for (var i = 0; kyLuc.tot(0) == null && i < 2000; i++) {
      if (!van.ketThuc && van.bi.isNotEmpty) {
        van.bi.first
          ..y = 60
          ..vy = 0;
      }
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(kyLuc.tot(0), isNotNull);
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Chơi lại'), findsOneWidget);
  }

  testWidgets('khách chơi hết ván: không mở kết nối nào, không gọi Google', (t) async {
    dung();
    await phien.chonKhach();
    await choiToiThua(t);
    expect(mang.mo, 0);
    expect(quyen.goi, 0);
    expect(toi, isEmpty);
  });

  testWidgets('có tài khoản: điểm chỉ vào tệp riêng ở Google Drive của người chơi', (t) async {
    dung();
    await phien.dangNhap(hoiGhep: () async => false, hoiKho: (_) async => (ma: null));
    await choiToiThua(t);
    await phien.saoLuu();
    expect(mang.mo, 0);
    expect(gui.any((s) => s.contains('"diem":')), isTrue, reason: 'phép thử phải thấy được lượt gửi thật');
    expect({for (final u in toi) '${u.scheme}://${u.host}'}, {'https://www.googleapis.com'});
    expect(toi.every((u) => u.path.startsWith('/drive/v3/files') || u.path.startsWith('/upload/drive/v3/files')), isTrue);
    expect(toi.any((u) => u.query.contains('diem')), isFalse);
  });

  test('mã của trò chơi không tự mở kết nối mạng', () {
    final lo = RegExp(r'HttpClient|WebSocket|Socket\b|RawDatagram|package:http/|package:dio/|goiHttps');
    final tep = Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')).toList();
    expect(tep, isNotEmpty);
    expect([for (final f in tep) if (lo.hasMatch(f.readAsStringSync())) f.path], isEmpty);
  });
}
