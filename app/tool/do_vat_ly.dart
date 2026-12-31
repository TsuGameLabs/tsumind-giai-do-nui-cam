// ignore_for_file: avoid_print
import 'package:hop_nhat_hinh_tron/loi/vat_ly.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_pham.dart';

/// Đo thời gian một bước mô phỏng theo số vật: dart run tool/do_vat_ly.dart
void main() {
  for (final n in [10, 20, 30, 40, 60]) {
    final the = ThePhysics();
    for (var i = 0; i < n; i++) {
      the.danhSach.add(Bi(id: i, cap: (i * 7) % 5 + (i % 3), x: 60 + (i * 53) % (beRongBang - 120), y: chieuCaoBang - 40 - (i ~/ 6) * 70.0));
    }
    for (var i = 0; i < 120; i++) { the.buoc(); }
    final sw = Stopwatch()..start();
    const m = 600;
    for (var i = 0; i < m; i++) { the.buoc(); }
    print('n=${the.danhSach.length}: ${(sw.elapsedMicroseconds / m).toStringAsFixed(1)} µs/bước');
  }
}
