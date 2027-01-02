import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:tsumind_game_kit/tsumind_game_kit.dart';

/// Google trả mã lỗi. Chỉ mang mã, không mang nội dung trả lời.
class LoiDrive implements Exception {
  const LoiDrive(this.ma);
  final int ma;
  @override
  String toString() => 'LoiDrive($ma)';
}

typedef TraLoi = ({int ma, Uint8List than});
typedef GoiMang = Future<TraLoi> Function(String cach, Uri u, Map<String, String> dau, List<int>? than);

/// Một lượt gọi HTTPS: không theo chuyển hướng (thẻ truy cập không đi sang máy khác), có hạn giờ và trần kích thước.
Future<TraLoi> goiHttps(String cach, Uri u, Map<String, String> dau, List<int>? than) async {
  if (u.scheme != 'https') throw HttpException('không phải https', uri: u);
  final c = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    return await () async {
      final rq = await c.openUrl(cach, u);
      rq.followRedirects = false;
      dau.forEach(rq.headers.set);
      if (than != null) {
        rq.contentLength = than.length;
        rq.add(than);
      }
      final rs = await rq.close();
      final ra = BytesBuilder(copy: false);
      await for (final b in rs) {
        ra.add(b);
        if (ra.length > KhoDriveRieng.toiDaByte) throw HttpException('quá lớn', uri: u);
      }
      return (ma: rs.statusCode, than: ra.takeBytes());
    }().timeout(const Duration(seconds: 30));
  } finally {
    c.close(force: true);
  }
}

/// Vùng dữ liệu riêng của app (`appDataFolder`) trong Google Drive của chính người chơi.
///
/// Dữ liệu không đi qua máy chủ TsuMIND. Phạm vi [phamVi] không cho app thấy tệp nào khác trong Drive.
/// Các trò chơi chung một dự án Google Cloud dùng chung vùng này nên mỗi trò chơi một tệp, tên theo [idGame].
class KhoDriveRieng implements KhoDamMay {
  KhoDriveRieng({required this.idGame, required this.layThe, GoiMang? goi})
    : assert(RegExp(r'^[a-z0-9-]+$').hasMatch(idGame)),
      _goi = goi ?? goiHttps;

  static const phamVi = 'https://www.googleapis.com/auth/drive.appdata';
  static const toiDaByte = 1024 * 1024;
  static const _may = 'www.googleapis.com';

  final String idGame;

  /// Thẻ truy cập; `cu` là thẻ vừa bị từ chối, phải bỏ khỏi bộ nhớ đệm rồi lấy thẻ khác. Không ghi ra nhật ký, không lưu xuống đĩa.
  final Future<String> Function({String? cu}) layThe;
  final GoiMang _goi;

  String get _ten => '$idGame.json';

  Future<Uint8List> _chay(String cach, Uri u, {String? loai, List<int>? than, bool choPhepThieu = false}) async {
    Future<TraLoi> goi(String the) => _goi(cach, u, {'authorization': 'Bearer $the', 'content-type': ?loai}, than);
    final the = await layThe();
    var r = await goi(the);
    if (r.ma == HttpStatus.unauthorized) r = await goi(await layThe(cu: the));
    if (r.ma >= 200 && r.ma < 300 || choPhepThieu && r.ma == HttpStatus.notFound) return r.than;
    throw LoiDrive(r.ma);
  }

  /// Mọi tệp trùng tên, mới nhất trước: hai thiết bị ghi lần đầu cùng lúc thì Drive tạo hai tệp.
  Future<List<String>> _tim() async {
    final than = await _chay(
      'GET',
      Uri.https(_may, '/drive/v3/files', {
        'spaces': 'appDataFolder',
        'q': "name = '$_ten'",
        'orderBy': 'modifiedTime desc',
        'fields': 'files(id)',
      }),
    );
    final goc = jsonDecode(utf8.decode(than));
    final ds = goc is Map<String, Object?> ? goc['files'] : null;
    if (ds is! List<Object?>) throw const FormatException('danh sách tệp sai dạng');
    return [
      for (final t in ds)
        if (t is Map<String, Object?> && t['id'] is String) t['id']! as String,
    ];
  }

  @override
  Future<String?> doc() async {
    final ds = await _tim();
    if (ds.isEmpty) return null;
    return utf8.decode(await _chay('GET', Uri.https(_may, '/drive/v3/files/${ds.first}', {'alt': 'media'})));
  }

  static List<int> _dong(String noiDung) {
    final du = utf8.encode(noiDung);
    if (du.length > toiDaByte) throw const FormatException('bản tiến độ quá lớn');
    return du;
  }

  @override
  Future<void> ghi(String noiDung) async {
    final du = _dong(noiDung);
    final ds = await _tim();
    if (ds.isNotEmpty) {
      await _chay(
        'PATCH',
        Uri.https(_may, '/upload/drive/v3/files/${ds.first}', {'uploadType': 'media'}),
        loai: 'application/json',
        than: du,
      );
      return;
    }
    await _taoTep(du);
  }

  Future<void> _taoTep(List<int> du) async {
    // Nội dung là JSON một dòng nên không thể chứa dòng ranh giới.
    const ranh = 'tsumind-tien-do';
    final mo = jsonEncode({
      'name': _ten,
      'parents': ['appDataFolder'],
    });
    await _chay(
      'POST',
      Uri.https(_may, '/upload/drive/v3/files', {'uploadType': 'multipart', 'fields': 'id'}),
      loai: 'multipart/related; boundary=$ranh',
      than: [
        ...utf8.encode('--$ranh\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n$mo\r\n'),
        ...utf8.encode('--$ranh\r\nContent-Type: application/json\r\n\r\n'),
        ...du,
        ...utf8.encode('\r\n--$ranh--\r\n'),
      ],
    );
  }

  /// Tạo tệp thay rồi mới xoá tệp cũ, không sửa đè: Drive giữ các phiên bản trước của một tệp bị sửa.
  @override
  Future<void> xoa({String? thayBang}) async {
    final cu = await _tim();
    if (thayBang != null) await _taoTep(_dong(thayBang));
    for (final id in cu) {
      await _chay('DELETE', Uri.https(_may, '/drive/v3/files/$id'), choPhepThieu: true);
    }
  }
}
