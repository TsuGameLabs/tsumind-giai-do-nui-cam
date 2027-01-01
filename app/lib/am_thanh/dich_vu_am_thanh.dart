/// Âm thanh riêng của trò chơi: hiệu ứng + nhạc nền, phát từ tệp trong gói (không mạng).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import '../loi/tai_nguyen.dart';

/// Nhạc nền phát lần lượt (nguồn và giấy phép: `NOTICE.md`). Nhiều bài khác nhau, xen khoảng lặng, để chơi lâu không thấy lặp.
const List<String> baiNhacNen = ['nen_1.ogg', 'nen_2.ogg', 'nen_3.ogg'];

/// Hiệu ứng trong gói, nạp sẵn khi mở màn chơi.
const List<String> tenHieuUng = ['tha', 'gop', 'combo', 'thang', 'thua'];

/// Kênh tới `AmThanh.kt`, xử lý ở LUỒNG NỀN. Không dùng `audioplayers`: gói đó gọi MediaPlayer/SoundPool ngay trên luồng giao diện,
/// mỗi lệnh chiếm tới 87 ms trên máy tầm trung nên trò chơi khựng ở mỗi lần thả và gộp.
String _duong(String tep) => '$gocTaiNguyen/am_thanh/$tep';

const MethodChannel kenhAmThanh = MethodChannel('hop_nhat_hinh_tron/am_thanh');

class AmThanhGame {
  /// [baiDau] chọn bài mở đầu; bỏ trống thì ngẫu nhiên để mỗi ván nghe một khác.
  AmThanhGame(NoiLuu noi, {int? baiDau, this.nghiGiuaBai = const Duration(seconds: 4)})
      : _bai = baiDau ?? math.Random().nextInt(baiNhacNen.length),
        _kho = KhoLuu(noi: noi, tienTo: 'hop-nhat-hinh-tron.am-thanh', phienBan: 1) {
    final d = _kho.doc();
    _nhac = d['nhac'] as bool? ?? true;
    _hieuUng = d['hieu_ung'] as bool? ?? true;
    _dangMo[_phien] = this;
    kenhAmThanh.setMethodCallHandler((goi) async {
      if (goi.method == 'hetBai') _dangMo[goi.arguments]?._hetBai();
    });
  }

  static int _phienKe = 0;
  static final Map<int, AmThanhGame> _dangMo = {};

  final int _phien = _phienKe++; // phía Android bỏ qua lệnh nhạc nền đến muộn của màn chơi cũ

  final Duration nghiGiuaBai;
  final KhoLuu _kho;
  late bool _nhac, _hieuUng;
  int _bai; // bài sẽ nạp kế tiếp
  bool _daNapBai = false;
  bool _muonNen = false; // ý muốn mới nhất: tắt nhạc trong lúc đang nạp thì nạp xong không được phát
  bool _daDong = false;
  Timer? _henBaiSau;
  Future<void> _viecNen = Future.value(); // các lệnh nhạc nền chạy nối tiếp, không chen vào giữa lúc đang nạp bài
  Future<void>? _viecNapHieuUng;
  bool _loiHieuUng = false, _loiNen = false; // tách riêng: hiệu ứng hỏng không được kéo theo nhạc nền, và ngược lại

  bool get nhac => _nhac;
  bool get hieuUng => _hieuUng;

  Future<void> datNhac(bool v, {required bool choPhep}) async {
    _nhac = v;
    // Bật/tắt trước, lưu sau: rời app đúng lúc đang ghi thì lệnh tắt vẫn là lệnh cuối.
    await (v && choPhep ? batNen() : tatNen());
    await _luu();
  }

  Future<void> datHieuUng(bool v) async {
    _hieuUng = v;
    if (v) unawaited(chuanBi()); // vào màn lúc đang tắt thì chưa nạp; nạp ngay để tiếng đầu không bị câm
    await _luu();
  }

  Future<void> _luu() => _kho.ghi({'nhac': _nhac, 'hieu_ung': _hieuUng});

  /// Nạp sẵn mọi hiệu ứng lúc mở màn để lần phát đầu kêu ngay.
  Future<void> chuanBi({bool choPhep = true}) async {
    if (!_hieuUng || !choPhep || _loiHieuUng || _daDong) return;
    try {
      await (_viecNapHieuUng ??= kenhAmThanh.invokeMethod('napHieuUng', [for (final t in tenHieuUng) _duong('$t.wav')]));
    } catch (_) {
      _loiHieuUng = true; // thiết bị/ môi trường không có âm thanh: tắt hẳn, không ảnh hưởng ván chơi
    }
  }

  /// Phát hiệu ứng [ten] (tệp `assets/am_thanh/<ten>.wav`), [toc] đổi cao độ (combo tăng dần).
  Future<void> phat(String ten, {double toc = 1, bool choPhep = true}) async {
    if (!_hieuUng || !choPhep) return;
    await chuanBi();
    if (_loiHieuUng || _daDong) return;
    try {
      await kenhAmThanh.invokeMethod('hieuUng', {'tep': _duong('$ten.wav'), 'toc': toc, 'am': 0.8});
    } catch (_) {
      _loiHieuUng = true;
    }
  }

  Future<void> batNen({bool choPhep = true}) async {
    if (!_nhac || !choPhep || _daDong) return;
    _muonNen = true;
    _loiNen = false; // người chơi bật lại hoặc quay lại app: thử lại
    await _dongBoNen();
  }

  Future<void> tatNen() async {
    _muonNen = false;
    await _dongBoNen();
  }

  /// Đưa nhạc nền về đúng ý muốn mới nhất.
  Future<void> _dongBoNen() {
    _henBaiSau?.cancel();
    return _viecNen = _viecNen.then((_) async {
      if (_daDong) return;
      try {
        if (!_muonNen) {
          await kenhAmThanh.invokeMethod('dungNen', _phien); // luôn dừng được, kể cả khi trước đó có lỗi
          return;
        }
        if (_loiNen) return;
        if (!_daNapBai) {
          final tep = baiNhacNen[_bai];
          _bai = (_bai + 1) % baiNhacNen.length; // tăng trước khi nạp: bài hỏng thì lần sau thử bài kế
          await kenhAmThanh.invokeMethod('napNen', {'phien': _phien, 'tep': _duong(tep), 'am': 0.45});
          _daNapBai = true;
        }
        if (_muonNen) await kenhAmThanh.invokeMethod('phatNen', _phien);
      } catch (_) {
        _loiNen = true;
      }
    });
  }

  void _hetBai() {
    _daNapBai = false;
    _henBaiSau?.cancel();
    if (_muonNen && !_daDong) _henBaiSau = Timer(nghiGiuaBai, () => unawaited(_dongBoNen()));
  }

  /// Rời màn chơi: đóng nhạc nền. Hiệu ứng đã nạp để lại cho ván sau, phía Android giải phóng khi đóng app.
  Future<void> giaiPhong() async {
    _muonNen = false;
    _daDong = true;
    _henBaiSau?.cancel();
    _dangMo.remove(_phien);
    await _viecNen;
    try {
      await kenhAmThanh.invokeMethod('dongNen', _phien);
    } catch (_) {}
  }
}
