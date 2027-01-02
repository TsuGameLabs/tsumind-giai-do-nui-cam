import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../kho_luu.dart';
import 'ban_sao_luu.dart';
import 'kho_dam_may.dart';

enum LoiVao { chuaChon, khach, taiKhoan }

enum KetQuaDangNhap {
  xong,
  tuChoi,

  /// Bản trên Drive hỏng hoặc từ app mới hơn: không đụng vào nó, cũng không đụng dữ liệu trên máy.
  khongDocDuoc,
  loi,
}

/// Kho của một tài khoản còn trên máy. [dungCuoi] là lúc đăng nhập hoặc đăng xuất gần nhất.
typedef KhoTrenMay = ({String ma, DateTime? dungCuoi});

/// Người chơi chọn gì khi Drive trống mà máy còn kho: dùng lại kho [ma], hoặc mở kho mới khi [ma] là `null`.
typedef ChonKho = ({String? ma});

/// Ai đang chơi trên máy này, và sao lưu tiến độ của người đó (ADR-0070, ADR-0072 của bộ quy ước).
///
/// Khách: không bao giờ gọi [cach]. Tài khoản: dữ liệu tách riêng, tự sao lưu khi mở app và khi xong ván. Lỗi mạng, bị từ
/// chối quyền hay bản sao lưu hỏng đều giữ nguyên dữ liệu trên máy.
class PhienChoi extends ChangeNotifier {
  PhienChoi({required this.goc, required this.idGame, required this.kho, required this.cach})
    : _so = KhoLuu(noi: goc, tienTo: '$idGame.phien', phienBan: 1) {
    final d = _so.doc();
    final ma = d['ma'];
    if (d['cuoi'] case final Map<String, Object?> c) {
      for (final MapEntry(key: m, value: luc) in c.entries) {
        if (BanSaoLuu.maHopLe(m) && luc is String && DateTime.tryParse(luc) != null) _cuoi[m] = luc;
      }
    }
    if (d['loi_vao'] == 'khach') _loiVao = LoiVao.khach;
    if (d['loi_vao'] == 'tai_khoan' && BanSaoLuu.maHopLe(ma)) {
      _loiVao = LoiVao.taiKhoan;
      _ma = ma! as String;
      _tamNgung = d['tam_ngung'] == true;
    }
  }

  final NoiLuu goc;
  final String idGame;
  final List<KhoTienDo> kho;
  final CachDangNhap cach;
  final KhoLuu _so;
  final Map<String, String> _cuoi = {};

  LoiVao _loiVao = LoiVao.chuaChon;
  String? _ma;
  bool _tamNgung = false, _loi = false, _trongVan = false;
  DateTime? _lanCuoi;
  int _doi = 0;
  Future<void> _hang = Future.value();
  int _dangLam = 0;

  LoiVao get loiVao => _loiVao;
  bool get coTaiKhoan => _loiVao == LoiVao.taiKhoan;
  bool get dangLam => _dangLam > 0;

  /// Sau khi xoá bản trên Drive: không tự tạo lại bản mới tới khi người chơi bấm Sao lưu ngay.
  bool get tamNgung => _tamNgung;
  bool get loiLanCuoi => _loi;
  DateTime? get lanCuoi => _lanCuoi;

  /// Tăng mỗi khi dữ liệu dưới [noi] đổi ngoài tay trò chơi: nơi dựng dịch vụ phải đọc lại.
  int get doi => _doi;

  NoiLuu get noi => _cua(_ma);
  NoiLuu _cua(String? ma) => ma == null ? goc : NoiLuuRieng(goc, ma, kho);

  bool get khachCoDuLieu => kho.any((k) => goc.doc(k.khoa) != null);

  /// Kho của các tài khoản còn trên máy, dùng gần nhất trước.
  List<KhoTrenMay> get khoTrenMay {
    final co = <String>{};
    for (final khoa in goc.tatCa().keys) {
      if (!khoa.startsWith(NoiLuuRieng.tienTo)) continue;
      final i = khoa.indexOf('.', NoiLuuRieng.tienTo.length);
      if (i < 0) continue;
      final ma = khoa.substring(NoiLuuRieng.tienTo.length, i);
      if (BanSaoLuu.maHopLe(ma) && kho.any((k) => khoa.substring(i + 1) == k.khoa)) co.add(ma);
    }
    return [for (final ma in co) (ma: ma, dungCuoi: DateTime.tryParse(_cuoi[ma] ?? ''))]
      ..sort((a, b) => (b.dungCuoi ?? DateTime(0)).compareTo(a.dungCuoi ?? DateTime(0)));
  }

  Future<void> _luu() => _so.ghi({
    'loi_vao': _loiVao == LoiVao.khach ? 'khach' : 'tai_khoan',
    'ma': ?_ma,
    'tam_ngung': _tamNgung,
    if (_cuoi.isNotEmpty) 'cuoi': _cuoi,
  });

  void _ghiLuc() {
    if (_ma case final ma?) _cuoi[ma] = DateTime.now().toIso8601String();
  }

  void _bao() {
    _doi++;
    notifyListeners();
  }

  /// Lần lượt từng việc: sao lưu không chen vào giữa đăng xuất hay xoá.
  Future<T> _mot<T>(Future<T> Function() viec) {
    _dangLam++;
    notifyListeners();
    final ra = _hang.then((_) => viec()).whenComplete(() {
      _dangLam--;
      notifyListeners();
    });
    _hang = ra.then<void>((_) {}, onError: (Object _) {});
    return ra;
  }

  Future<void> chonKhach() => _mot(() async {
    if (coTaiKhoan) return;
    _loiVao = LoiVao.khach;
    await _luu();
  });

  /// Gọi khi mở app. Chỉ chạm mạng nếu lần trước đã đăng nhập.
  Future<void> moApp() => saoLuu();

  /// [hoiGhep] chỉ được gọi khi máy đang có tiến độ của khách; trả về đúng thì chép vào tài khoản, bản khách vẫn giữ.
  ///
  /// [hoiKho] chỉ được gọi khi Drive chưa có bản nào mà máy còn kho của tài khoản (ADR-0072 mục 2.2): app không biết kho đó có
  /// phải của người này không, nên phải hỏi. `null` là thôi đăng nhập.
  Future<KetQuaDangNhap> dangNhap({
    required Future<bool> Function() hoiGhep,
    required Future<ChonKho?> Function(List<KhoTrenMay> co) hoiKho,
  }) => _mot(() async {
    if (!cach.sanSang || coTaiKhoan) return KetQuaDangNhap.loi;
    try {
      final k = await cach.moKho(hoi: true);
      if (k == null) return KetQuaDangNhap.tuChoi;
      final tho = await k.doc();
      final String ma;
      if (tho != null) {
        ma = BanSaoLuu.mo(tho, idGame, kho).ma;
      } else {
        final co = khoTrenMay;
        final ChonKho? chon = co.isEmpty ? (ma: null) : await hoiKho(co);
        if (chon == null) {
          await _quenCach();
          return KetQuaDangNhap.tuChoi;
        }
        ma = chon.ma ?? BanSaoLuu.maMoi();
      }
      // Chiếm chỗ trước: chưa ghi được lên Drive thì chưa đổi gì trên máy.
      if (tho == null) await k.ghi(BanSaoLuu(ma: ma, du: const {}).dong(idGame, kho));
      if (khachCoDuLieu && await hoiGhep()) await _ghepVao(_cua(ma), _chup(goc));
      _loiVao = LoiVao.taiKhoan;
      _ma = ma;
      _tamNgung = false;
      _ghiLuc();
      await _luu();
      _bao();
      try {
        await _dongBo(k, tao: true);
      } catch (_) {
        _loi = true;
      }
      return KetQuaDangNhap.xong;
    } on FormatException {
      return KetQuaDangNhap.khongDocDuoc;
    } catch (_) {
      // Lỗi mạng, Drive, bản hỏng: không lộ chi tiết ra ngoài, người chơi vẫn ở chế độ cũ với dữ liệu cũ.
      return KetQuaDangNhap.loi;
    }
  });

  /// Sao lưu: tải, ghép, ghi. [chuDong] là người chơi bấm nút, được phép mở trang xin quyền lại.
  Future<bool> saoLuu({bool chuDong = false}) {
    if (!coTaiKhoan || _tamNgung && !chuDong) return Future.value(false);
    return _mot(() async {
      if (!coTaiKhoan) return false;
      try {
        final k = await cach.moKho(hoi: chuDong);
        if (k == null) {
          _loi = true;
          return false;
        }
        if (chuDong && _tamNgung) {
          _tamNgung = false;
          await _luu();
        }
        return await _dongBo(k, tao: chuDong);
      } catch (_) {
        _loi = true;
        return false;
      }
    });
  }

  /// Giữ dữ liệu đứng yên khi đang trong ván: dịch vụ của màn chơi nắm bản trong bộ nhớ, ghép xen vào sẽ bị ghi đè.
  Future<T> trongVan<T>(Future<T> Function() van) async {
    _trongVan = true;
    try {
      return await van();
    } finally {
      _trongVan = false;
      unawaited(saoLuu());
    }
  }

  /// [tao] sai thì không tạo lại bản đã biến mất hoặc mang dấu đã xoá: người chơi có thể vừa xoá nó từ máy khác.
  /// Trả về sai khi chưa sao lưu: bản trên Drive đã bị xoá, hoặc đang trong ván.
  Future<bool> _dongBo(KhoDamMay k, {required bool tao}) async {
    final tho = await k.doc();
    // Đăng nhập tài khoản Google khác ở ngoài app: bản tải về không phải của người này, không được trộn.
    final xa = tho == null ? null : BanSaoLuu.mo(tho, idGame, kho);
    if (xa != null && xa.ma != _ma) throw StateError('bản sao lưu của tài khoản khác');
    if ((xa == null || xa.daXoa) && !tao) {
      _tamNgung = true;
      await _luu();
      return false;
    }
    if (_trongVan) return false;
    if (xa != null) {
      final ghi = _ghepVao(noi, xa.du);
      if (ghi != null) {
        _bao();
        await ghi;
      }
    }
    final moi = BanSaoLuu(ma: _ma!, du: _chup(noi)).dong(idGame, kho);
    if (moi != xa?.dong(idGame, kho)) await k.ghi(moi);
    _loi = false;
    _lanCuoi = DateTime.now();
    return true;
  }

  Map<String, Map<String, Object?>> _chup(NoiLuu n) => {
    for (final k in kho)
      if (n.doc(k.khoa) != null) k.tienTo: _sach(n, k),
  };

  Map<String, Object?> _sach(NoiLuu n, KhoTienDo k) {
    final d = KhoLuu(noi: n, tienTo: k.tienTo, phienBan: k.phienBan).doc();
    return k.ghep(d, d);
  }

  /// Ghép xong hết rồi mới ghi, nên một kho sai thì không kho nào bị đổi.
  /// Mọi lượt ghi bắt đầu trong cùng một nhịp, nên ván mới mở không thấy nửa cũ nửa mới. `null` khi không có gì đổi.
  Future<void>? _ghepVao(NoiLuu n, Map<String, Map<String, Object?>> them) {
    final co = _chup(n);
    final ra = {
      for (final k in kho)
        if (them[k.tienTo] case final b?) k: co[k.tienTo] == null ? b : k.ghep(co[k.tienTo]!, b),
    };
    final viec = <Future<void>>[];
    for (final MapEntry(key: k, value: d) in ra.entries) {
      if (jsonEncode(d) == jsonEncode(co[k.tienTo])) continue;
      viec.add(KhoLuu(noi: n, tienTo: k.tienTo, phienBan: k.phienBan).ghi(d));
    }
    return viec.isEmpty ? null : Future.wait(viec);
  }

  /// Dữ liệu tài khoản vẫn nằm riêng trên máy, không thành dữ liệu khách.
  Future<void> dangXuat() => _mot(() async {
    await _veKhach();
    await _quenCach();
  });

  /// Phiên trong app đã đóng rồi nên dịch vụ của Google lỗi cũng không mở lại việc sao lưu.
  Future<void> _quenCach() async {
    try {
      await cach.dangXuat();
    } catch (_) {}
  }

  Future<void> _veKhach() async {
    _ghiLuc();
    _loiVao = LoiVao.khach;
    _ma = null;
    _tamNgung = _loi = false;
    _lanCuoi = null;
    _bao();
    await _luu();
  }

  /// Ném lỗi khi chưa xoá được: nơi gọi `MUST NOT` báo là đã xoá. Xong thì ngừng tự sao lưu.
  ///
  /// Mặc định giữ lại mã nhận kho để lần đăng nhập sau mở đúng kho trên máy; [caMa] thì xoá cả mã, Drive không còn gì.
  Future<void> xoaBanTrenDrive({bool caMa = false}) => _mot(() async {
    if (!coTaiKhoan) throw StateError('chưa đăng nhập');
    final k = await cach.moKho(hoi: true);
    if (k == null) throw StateError('chưa được cấp quyền');
    final tho = await k.doc();
    String? ma;
    try {
      if (tho != null) ma = BanSaoLuu.mo(tho, idGame, kho).ma;
    } on FormatException {
      // Bản hỏng vẫn phải xoá được.
    }
    if (ma != null && ma != _ma) throw StateError('bản sao lưu của tài khoản khác');
    if (caMa) {
      await k.xoa();
    } else if (tho != null) {
      await k.xoa(thayBang: BanSaoLuu(ma: _ma!, du: const {}, daXoa: true).dong(idGame, kho));
    }
    _tamNgung = true;
    await _luu();
  });

  /// Thu hồi quyền trước; lỗi thì ném ra và vẫn giữ phiên để thử lại.
  Future<void> ngatKetNoi() => _mot(() async {
    await cach.thuHoi();
    await _veKhach();
  });

  /// Xoá tiến độ của khách và của mọi tài khoản trên máy này, rồi về màn chọn lối vào. Bản trên Drive không đổi.
  Future<void> xoaTrenMay() => _mot(() async {
    final daVao = coTaiKhoan;
    for (final k in goc.tatCa().keys.toList()) {
      final rieng = k.startsWith(NoiLuuRieng.tienTo) || kho.any((x) => k.startsWith('${x.tienTo}.'));
      if (rieng) await goc.xoa(k);
    }
    await _so.xoaHet();
    _cuoi.clear();
    _loiVao = LoiVao.chuaChon;
    _ma = null;
    _tamNgung = _loi = false;
    _lanCuoi = null;
    _bao();
    if (daVao) await _quenCach();
  });
}
