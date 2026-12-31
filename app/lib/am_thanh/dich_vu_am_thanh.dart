/// Âm thanh riêng của trò chơi: hiệu ứng + nhạc nền, phát từ tệp trong gói (không mạng).
library;

import 'package:audioplayers/audioplayers.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

class AmThanhGame {
  AmThanhGame(NoiLuu noi) : _kho = KhoLuu(noi: noi, tienTo: 'giai-do-nui-cam.am-thanh', phienBan: 1) {
    final d = _kho.doc();
    _nhac = d['nhac'] as bool? ?? true;
    _hieuUng = d['hieu_ung'] as bool? ?? true;
  }

  final KhoLuu _kho;
  late bool _nhac, _hieuUng;
  final List<AudioPlayer> _ho = [];
  int _luot = 0;
  AudioPlayer? _nen;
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
      if (_ho.length < 4) { final n = AudioPlayer(); await n.setPlayerMode(PlayerMode.lowLatency); _ho.add(n); }
      final p = _ho[_luot++ % _ho.length];
      await p.setPlaybackRate(toc);
      await p.play(AssetSource('am_thanh/$ten.wav'), volume: 0.8);
    } catch (_) {
      _loi = true; // thiết bị/ môi trường không có âm thanh: tắt hẳn, không ảnh hưởng ván chơi
    }
  }

  Future<void> batNen({bool choPhep = true}) async {
    if (!_nhac || !choPhep || _loi) return;
    try {
      _nen ??= AudioPlayer();
      await _nen!.setReleaseMode(ReleaseMode.loop);
      await _nen!.play(AssetSource('am_thanh/nen.wav'), volume: 0.25);
    } catch (_) {
      _loi = true;
    }
  }

  Future<void> tatNen() async {
    try {
      await _nen?.pause();
    } catch (_) {}
  }

  Future<void> giaiPhong() async {
    try {
      for (final p in _ho) {
        await p.dispose();
      }
      await _nen?.dispose();
    } catch (_) {}
    _ho.clear();
    _nen = null;
  }
}
