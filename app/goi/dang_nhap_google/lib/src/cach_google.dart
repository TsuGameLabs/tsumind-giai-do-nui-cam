import 'dart:convert';
import 'dart:io';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import 'kho_drive.dart';

/// Phần của thư viện Google mà app dùng, tách ra để thử được không cần Google.
abstract interface class CapQuyen {
  /// Thẻ truy cập cho đúng [KhoDriveRieng.phamVi]. `null` khi người chơi đóng trang xin quyền, hoặc chưa cấp mà [hoi] sai.
  Future<String?> layThe({required bool hoi});

  /// Bỏ thẻ khỏi bộ nhớ đệm trên máy.
  Future<void> boThe(String the);
  Future<void> dangXuat();
}

/// Chỉ xin quyền vùng riêng của app, không đăng nhập danh tính: app không nhận email, tên hay ảnh (ADR-0070 mục 2.2).
class CapQuyenGoogle implements CapQuyen {
  static const _quyen = [KhoDriveRieng.phamVi];
  Future<void>? _mo;

  /// Mở lần đầu khi cần, không mở lúc khởi động: khách thì thư viện Google không chạy.
  Future<GoogleSignIn> _gsi() async {
    try {
      await (_mo ??= GoogleSignIn.instance.initialize());
    } catch (_) {
      _mo = null;
      rethrow;
    }
    return GoogleSignIn.instance;
  }

  @override
  Future<String?> layThe({required bool hoi}) async {
    final c = (await _gsi()).authorizationClient;
    final co = await c.authorizationForScopes(_quyen);
    if (co != null || !hoi) return co?.accessToken;
    try {
      return (await c.authorizeScopes(_quyen)).accessToken;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  @override
  Future<void> boThe(String the) async => (await _gsi()).authorizationClient.clearAuthorizationToken(accessToken: the);

  @override
  Future<void> dangXuat() async => (await _gsi()).signOut();
}

class CachDangNhapGoogle implements CachDangNhap {
  CachDangNhapGoogle({required this.idGame, CapQuyen? quyen, GoiMang? goi, bool? sanSang})
    : _quyen = quyen ?? CapQuyenGoogle(),
      _goi = goi ?? goiHttps,
      sanSang = sanSang ?? Platform.isAndroid;

  final String idGame;
  final CapQuyen _quyen;
  final GoiMang _goi;

  @override
  final bool sanSang;

  @override
  Future<KhoDamMay?> moKho({required bool hoi}) async {
    var the = await _quyen.layThe(hoi: hoi);
    if (the == null) return null;
    return KhoDriveRieng(
      idGame: idGame,
      goi: _goi,
      layThe: ({String? cu}) async {
        if (cu == null) return the!;
        await _quyen.boThe(cu);
        final moi = await _quyen.layThe(hoi: false);
        if (moi == null) throw const LoiDrive(HttpStatus.unauthorized);
        return the = moi;
      },
    );
  }

  @override
  Future<void> dangXuat() => _quyen.dangXuat();

  @override
  Future<void> thuHoi() async {
    for (var lan = 0; ; lan++) {
      final the = await _quyen.layThe(hoi: false);
      if (the == null) break; // quyền đã bị thu hồi ở trang Tài khoản Google
      final r = await _goi(
        'POST',
        Uri.https('oauth2.googleapis.com', '/revoke'),
        const {'content-type': 'application/x-www-form-urlencoded'},
        utf8.encode('token=${Uri.encodeQueryComponent(the)}'),
      );
      await _quyen.boThe(the);
      if (r.ma == HttpStatus.ok) break;
      // Thẻ trong bộ nhớ đệm có thể đã hết hạn: lấy thẻ mới, thử đúng một lần nữa.
      if (lan > 0) throw LoiDrive(r.ma);
    }
    await _quyen.dangXuat();
  }
}
