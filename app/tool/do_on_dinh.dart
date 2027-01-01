// ignore_for_file: avoid_print
// Đo độ yên của chồng vật: `dart run tool/do_on_dinh.dart`. Thế chồng giống `khung_vat_ly_test.dart`, thêm ván thả thật.
import 'dart:math' as math;

import 'package:hop_nhat_hinh_tron/loi/van_choi.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_ly.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_pham.dart';

void main(List<String> a) {
  if (a.isNotEmpty) {
    pCanLan = double.parse(a[0]); pCham = double.parse(a[1]); pBam = double.parse(a[2]); pNay = double.parse(a[3]); pMu = double.parse(a[4]); pLap = int.parse(a[5]); pGiu = int.parse(a[6]); pBamDap = double.parse(a[7]);
  }
  final dau = a.length > 8 ? int.parse(a[8]) : 0;
  var rung = 0, troi = 0;
  var maxRung = 0.0, maxTroi = 0.0, lan = 0.0;
  for (var hat = dau * 120; hat < dau * 120 + 120; hat++) {
    final r = math.Random(hat);
    final the = ThePhysics();
    for (var i = 0; i < 24; i++) {
      final bk = dsVatPham[i % 5].banKinh;
      the.danhSach.add(Bi(id: i, cap: i % 5, x: bk + r.nextDouble() * (beRongBang - 2 * bk), y: 60.0 + (i ~/ 5) * 130));
    }
    for (var i = 0; i < 120 * 12; i++) {
      the.buoc();
    }
    final truoc = [for (final b in the.danhSach) (b.x, b.y)];
    var mr = 0.0, mt = 0.0;
    for (var i = 0; i < 120; i++) {
      the.buoc();
      for (final b in the.danhSach) {
        mr = math.max(mr, math.max((b.x - b.xTruoc).abs(), (b.y - b.yTruoc).abs()));
      }
    }
    for (final (i, b) in the.danhSach.indexed) {
      mt = math.max(mt, math.max((b.x - truoc[i].$1).abs(), (b.y - truoc[i].$2).abs()));
      for (final c in the.danhSach.skip(i + 1)) {
        final d = math.sqrt((b.x - c.x) * (b.x - c.x) + (b.y - c.y) * (b.y - c.y));
        lan = math.max(lan, b.banKinh + c.banKinh - d);
      }
    }
    if (mr >= 0.25) rung++;
    if (mt >= 0.5) troi++;
    maxRung = math.max(maxRung, mr);
    maxTroi = math.max(maxTroi, mt);
  }
  print('120 thế chồng: rung $rung (tối đa ${maxRung.toStringAsFixed(2)}/bước), trôi $troi (tối đa ${maxTroi.toStringAsFixed(1)}/giây), lấn nhau tối đa ${lan.toStringAsFixed(2)}');
  final tg = <double>[];
  for (var hat = dau * 40 + 1; hat <= dau * 40 + 40; hat++) {
    final v = VanChoi(hatGiong: hat);
    for (var i = 0; i < 40 && !v.ketThuc; i++) {
      v.ngam(40.0 + (i * 137 + hat * 31) % 400);
      v.tha();
      for (var j = 0; j < 84; j++) {
        v.tien(buocMoPhong);
      }
    }
    var j = 0;
    while (!v.dungYen && !v.ketThuc && j < 20 * 120) {
      v.tien(buocMoPhong);
      j++;
    }
    if (!v.ketThuc) tg.add(j / 120);
  }
  tg.sort();
  print('  lâu: ${tg.reversed.take(4).map((v) => v.toStringAsFixed(1)).join(' ')}');
  print('Thả 40 vật, ${tg.length}/40 ván còn: yên sau trung vị ${tg[tg.length ~/ 2].toStringAsFixed(2)} s, p90 ${tg[tg.length * 9 ~/ 10].toStringAsFixed(2)} s, lâu nhất ${tg.last.toStringAsFixed(2)} s');
}
