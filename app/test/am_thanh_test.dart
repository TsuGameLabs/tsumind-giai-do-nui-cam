import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/am_thanh/dich_vu_am_thanh.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

void main() {
  final kenhMay = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  test('trình phát không hỏi vị trí phát ở mỗi khung hình', () async {
    for (final kenh in ['xyz.luan/audioplayers', 'xyz.luan/audioplayers.global']) {
      kenhMay.setMockMethodCallHandler(MethodChannel(kenh), (_) async => null);
    }
    var daDong = false;
    // Có bộ cập nhật vị trí thì luồng này mở mãi; đã tắt thì là luồng rỗng, đóng ngay.
    taoTrinhPhat().onPositionChanged.listen(null, onDone: () => daDong = true);
    await pumpEventQueue();
    expect(daDong, isTrue);
  });

  group('nhạc nền', () {
    late Directory tam;
    late List<String> nhatKy; // bài đã nạp và lệnh phát/dừng, theo thứ tự
    late String idNen;
    String? lenhHong; // lệnh nền tảng giả lập bị lỗi

    Future<void> suKien(String id, Map<String, Object?> sk) => kenhMay.handlePlatformMessage(
          'xyz.luan/audioplayers/events/$id',
          const StandardMethodCodec().encodeSuccessEnvelope(sk),
          (_) {},
        );

    Future<void> cho([int ms = 60]) => Future<void>.delayed(Duration(milliseconds: ms));

    setUp(() {
      tam = Directory.systemTemp.createTempSync('am-thanh-test');
      nhatKy = [];
      lenhHong = null;
      kenhMay.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => tam.path);
      kenhMay.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global'), (_) async => null);
      kenhMay.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (goi) async {
        final thamSo = goi.arguments as Map;
        final id = thamSo['playerId'] as String;
        if (goi.method == lenhHong) throw PlatformException(code: 'hong');
        if (goi.method == 'create') {
          idNen = id;
          kenhMay.setMockMethodCallHandler(MethodChannel('xyz.luan/audioplayers/events/$id'), (_) async => null);
        }
        if (goi.method == 'setSourceUrl') {
          nhatKy.add((thamSo['url'] as String).split('/').last);
          unawaited(Future.microtask(() => suKien(id, {'event': 'audio.onPrepared', 'value': true})));
        }
        if (goi.method == 'seek') unawaited(Future.microtask(() => suKien(id, {'event': 'audio.onSeekComplete'})));
        if (goi.method == 'resume' || goi.method == 'pause') nhatKy.add(goi.method);
        return null;
      });
    });
    tearDown(() => tam.deleteSync(recursive: true));

    test('hết bài thì nghỉ rồi sang bài kế, hết vòng quay lại bài đầu', () async {
      final am = AmThanhGame(NoiLuuBoNho(), baiDau: 1, nghiGiuaBai: const Duration(milliseconds: 20));
      await am.batNen();
      expect(nhatKy, ['nen_2.ogg', 'resume']);
      for (final ke in ['nen_3.ogg', 'nen_1.ogg']) {
        nhatKy.clear();
        await suKien(idNen, {'event': 'audio.onComplete'});
        expect(nhatKy, isEmpty, reason: 'phải có khoảng nghỉ giữa hai bài');
        for (var i = 0; i < 250 && nhatKy.length < 2; i++) {
          await cho(20);
        }
        expect(nhatKy, [ke, 'resume']);
      }
      await am.giaiPhong();
    });

    test('tắt rồi bật giữa bài: phát tiếp bài đang dở, không nạp lại', () async {
      final am = AmThanhGame(NoiLuuBoNho(), baiDau: 0);
      await am.batNen();
      await am.tatNen();
      await am.batNen();
      expect(nhatKy, ['nen_1.ogg', 'resume', 'pause', 'resume']);
      await am.giaiPhong();
    });

    test('tắt nhạc trong lúc nghỉ giữa bài thì bài kế không tự phát; bật lại mới phát', () async {
      final am = AmThanhGame(NoiLuuBoNho(), baiDau: 0, nghiGiuaBai: const Duration(milliseconds: 20));
      await am.batNen();
      nhatKy.clear();
      await suKien(idNen, {'event': 'audio.onComplete'});
      await am.tatNen();
      await cho();
      expect(nhatKy, isNot(contains('resume')));
      await am.batNen();
      expect(nhatKy.sublist(nhatKy.length - 2), ['nen_2.ogg', 'resume']);
      await am.giaiPhong();
    });

    test('tắt ngay khi đang nạp thì không phát', () async {
      final am = AmThanhGame(NoiLuuBoNho(), baiDau: 0);
      final bat = am.batNen();
      await am.tatNen();
      await bat;
      expect(nhatKy, isNot(contains('resume')));
      await am.giaiPhong();
    });

    test('một hiệu ứng lỗi thì nhạc nền vẫn tắt và bật lại được', () async {
      final am = AmThanhGame(NoiLuuBoNho(), baiDau: 0);
      await am.batNen();
      nhatKy.clear();
      lenhHong = 'setPlaybackRate';
      await am.phat('tha');
      await am.tatNen();
      expect(nhatKy.where((l) => !l.endsWith('.wav')), ['pause']);
      await am.batNen();
      expect(nhatKy.last, 'resume');
      await am.giaiPhong();
    });

    test('nhạc nền lỗi thì hiệu ứng vẫn phát; bật lại nhạc thì thử lại', () async {
      final am = AmThanhGame(NoiLuuBoNho(), baiDau: 0);
      lenhHong = 'resume';
      await am.batNen();
      expect(nhatKy, ['nen_1.ogg']);
      nhatKy.clear();
      lenhHong = null;
      await am.phat('tha');
      expect(nhatKy, ['tha.wav', 'resume']);
      nhatKy.clear();
      await am.batNen();
      expect(nhatKy, ['resume']);
      await am.giaiPhong();
    });

    test('đủ tệp nhạc và tổng âm thanh trong ngân sách 1,5 MiB', () {
      final tep = Directory('assets/am_thanh').listSync().whereType<File>().toList();
      expect([for (final f in tep) f.uri.pathSegments.last], containsAll(baiNhacNen));
      expect(tep.fold<int>(0, (t, f) => t + f.lengthSync()), lessThanOrEqualTo(1536 * 1024));
    });
  });
}
