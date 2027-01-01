import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/am_thanh/dich_vu_am_thanh.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

void main() {
  final kenhMay = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  group('nhạc nền', () {
    late Directory tam;
    late List<String> nhatKy; // bài đã nạp và lệnh phát/dừng, theo thứ tự
    int? phien; // màn chơi đang giữ nhạc nền
    String? lenhHong; // lệnh nền tảng giả lập bị lỗi

    Future<void> hetBai(int? cua) =>
        kenhMay.handlePlatformMessage(kenhAmThanh.name, const StandardMethodCodec().encodeMethodCall(MethodCall('hetBai', cua)), (_) {});

    Future<void> cho([int ms = 60]) => Future<void>.delayed(Duration(milliseconds: ms));

    setUp(() {
      tam = Directory.systemTemp.createTempSync('am-thanh-test');
      nhatKy = [];
      lenhHong = null;
      kenhMay.setMockMethodCallHandler(kenhAmThanh, (goi) async {
        if (goi.method == lenhHong) throw PlatformException(code: 'hong');
        final ts = goi.arguments;
        switch (goi.method) {
          case 'napNen':
            phien = (ts as Map)['phien'] as int;
            nhatKy.add((ts['tep'] as String).split('assets/am_thanh/').last);
          case 'hieuUng':
            nhatKy.add('${((ts as Map)['tep'] as String).split('assets/am_thanh/').last} x${ts['toc']}');
          default:
            nhatKy.add(goi.method);
        }
        return null;
      });
    });
    tearDown(() => tam.deleteSync(recursive: true));

    test('hết bài thì nghỉ rồi sang bài kế, hết vòng quay lại bài đầu', () async {
      final am = AmThanhGame(NoiLuuBoNho(), baiDau: 1, nghiGiuaBai: const Duration(milliseconds: 20));
      await am.batNen();
      expect(nhatKy, ['nen_2.ogg', 'phatNen']);
      for (final ke in ['nen_3.ogg', 'nen_1.ogg']) {
        nhatKy.clear();
        await hetBai(phien);
        expect(nhatKy, isEmpty, reason: 'phải có khoảng nghỉ giữa hai bài');
        for (var i = 0; i < 250 && nhatKy.length < 2; i++) {
          await cho(20);
        }
        expect(nhatKy, [ke, 'phatNen']);
      }
      await am.giaiPhong();
    });

    test('tắt rồi bật giữa bài: phát tiếp bài đang dở, không nạp lại', () async {
      final am = AmThanhGame(NoiLuuBoNho(), baiDau: 0);
      await am.batNen();
      await am.tatNen();
      await am.batNen();
      expect(nhatKy, ['nen_1.ogg', 'phatNen', 'dungNen', 'phatNen']);
      await am.giaiPhong();
    });

    test('tắt nhạc trong lúc nghỉ giữa bài thì bài kế không tự phát; bật lại mới phát', () async {
      final am = AmThanhGame(NoiLuuBoNho(), baiDau: 0, nghiGiuaBai: const Duration(milliseconds: 20));
      await am.batNen();
      nhatKy.clear();
      await hetBai(phien);
      await am.tatNen();
      await cho();
      expect(nhatKy, isNot(contains('phatNen')));
      await am.batNen();
      expect(nhatKy.sublist(nhatKy.length - 2), ['nen_2.ogg', 'phatNen']);
      await am.giaiPhong();
    });

    test('tắt ngay khi đang nạp thì không phát', () async {
      final am = AmThanhGame(NoiLuuBoNho(), baiDau: 0);
      final bat = am.batNen();
      await am.tatNen();
      await bat;
      expect(nhatKy, isNot(contains('phatNen')));
      await am.giaiPhong();
    });

    test('hiệu ứng lỗi thì nhạc nền vẫn tắt, bật lại và đóng được', () async {
      for (final hong in ['napHieuUng', 'hieuUng']) {
        final am = AmThanhGame(NoiLuuBoNho(), baiDau: 0);
        await am.batNen();
        lenhHong = hong;
        await am.phat('tha');
        nhatKy.clear();
        await am.phat('tha');
        await am.tatNen();
        await am.batNen();
        await am.giaiPhong();
        expect(nhatKy, ['dungNen', 'phatNen', 'dongNen']);
      }
    });

    test('nhạc nền lỗi thì hiệu ứng vẫn phát; bật lại nhạc thì thử lại', () async {
      final am = AmThanhGame(NoiLuuBoNho(), baiDau: 0);
      lenhHong = 'phatNen';
      await am.batNen();
      expect(nhatKy, ['nen_1.ogg']);
      nhatKy.clear();
      lenhHong = null;
      await am.phat('tha');
      expect(nhatKy, ['napHieuUng', 'tha.wav x1.0']);
      nhatKy.clear();
      await am.batNen();
      expect(nhatKy, ['phatNen']);
      await am.giaiPhong();
    });

    test('hiệu ứng nạp một lần lúc mở màn, lúc chơi mỗi lần phát đúng một lệnh', () async {
      final am = AmThanhGame(NoiLuuBoNho());
      await am.chuanBi();
      await am.phat('gop', toc: 1.2);
      await am.phat('gop');
      expect(nhatKy, ['napHieuUng', 'gop.wav x1.2', 'gop.wav x1.0']);
      await am.giaiPhong();
    });

    test('bật hiệu ứng giữa ván thì nạp ngay, không đợi tới lần phát đầu', () async {
      final am = AmThanhGame(NoiLuuBoNho());
      await am.datHieuUng(false);
      await am.chuanBi();
      expect(nhatKy, isEmpty);
      await am.datHieuUng(true);
      expect(nhatKy, ['napHieuUng']);
      await am.giaiPhong();
    });

    test('bài không nạp được thì lần bật sau thử bài kế', () async {
      final am = AmThanhGame(NoiLuuBoNho(), baiDau: 0);
      lenhHong = 'napNen';
      await am.batNen();
      expect(nhatKy, isEmpty);
      lenhHong = null;
      await am.batNen();
      expect(nhatKy, ['nen_2.ogg', 'phatNen']);
      await am.giaiPhong();
    });

    test('sự kiện hết bài đến muộn của màn cũ không động tới màn mới', () async {
      final cu = AmThanhGame(NoiLuuBoNho(), baiDau: 0);
      await cu.batNen();
      final phienCu = phien;
      final moi = AmThanhGame(NoiLuuBoNho(), baiDau: 1, nghiGiuaBai: Duration.zero);
      await moi.batNen();
      await cu.giaiPhong();
      expect(phien, isNot(phienCu));
      nhatKy.clear();
      await hetBai(phienCu);
      await cho();
      expect(nhatKy, isEmpty);
      await moi.giaiPhong();
    });

    test('đủ tệp hiệu ứng, đủ tệp nhạc và tổng âm thanh trong ngân sách 1,5 MiB', () {
      final tep = Directory('assets/am_thanh').listSync().whereType<File>().toList();
      expect([for (final f in tep) f.uri.pathSegments.last], containsAll([...baiNhacNen, for (final t in tenHieuUng) '$t.wav']));
      expect(tep.fold<int>(0, (t, f) => t + f.lengthSync()), lessThanOrEqualTo(1536 * 1024));
    });
  });
}
