/// Âm thanh riêng của trò chơi: hiệu ứng + nhạc nền, phát từ tệp trong gói (không mạng).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

/// Trình phát không báo vị trí. Mặc định `audioplayers` hỏi vị trí phát qua kênh nền tảng ở MỖI khung hình suốt lúc đang phát:
/// nhạc nền chạy cả ván nên tốn CPU cả ván, mà trò chơi không dùng tới vị trí.
AudioPlayer taoTrinhPhat() => AudioPlayer()..positionUpdater = null;

/// Nhạc nền phát lần lượt (nguồn và giấy phép: `NOTICE.md`). Nhiều bài khác nhau, xen khoảng lặng, để chơi lâu không thấy lặp.
const List<String> baiNhacNen = ['nen_1.ogg', 'nen_2.ogg', 'nen_3.ogg'];

class AmThanhGame {
  /// [baiDau] chọn bài mở đầu; bỏ trống thì ngẫu nhiên để mỗi ván nghe một khác.
  AmThanhGame(NoiLuu noi, {int? baiDau, this.nghiGiuaBai = const Duration(seconds: 4)})
      : _bai = baiDau ?? math.Random().nextInt(baiNhacNen.length),
        _kho = KhoLuu(noi: noi, tienTo: 'hop-nhat-hinh-tron.am-thanh', phienBan: 1) {
    final d = _kho.doc();
    _nhac = d['nhac'] as bool? ?? true;
    _hieuUng = d['hieu_ung'] as bool? ?? true;
  }

  final Duration nghiGiuaBai;
  final KhoLuu _kho;
  late bool _nhac, _hieuUng;
  final Map<String, AudioPlayer> _ho = {};
  AudioPlayer? _nen;
  int _bai;
  bool _daNapBai = false;
  bool _muonNen = false; // ý muốn mới nhất: tắt nhạc trong lúc đang nạp thì nạp xong không được phát
  bool _daDong = false;
  Timer? _henBaiSau;
  Future<void> _viecNen = Future.value(); // các lệnh nhạc nền chạy nối tiếp, không chen vào giữa lúc đang nạp bài
  bool _loiHieuUng = false, _loiNen = false; // tách riêng: hiệu ứng hỏng không được kéo theo nhạc nền, và ngược lại

  bool get nhac => _nhac;
  bool get hieuUng => _hieuUng;

  Future<void> datNhac(bool v, {required bool choPhep}) async {
    _nhac = v;
    await _luu();
    if (v && choPhep) {
      await batNen();
    } else {
      await tatNen();
    }
  }

  Future<void> datHieuUng(bool v) async {
    _hieuUng = v;
    await _luu();
  }

  Future<void> _luu() => _kho.ghi({'nhac': _nhac, 'hieu_ung': _hieuUng});

  /// Phát hiệu ứng [ten] (tệp `assets/am_thanh/<ten>.wav`), [toc] đổi cao độ (combo tăng dần).
  Future<void> phat(String ten, {double toc = 1, bool choPhep = true}) async {
    if (!_hieuUng || !choPhep || _loiHieuUng) return;
    try {
      // Mỗi hiệu ứng một player riêng, nạp nguồn MỘT lần rồi tua về đầu để phát lại.
      // (Chế độ lowLatency/SoundPool nạp lại âm thanh ở mỗi lần phát và không giải phóng: rò rỉ bộ nhớ, càng chơi càng lag.)
      var p = _ho[ten];
      if (p == null) {
        p = taoTrinhPhat();
        _ho[ten] = p;
        await p.setAudioContext(AudioContext(android: const AudioContextAndroid(audioFocus: AndroidAudioFocus.none)));
        await p.setReleaseMode(ReleaseMode.stop);
        await p.setVolume(0.8);
        await p.setSource(AssetSource('am_thanh/$ten.wav'));
      }
      await p.setPlaybackRate(toc);
      await p.seek(Duration.zero);
      await p.resume();
    } catch (_) {
      _loiHieuUng = true; // thiết bị/ môi trường không có âm thanh: tắt hẳn, không ảnh hưởng ván chơi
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

  /// Đưa trình phát nhạc nền về đúng ý muốn mới nhất.
  Future<void> _dongBoNen() {
    _henBaiSau?.cancel();
    return _viecNen = _viecNen.then((_) async {
      if (_daDong) return;
      try {
        if (!_muonNen) {
          await _nen?.pause(); // luôn dừng được, kể cả khi trước đó có lỗi
          return;
        }
        if (_loiNen) return;
        final n = _nen ?? await _taoNen();
        if (!_daNapBai) {
          await n.setSource(AssetSource('am_thanh/${baiNhacNen[_bai]}'));
          _daNapBai = true;
        }
        if (_muonNen) await n.resume();
      } catch (_) {
        _loiNen = true;
      }
    });
  }

  Future<AudioPlayer> _taoNen() async {
    final n = _nen = taoTrinhPhat();
    n.onPlayerComplete.listen((_) => _hetBai(), onError: (_) => _loiNen = true);
    await n.setAudioContext(AudioContext(android: const AudioContextAndroid(audioFocus: AndroidAudioFocus.none)));
    await n.setReleaseMode(ReleaseMode.stop);
    await n.setVolume(0.45);
    return n;
  }

  void _hetBai() {
    _bai = (_bai + 1) % baiNhacNen.length;
    _daNapBai = false;
    _henBaiSau?.cancel();
    if (_muonNen && !_daDong) _henBaiSau = Timer(nghiGiuaBai, () => unawaited(_dongBoNen()));
  }

  Future<void> giaiPhong() async {
    _muonNen = false;
    _daDong = true;
    _henBaiSau?.cancel();
    await _viecNen;
    try {
      for (final p in _ho.values) {
        await p.dispose();
      }
      await _nen?.dispose();
    } catch (_) {}
    _ho.clear();
    _nen = null;
  }
}
