import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/the_ket_qua.dart';

void main() {
  testWidgets('vẽ được thẻ kết quả 1080x1350', (t) async {
    await t.runAsync(() async {
      final img = await veTheKetQua(diem: 3200, sao: 2, capCaoNhat: 6, soLanGop: 41);
      expect((img.width, img.height), (1080, 1350));
    });
  });
}
