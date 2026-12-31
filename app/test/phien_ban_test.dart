import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/main.dart';

void main() {
  // Cổng cập nhật so `thongTinGame.phienBan` với bản kê; lệch pubspec thì bản mới tự nhận là bản cũ và bị khoá mãi.
  test('phienBan trong main.dart khớp pubspec.yaml', () {
    final dong = File('pubspec.yaml').readAsLinesSync().firstWhere((d) => d.startsWith('version:'));
    expect(thongTinGame.phienBan, dong.split(':')[1].trim().split('+').first);
  });
}
