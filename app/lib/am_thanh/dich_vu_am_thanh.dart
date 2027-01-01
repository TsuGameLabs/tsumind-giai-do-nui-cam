/// Âm thanh riêng của trò chơi: hiệu ứng + nhạc nền, phát từ tệp trong gói (không mạng).
library;

import 'package:audioplayers/audioplayers.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

/// Trình phát không báo vị trí. Mặc định `audioplayers` hỏi vị trí phát qua kênh nền tảng ở MỖI khung hình suốt lúc đang phát:
/// nhạc nền chạy cả ván nên tốn CPU cả ván, mà trò chơi không dùng tới vị trí.
AudioPlayer taoTrinhPhat() => AudioPlayer()..positionUpdater = null;

class AmThanhGame {
  AmThanhGame(NoiLuu noi) : _kho = KhoLuu(noi: noi, tienTo: 'hop-nhat-hinh-tron.am-thanh', phienBan: 1) {
    final d = _kho.doc();
    _nhac = d['nhac'] as bool? ?? true;
    _hieuUng = d['hieu_ung'] as bool? ?? true;
  }

  final KhoLuu _kho;
  late bool _nhac, _hieuUng;
  final Map<String, AudioPlayer> _ho = {};
  AudioPlayer? _nen;
  bool _muonNen = false; // ý muốn mới nhất: tắt nhạc trong lúc đang nạp thì nạp xong không được phát
  bool _loi = false;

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
    if (!_hieuUng || !choPhep || _loi) return;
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
      _loi = true; // thiết bị/ môi trường không có âm thanh: tắt hẳn, không ảnh hưởng ván chơi
    }
  }

  Future<void> batNen({bool choPhep = true}) async {
    if (!_nhac || !choPhep || _loi) return;
    _muonNen = true;
    try {
      if (_nen == null) {
        final n = taoTrinhPhat();
        _nen = n;
        await n.setAudioContext(AudioContext(android: const AudioContextAndroid(audioFocus: AndroidAudioFocus.none)));
        await n.setReleaseMode(ReleaseMode.loop);
        await n.setVolume(0.25);
        await n.setSource(AssetSource('am_thanh/nen.wav'));
      }
      if (_muonNen) await _nen?.resume();
    } catch (_) {
      _loi = true;
    }
  }

  Future<void> tatNen() async {
    _muonNen = false;
    try {
      await _nen?.pause();
    } catch (_) {}
  }

  Future<void> giaiPhong() async {
    _muonNen = false;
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
