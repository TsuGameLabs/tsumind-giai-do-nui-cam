import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

class DriveGia implements KhoDamMay {
  String? du;
  bool matMang = false;
  int goi = 0;
  Completer<void>? cho;

  Future<void> _vao() async {
    goi++;
    await cho?.future;
    if (matMang) throw Exception('mất mạng');
  }

  @override
  Future<String?> doc() async {
    await _vao();
    return du;
  }

  @override
  Future<void> ghi(String n) async {
    await _vao();
    du = n;
  }

  @override
  Future<void> xoa() async {
    await _vao();
    du = null;
  }
}

class CachGia implements CachDangNhap {
  CachGia(this.drive, {this.sanSang = true});
  DriveGia drive;
  bool tuChoi = false, loiThuHoi = false;
  final viec = <String>[];
  @override
  final bool sanSang;
  @override
  Future<KhoDamMay?> moKho({required bool hoi}) async {
    viec.add('mo:$hoi');
    return tuChoi ? null : drive;
  }

  @override
  Future<void> dangXuat() async => viec.add('xuat');
  @override
  Future<void> thuHoi() async => loiThuHoi ? throw Exception('mất mạng') : viec.add('thu-hoi');
}

Map<String, Object?> ghepSo(Map<String, Object?> a, Map<String, Object?> b) {
  int so(Map<String, Object?> m) => switch (m['so']) {
    null => 0,
    final int n when n >= 0 && n < 1000 => n,
    _ => throw const FormatException('so'),
  };
  return {'so': so(a) > so(b) ? so(a) : so(b)};
}

final ds = [
  const KhoTienDo(tienTo: 'g.ky-luc', phienBan: 1, ghep: SoKyLuc.ghep),
  const KhoTienDo(tienTo: 'g.suu-tap', phienBan: 1, ghep: ghepSo),
];

KetQuaLuot luot(int diem, [int giay = 10]) => KetQuaLuot(diem: diem, sao: 1, giay: giay, luot: 1, ngay: DateTime(2027));

void main() {
  late NoiLuuBoNho may;
  late DriveGia drive;
  late CachGia cach;
  PhienChoi phien([NoiLuuBoNho? n, CachGia? c]) => PhienChoi(goc: n ?? may, idGame: 'g', kho: ds, cach: c ?? cach);
  SoKyLuc so(PhienChoi p) => SoKyLuc(p.noi, 'g', coTaiKhoan: p.coTaiKhoan);
  List<int> diem(PhienChoi p) => [for (final k in so(p).top(0)) k.diem];
  Future<bool> khongGhep() async => false;
  Future<bool> coGhep() async => true;

  setUp(() {
    may = NoiLuuBoNho();
    drive = DriveGia();
    cach = CachGia(drive);
  });

  group('Khách', () {
    test('không có lượt gọi nào tới lối đăng nhập, kể cả mở app và xong ván', () async {
      final p = phien();
      await p.moApp();
      await p.chonKhach();
      await p.trongVan(() => so(p).ghi(0, luot(5)));
      await p.saoLuu(chuDong: true);
      await phien().moApp();
      await p.xoaTrenMay();
      expect(cach.viec, isEmpty);
      expect(drive.goi, 0);
    });

    test('dữ liệu của bản app trước (chưa có lối vào) vẫn là của khách', () async {
      await SoKyLuc(may, 'g').ghi(0, luot(7));
      final p = phien();
      expect(p.loiVao, LoiVao.chuaChon);
      await p.chonKhach();
      expect(diem(phien()), [7]);
      expect(phien().loiVao, LoiVao.khach);
    });
  });

  group('Đăng nhập', () {
    test('từ chối quyền, mất mạng, bản hỏng: vẫn như cũ, không mất gì', () async {
      await SoKyLuc(may, 'g').ghi(0, luot(7));
      final p = phien();
      final truoc = Map.of(may.du);
      cach.tuChoi = true;
      expect(await p.dangNhap(hoiGhep: coGhep), KetQuaDangNhap.tuChoi);
      cach.tuChoi = false;
      drive.matMang = true;
      expect(await p.dangNhap(hoiGhep: coGhep), KetQuaDangNhap.loi);
      drive
        ..matMang = false
        ..du = 'hỏng';
      expect(await p.dangNhap(hoiGhep: coGhep), KetQuaDangNhap.khongDocDuoc);
      expect(drive.du, 'hỏng');
      expect(may.du, truoc);
      expect(p.loiVao, LoiVao.chuaChon);
    });

    test('không đồng ý ghép thì tài khoản bắt đầu trống, bản khách còn nguyên', () async {
      await SoKyLuc(may, 'g').ghi(0, luot(7));
      final p = phien();
      expect(await p.dangNhap(hoiGhep: khongGhep), KetQuaDangNhap.xong);
      expect(diem(p), isEmpty);
      await p.dangXuat();
      expect(diem(p), [7]);
      expect(cach.viec.last, 'xuat');
    });

    test('ghép thì ván khách không có dấu tài khoản, ván sau khi đăng nhập thì có; dấu sống qua sao lưu', () async {
      await SoKyLuc(may, 'g').ghi(0, luot(7));
      final p = phien();
      await p.dangNhap(hoiGhep: coGhep);
      await p.trongVan(() => so(p).ghi(0, luot(9)));
      await p.saoLuu();
      final m2 = NoiLuuBoNho();
      final p2 = phien(m2, CachGia(drive));
      await p2.dangNhap(hoiGhep: khongGhep);
      expect([for (final k in so(p2).top(0)) (k.diem, k.coTaiKhoan)], [(9, true), (7, false)]);
    });

    test('tài khoản khác không trộn dữ liệu, đăng xuất không biến thành của khách', () async {
      final p = phien();
      await p.dangNhap(hoiGhep: khongGhep);
      await so(p).ghi(0, luot(100));
      await p.saoLuu();
      await p.dangXuat();
      expect(diem(p), isEmpty);
      expect(p.khachCoDuLieu, isFalse);
      cach.drive = DriveGia();
      await p.dangNhap(hoiGhep: coGhep);
      expect(diem(p), isEmpty);
      await p.dangXuat();
      cach.drive = drive;
      await p.dangNhap(hoiGhep: coGhep);
      expect(diem(p), [100]);
    });

    test('Drive bỗng là của tài khoản khác: không ghi, không trộn', () async {
      final p = phien();
      await p.dangNhap(hoiGhep: khongGhep);
      await so(p).ghi(0, luot(100));
      final la = DriveGia();
      await phien(NoiLuuBoNho(), CachGia(la)).dangNhap(hoiGhep: khongGhep);
      final truoc = la.du;
      cach.drive = la;
      expect(await p.saoLuu(), isFalse);
      expect(la.du, truoc);
      expect(p.loiLanCuoi, isTrue);
      await expectLater(p.xoaBanTrenDrive(), throwsStateError);
      expect(la.du, truoc);
    });
  });

  group('Sao lưu', () {
    test('hai máy cùng chơi lúc mất mạng: ghép đủ, chạy lại không đổi', () async {
      final p = phien();
      await p.dangNhap(hoiGhep: khongGhep);
      final p2 = phien(NoiLuuBoNho(), CachGia(drive));
      await p2.dangNhap(hoiGhep: khongGhep);
      await so(p).ghi(0, luot(10));
      await so(p2).ghi(0, luot(20));
      await p.saoLuu();
      await p2.saoLuu();
      await p.saoLuu();
      expect(diem(p), [20, 10]);
      expect(diem(p2), [20, 10]);
      final d = drive.du, n = p.doi;
      await p.saoLuu();
      expect((drive.du, p.doi), (d, n));
    });

    test('đang trong ván thì không ghép xen vào; xong ván mới ghép', () async {
      final p = phien();
      await p.dangNhap(hoiGhep: khongGhep);
      final p2 = phien(NoiLuuBoNho(), CachGia(drive));
      await p2.dangNhap(hoiGhep: khongGhep);
      await so(p2).ghi(0, luot(20));
      await p2.saoLuu();
      drive.cho = Completer();
      final dang = p.saoLuu();
      final het = Completer<void>();
      final van = p.trongVan(() => het.future);
      drive.cho!.complete();
      drive.cho = null;
      expect(await dang, isFalse, reason: 'chưa sao lưu thì không báo là đã sao lưu');
      expect(diem(p), isEmpty);
      het.complete();
      await van;
      await p.saoLuu();
      expect(diem(p), [20]);
    });

    test('bản trên Drive hỏng, sai khoảng, hay từ app mới hơn: giữ máy, không ghi đè', () async {
      final p = phien();
      await p.dangNhap(hoiGhep: khongGhep);
      await so(p).ghi(0, luot(10));
      await p.saoLuu();
      final tot = jsonDecode(drive.du!) as Map<String, Object?>;
      final truoc = Map.of(may.du);
      for (final sua in <Object?>[
        {...tot, 'v': 99},
        {...tot, 'game': 'khac'},
        {...tot, 'kho': {'g.moi': {'v': 1, 'du': <String, Object?>{}}}},
        {...tot, 'kho': {'g.suu-tap': {'v': 1, 'du': {'so': -1}}}},
        {...tot, 'kho': {'g.suu-tap': {'v': 2, 'du': {'so': 1}}}},
        {...tot, 'kho': {'g.ky-luc': {'v': 1, 'du': {'cap': {'0': [1]}}}}},
        {...tot, 'rac': 'x' * BanSaoLuu.toiDaKyTu},
        [1],
      ]) {
        final xau = jsonEncode(sua);
        drive.du = xau;
        expect(await p.saoLuu(), isFalse);
        expect(drive.du, xau);
        expect(may.du, truoc);
      }
    });

    test('bản sao lưu không mang cài đặt, định danh hay khoá ngoài danh sách', () async {
      final p = phien();
      await p.dangNhap(hoiGhep: khongGhep);
      CaiDat(p.noi, 'g').rung = false;
      await so(p).ghi(0, luot(10));
      await p.saoLuu();
      final d = jsonDecode(drive.du!) as Map<String, Object?>;
      expect(d.keys.toSet(), {'v', 'game', 'ma', 'kho'});
      expect((d['kho']! as Map).keys, ['g.ky-luc']);
      expect(CaiDat(may, 'g').rung, isFalse, reason: 'cài đặt dùng chung máy');
    });
  });

  group('Ba việc xoá và ngắt', () {
    late PhienChoi p;
    setUp(() async {
      await SoKyLuc(may, 'g').ghi(0, luot(3));
      p = phien();
      await p.dangNhap(hoiGhep: khongGhep);
      await so(p).ghi(0, luot(10));
      await p.saoLuu();
    });

    test('xoá bản trên Drive: máy còn, không tự tạo lại ở máy này lẫn máy khác', () async {
      final p2 = phien(NoiLuuBoNho(), CachGia(drive));
      await p2.dangNhap(hoiGhep: khongGhep);
      await p.xoaBanTrenDrive();
      expect(drive.du, isNull);
      await p.saoLuu();
      await phien().moApp();
      await p2.saoLuu();
      expect(drive.du, isNull);
      expect(p2.tamNgung, isTrue);
      expect(diem(p), [10]);
      expect(await p.saoLuu(chuDong: true), isTrue);
      expect(drive.du, isNotNull);
      expect(p.tamNgung, isFalse);
    });

    test('xoá lỗi thì ném ra, không báo là đã xoá', () async {
      drive.matMang = true;
      await expectLater(p.xoaBanTrenDrive(), throwsException);
      expect(p.tamNgung, isFalse);
    });

    test('bản hỏng vẫn xoá được', () async {
      drive.du = 'hỏng';
      await p.xoaBanTrenDrive();
      expect(drive.du, isNull);
    });

    test('ngắt kết nối: thu hồi rồi mới quên; lỗi thì còn phiên', () async {
      cach.loiThuHoi = true;
      await expectLater(p.ngatKetNoi(), throwsException);
      expect(p.coTaiKhoan, isTrue);
      cach.loiThuHoi = false;
      await p.ngatKetNoi();
      expect(p.loiVao, LoiVao.khach);
      final n = cach.viec.length;
      await p.saoLuu();
      await phien().moApp();
      expect(cach.viec.length, n, reason: 'ngắt rồi thì không gọi Google nữa');
      expect(drive.du, isNotNull);
    });

    test('xoá trên máy: hết mọi hồ sơ, giữ cài đặt, Drive còn, về màn chọn lối vào', () async {
      CaiDat(may, 'g').rung = false;
      await p.xoaTrenMay();
      expect(may.du.keys, ['g.cai-dat.du-lieu']);
      expect(p.loiVao, LoiVao.chuaChon);
      expect(drive.du, isNotNull);
    });
  });

  test('SoKyLuc.ghep giữ 10 lượt tốt nhất, giao hoán, không nhân đôi', () {
    Map<String, Object?> m(Iterable<int> d) => {'cap': {'0': [for (final x in d) luot(x).toJson()]}};
    final a = m([for (var i = 1; i <= 8; i++) i * 2]), b = m([for (var i = 1; i <= 8; i++) i * 3]);
    final ab = SoKyLuc.ghep(a, b);
    expect(jsonEncode(ab), jsonEncode(SoKyLuc.ghep(b, a)));
    expect(jsonEncode(ab), jsonEncode(SoKyLuc.ghep(ab, a)));
    expect([for (final x in (ab['cap']! as Map)['0'] as List) (x as Map)['diem']], [24, 21, 18, 16, 15, 14, 12, 10, 9, 8]);
  });

  group('Giao diện', () {
    const tt = ThongTinGame(id: 'g', ten: 'Thử', moTa: '', phienBan: '1', logo: 'assets/am/cham.wav', cachChoi: []);
    Future<PhienChoi> dung(WidgetTester t, {double chu = 1}) async {
      t.view.physicalSize = const Size(750, 1334);
      t.view.devicePixelRatio = 2;
      t.platformDispatcher.textScaleFactorTestValue = chu;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      final p = phien();
      await t.pumpWidget(UngDungGame(thongTin: tt, noi: may, phien: p, manDau: (c) => Scaffold(
        body: Column(children: [
          Text('điểm ${DichVuGame.cua(c).kyLuc.tot(0)?.diem}'),
          TextButton(onPressed: () => Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => const ManCaiDat())), child: const Text('mở cài đặt')),
        ]),
      )));
      await t.pump();
      t.takeException(); // logo giả không phải ảnh
      return p;
    }

    testWidgets('màn đầu có hai lối; chọn khách rồi thì không hỏi lại, không gọi Google', (t) async {
      await dung(t);
      expect(find.text('Đăng nhập bằng Google'), findsOneWidget);
      await t.tap(find.text('Chơi với tư cách khách'));
      await t.pumpAndSettle();
      expect(find.text('điểm null'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await dung(t);
      expect(find.text('Chơi với tư cách khách'), findsNothing);
      expect(cach.viec, isEmpty);
    });

    testWidgets('hộp giải thích hiện trước; Huỷ thì chưa gọi Google', (t) async {
      await dung(t);
      await t.tap(find.text('Đăng nhập bằng Google'));
      await t.pumpAndSettle();
      expect(find.textContaining('TsuMIND không nhận bản sao này'), findsOneWidget);
      await t.tap(find.text('Huỷ'));
      await t.pumpAndSettle();
      expect(cach.viec, isEmpty);
    });

    testWidgets('đăng nhập, khôi phục: màn đọc lại kỷ lục; xoá trên máy thì về màn đầu', (t) async {
      final cu = phien(NoiLuuBoNho(), CachGia(drive));
      await cu.dangNhap(hoiGhep: khongGhep);
      await so(cu).ghi(0, luot(42));
      await cu.saoLuu();
      await dung(t);
      await t.tap(find.text('Đăng nhập bằng Google'));
      await t.pumpAndSettle();
      await t.tap(find.text('Tiếp tục'));
      await t.pumpAndSettle();
      expect(find.text('điểm 42'), findsOneWidget);
      await t.tap(find.text('mở cài đặt'));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(find.text('Xoá dữ liệu trên máy này'), 200);
      await t.ensureVisible(find.text('Xoá dữ liệu trên máy này'));
      await t.pumpAndSettle(const Duration(seconds: 5));
      await t.tap(find.text('Xoá dữ liệu trên máy này'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, 'Xoá'));
      await t.pumpAndSettle();
      expect(find.text('Chơi với tư cách khách'), findsOneWidget);
    });

    testWidgets('màn 4,7 inch, cỡ chữ 2,0: màn đầu và hộp giải thích không tràn', (t) async {
      await dung(t, chu: 2);
      await t.ensureVisible(find.text('Đăng nhập bằng Google'));
      await t.tap(find.text('Đăng nhập bằng Google'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  });
}
