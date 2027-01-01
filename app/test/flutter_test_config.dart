import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/ve_vat.dart';

/// App thật nạp ảnh vật phẩm trước khi mở màn đầu; test cũng vậy để thấy đúng hình người chơi thấy.
Future<void> testExecutable(FutureOr<void> Function() chay) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await napAnhVat();
  await chay();
}
