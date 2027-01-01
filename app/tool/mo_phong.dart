// ignore_for_file: avoid_print
// Mô phỏng cân bằng không giao diện: `dart run tool/mo_phong.dart [số ván] [hạt đầu] [kheo|ngau]`.
// Có đủ ba tham số thì in từng điểm, để chia ván chạy song song rồi gộp lại.
// Hai bot: ngẫu nhiên và "khéo" (thả lên vật cùng cấp đang cầm nếu có).
import 'dart:math' as math;

import 'package:hop_nhat_hinh_tron/loi/van_choi.dart';

int chayVan(int hatGiong, bool kheo) {
  final v = VanChoi(hatGiong: hatGiong);
  final rng = math.Random(hatGiong + 99);
  var luot = 0;
  while (!v.ketThuc && luot < 600) {
    var x = 30.0 + rng.nextDouble() * 420;
    if (kheo) {
      final cung = v.bi.where((b) => b.cap == v.capDangCam).toList();
      if (cung.isNotEmpty) {
        cung.sort((a, b) => b.y.compareTo(a.y));
        x = cung.first.x;
      }
    }
    v.ngam(x);
    while (!v.thaDuoc && !v.ketThuc) {
      v.tien(1 / 60);
    }
    v.tha();
    for (var i = 0; i < 30 && !v.ketThuc; i++) {
      v.tien(1 / 60);
    }
    luot++;
  }
  return v.diem;
}

void main(List<String> args) {
  final n = args.isEmpty ? 100 : int.parse(args.first);
  if (args.length > 2) {
    final dau = int.parse(args[1]);
    print([for (var i = 0; i < n; i++) chayVan(dau + i, args[2] == 'kheo')].join('\n'));
    return;
  }
  for (final kheo in [false, true]) {
    final d = [for (var i = 1; i <= n; i++) chayVan(i, kheo)]..sort();
    final tb = d.reduce((a, b) => a + b) / n;
    int sao(int s) => d.where((e) => e >= s).length * 100 ~/ n;
    print('${kheo ? "khéo    " : "ngẫu nhiên"}: n=$n tb=${tb.round()} '
        'trung vị=${d[n ~/ 2]} p10=${d[n ~/ 10]} p90=${d[n * 9 ~/ 10]} '
        '>=2000:${sao(2000)}% >=5000:${sao(5000)}% >=9000:${sao(9000)}%');
  }
}
