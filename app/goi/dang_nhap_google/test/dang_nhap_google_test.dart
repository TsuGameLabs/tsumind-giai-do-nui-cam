import 'dart:convert';
import 'dart:typed_data';

import 'package:dang_nhap_google/dang_nhap_google.dart';
import 'package:dang_nhap_google/src/kho_drive.dart';
import 'package:flutter_test/flutter_test.dart';

class QuyenGia implements CapQuyen {
  final viec = <String>[];
  List<String?> the = ['t1'];
  @override
  Future<String?> layThe({required bool hoi}) async {
    viec.add('lay:$hoi');
    return the.length > 1 ? the.removeAt(0) : the.first;
  }

  @override
  Future<void> boThe(String t) async => viec.add('bo:$t');
  @override
  Future<void> dangXuat() async => viec.add('xuat');
}

typedef Goi = ({String cach, Uri u, Map<String, String> dau, String than});

void main() {
  late List<Goi> goi;
  late List<TraLoi> tra;
  late QuyenGia q;
  TraLoi loi(int ma, [Object? than]) => (ma: ma, than: Uint8List.fromList(utf8.encode(than == null ? '' : than is String ? than : jsonEncode(than))));
  TraLoi tep(List<String> id) => loi(200, {'files': [for (final i in id) {'id': i}]});
  CachDangNhapGoogle cach() => CachDangNhapGoogle(
    idGame: 'g',
    quyen: q,
    sanSang: true,
    goi: (c, u, dau, than) async {
      goi.add((cach: c, u: u, dau: dau, than: utf8.decode(than ?? const [])));
      return tra.removeAt(0);
    },
  );

  setUp(() {
    goi = [];
    tra = [];
    q = QuyenGia();
  });

  test('chỉ xin đúng một phạm vi', () => expect(KhoDriveRieng.phamVi, 'https://www.googleapis.com/auth/drive.appdata'));

  test('chưa cấp quyền thì không gọi mạng', () async {
    q.the = [null];
    expect(await cach().moKho(hoi: false), isNull);
    expect(goi, isEmpty);
  });

  test('đọc: chỉ tìm trong appDataFolder, đúng tên tệp của trò chơi', () async {
    tra = [tep(['a', 'b']), loi(200, 'nội dung')];
    final k = (await cach().moKho(hoi: true))!;
    expect(await k.doc(), 'nội dung');
    expect(goi.first.u.queryParameters['spaces'], 'appDataFolder');
    expect(goi.first.u.queryParameters['q'], "name = 'g.json'");
    expect(goi.last.u.path, endsWith('/a'));
    expect(goi.every((g) => g.u.host == 'www.googleapis.com' && g.u.scheme == 'https'), isTrue);
    expect(goi.any((g) => g.u.toString().contains('t1')), isFalse, reason: 'thẻ không nằm trong địa chỉ');
  });

  test('chưa có tệp: đọc ra null, ghi thì tạo mới; có rồi thì sửa tệp cũ', () async {
    tra = [tep([]), tep([]), loi(200, {'id': 'x'}), tep(['x']), loi(200)];
    final k = (await cach().moKho(hoi: true))!;
    expect(await k.doc(), isNull);
    await k.ghi('{"a":1}');
    expect(goi.last.cach, 'POST');
    expect(goi.last.than, allOf(contains('"appDataFolder"'), contains('{"a":1}')));
    await k.ghi('{"a":2}');
    expect((goi.last.cach, goi.last.than), ('PATCH', '{"a":2}'));
  });

  test('xoá mọi bản trùng tên; bản đã mất thì bỏ qua; lỗi khác thì ném ra', () async {
    tra = [tep(['a', 'b']), loi(404), loi(204), tep(['a']), loi(500)];
    final k = (await cach().moKho(hoi: true))!;
    await k.xoa();
    expect(goi.where((g) => g.cach == 'DELETE'), hasLength(2));
    await expectLater(k.xoa(), throwsA(isA<LoiDrive>()));
  });

  test('xoá có bản thay: tạo tệp mới trước, rồi xoá mọi tệp cũ, không sửa đè', () async {
    tra = [tep(['a', 'b']), loi(200, {'id': 'x'}), loi(204), loi(204)];
    final k = (await cach().moKho(hoi: true))!;
    await k.xoa(thayBang: '{"da_xoa":true}');
    expect(goi.map((g) => g.cach), ['GET', 'POST', 'DELETE', 'DELETE']);
    expect(goi[1].than, contains('{"da_xoa":true}'));
    expect([for (final g in goi.skip(2)) g.u.pathSegments.last], ['a', 'b']);
  });

  test('tạo bản thay lỗi thì ném ra, chưa xoá tệp nào', () async {
    tra = [tep(['a']), loi(500)];
    final k = (await cach().moKho(hoi: true))!;
    await expectLater(k.xoa(thayBang: '{}'), throwsA(isA<LoiDrive>()));
    expect(goi.any((g) => g.cach == 'DELETE'), isFalse);
  });

  test('401: bỏ thẻ cũ, lấy thẻ mới, thử lại đúng một lần', () async {
    q.the = ['t1', 't2'];
    tra = [loi(401), tep([]), tep([])];
    final k = (await cach().moKho(hoi: true))!;
    expect(await k.doc(), isNull);
    expect(goi.map((g) => g.dau['authorization']), ['Bearer t1', 'Bearer t2']);
    expect(q.viec, ['lay:true', 'bo:t1', 'lay:false']);
    await k.doc();
    expect(goi.last.dau['authorization'], 'Bearer t2');
    tra = [loi(401), loi(401)];
    await expectLater(k.doc(), throwsA(isA<LoiDrive>()));
    expect(tra, isEmpty);
  });

  group('Thu hồi', () {
    test('thẻ nằm trong thân, xong thì đăng xuất', () async {
      tra = [loi(200)];
      await cach().thuHoi();
      expect(goi.single.u.toString(), 'https://oauth2.googleapis.com/revoke');
      expect(goi.single.than, 'token=t1');
      expect(q.viec, ['lay:false', 'bo:t1', 'xuat']);
    });

    test('thẻ cũ hết hạn thì thử thẻ mới; vẫn lỗi thì ném ra và chưa đăng xuất', () async {
      q.the = ['t1', 't2'];
      tra = [loi(400), loi(200)];
      await cach().thuHoi();
      expect(goi.last.than, 'token=t2');
      q = QuyenGia();
      tra = [loi(400), loi(503)];
      await expectLater(cach().thuHoi(), throwsA(isA<LoiDrive>()));
      expect(q.viec, isNot(contains('xuat')));
    });
  });

  test('goiHttps từ chối http', () => expectLater(goiHttps('GET', Uri.parse('http://a.b'), const {}, null), throwsException));
}
