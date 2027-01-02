import 'dart:convert';
import 'dart:math';

import '../kho_luu.dart';

/// Kiểm rồi ghép hai bản của cùng một kho. `MUST` ném [FormatException] khi một trường sai kiểu hoặc ngoài khoảng, và
/// cho cùng kết quả khi ghép lại lần nữa (mất mạng giữa chừng thì lượt sau ghép lại).
typedef GhepDuLieu = Map<String, Object?> Function(Map<String, Object?> a, Map<String, Object?> b);

/// Một kho ([KhoLuu]) được tách theo người chơi và được sao lưu.
class KhoTienDo {
  const KhoTienDo({required this.tienTo, required this.phienBan, required this.ghep});

  /// Đúng `tienTo` của [KhoLuu], vd. `hop-nhat-hinh-tron.hoa`.
  final String tienTo;
  final int phienBan;
  final GhepDuLieu ghep;

  String get khoa => '$tienTo.du-lieu';
}

/// Bản sao lưu: dữ liệu KHÔNG tin cậy khi tải về, chỉ dựng được qua [BanSaoLuu.mo] đã kiểm.
class BanSaoLuu {
  const BanSaoLuu({required this.ma, required this.du, this.daXoa = false});

  static const phienBan = 1;
  static const toiDaKyTu = 256 * 1024;

  /// Mã ngẫu nhiên của bản sao lưu, dùng để tách dữ liệu từng tài khoản trên máy mà không cần biết tài khoản là ai.
  final String ma;

  /// `tienTo` của kho -> dữ liệu đã kiểm.
  final Map<String, Map<String, Object?>> du;

  /// Người chơi đã xoá bản sao lưu nhưng giữ [ma] (ADR-0072 mục 2.2). Máy nào gặp dấu này thì ngừng tự sao lưu.
  final bool daXoa;

  static String maMoi([Random? r]) {
    final n = r ?? Random.secure();
    return [for (var i = 0; i < 16; i++) n.nextInt(256).toRadixString(16).padLeft(2, '0')].join();
  }

  static bool maHopLe(Object? s) => s is String && RegExp(r'^[0-9a-f]{32}$').hasMatch(s);

  String dong(String idGame, List<KhoTienDo> kho) => jsonEncode({
    'v': phienBan,
    'game': idGame,
    'ma': ma,
    if (daXoa) 'da_xoa': true,
    'kho': {
      for (final k in kho)
        if (du[k.tienTo] case final d?) k.tienTo: {'v': k.phienBan, 'du': d},
    },
  });

  static BanSaoLuu mo(String tho, String idGame, List<KhoTienDo> kho) {
    if (tho.length > toiDaKyTu) throw const FormatException('bản sao lưu quá lớn');
    final goc = jsonDecode(tho);
    if (goc is! Map<String, Object?> || goc['game'] != idGame) throw const FormatException('không phải bản sao lưu của trò chơi này');
    final v = goc['v'], ma = goc['ma'], ds = goc['kho'];
    if (v is! int || v < 1 || v > phienBan) throw const FormatException('phiên bản sao lưu không đọc được');
    if (!maHopLe(ma) || ds is! Map<String, Object?>) throw const FormatException('bản sao lưu thiếu trường');
    // Kho lạ là của app mới hơn: ghép tiếp sẽ làm mất nó khi ghi lại, nên dừng.
    if (ds.keys.any((t) => !kho.any((k) => k.tienTo == t))) throw const FormatException('bản sao lưu từ app mới hơn');
    return BanSaoLuu(ma: ma! as String, daXoa: goc['da_xoa'] == true, du: {
      for (final k in kho)
        if (ds.containsKey(k.tienTo)) k.tienTo: _moKho(ds[k.tienTo], k),
    });
  }

  static Map<String, Object?> _moKho(Object? o, KhoTienDo k) {
    if (o is! Map<String, Object?> || o['v'] != k.phienBan) throw FormatException('kho ${k.tienTo} khác phiên bản');
    final d = o['du'];
    if (d is! Map<String, Object?>) throw FormatException('kho ${k.tienTo} sai dạng');
    return k.ghep(d, d);
  }
}

/// Kho lưu của một người chơi: các kho trong [kho] nằm dưới tiền tố riêng, mọi khoá khác (cài đặt, âm thanh) dùng chung máy.
class NoiLuuRieng implements NoiLuu {
  NoiLuuRieng(this.goc, this.ma, this.kho);
  final NoiLuu goc;
  final String ma;
  final List<KhoTienDo> kho;

  static const tienTo = 'tk.';

  bool _rieng(String khoa) => kho.any((k) => khoa.startsWith('${k.tienTo}.'));
  String _doi(String khoa) => _rieng(khoa) ? '$tienTo$ma.$khoa' : khoa;

  @override
  String? doc(String khoa) => goc.doc(_doi(khoa));
  @override
  Future<void> ghi(String khoa, String giaTri) => goc.ghi(_doi(khoa), giaTri);
  @override
  Future<void> xoa(String khoa) => goc.xoa(_doi(khoa));
  @override
  Future<void> choGhi() => goc.choGhi();
  @override
  Map<String, String> tatCa() {
    final dau = '$tienTo$ma.';
    return {
      for (final e in goc.tatCa().entries)
        if (e.key.startsWith(dau)) e.key.substring(dau.length): e.value else if (!e.key.startsWith(tienTo) && !_rieng(e.key)) e.key: e.value,
    };
  }
}
