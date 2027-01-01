import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/am_thanh/dich_vu_am_thanh.dart';

void main() {
  testWidgets('trình phát không hỏi vị trí phát ở mỗi khung hình', (t) async {
    for (final kenh in ['xyz.luan/audioplayers', 'xyz.luan/audioplayers.global']) {
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(kenh), (_) async => null);
    }
    var daDong = false;
    // Có bộ cập nhật vị trí thì luồng này mở mãi; đã tắt thì là luồng rỗng, đóng ngay.
    taoTrinhPhat().onPositionChanged.listen(null, onDone: () => daDong = true);
    await t.pump();
    expect(daDong, isTrue);
  });
}
