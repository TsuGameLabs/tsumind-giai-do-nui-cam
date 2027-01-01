// Chạy ở CẢ hai bản: `flutter test` và `flutter test --dart-define=TSU_BAN_QUOC_TE=true test/ban_quoc_te_test.dart`.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

/// Chữ chỉ có trong tiếng Việt.
final chuViet = RegExp('[ăâđêôơưàáảãạằắẳẵặầấẩẫậèéẻẽẹềếểễệìíỉĩịòóỏõọồốổỗộờớởỡợùúủũụừứửữựỳýỷỹỵ]', caseSensitive: false);

/// Bỏ mọi lời gọi `dich(...)`, giữ nguyên số dòng: chữ Việt còn lại là chữ chưa có bản tiếng Anh.
String _boDich(String s) {
  final ra = StringBuffer();
  var i = 0;
  while (i < s.length) {
    if (!s.startsWith('dich(', i)) {
      ra.write(s[i++]);
      continue;
    }
    var sau = 0;
    do {
      if (s[i] == '(') sau++;
      if (s[i] == ')') sau--;
      if (s[i] == '\n') ra.write('\n');
      i++;
    } while (i < s.length && (sau > 0 || s[i - 1] != ')'));
  }
  return ra.toString();
}

void main() {
  test('dich chọn đúng thứ tiếng theo cờ lúc dựng', () {
    expect(dich('Cài đặt', 'Settings'), banQuocTe ? 'Settings' : 'Cài đặt');
  });

  test('mọi chuỗi tiếng Việt ở màn chung đều có bản tiếng Anh', () {
    for (final tep in ['lib/src/man_hinh.dart', 'lib/src/ung_dung.dart', 'lib/src/tai_khoan/man_tai_khoan.dart']) {
      final goc = File(tep).existsSync() ? tep : 'goi/tsumind_game_kit/$tep';
      var trongNhanhViet = false;
      for (final (i, dong) in _boDich(File(goc).readAsStringSync()).split('\n').indexed) {
        final d = dong.trimLeft();
        if (d.startsWith('//') || d.startsWith('assert(')) continue; // lời assert chỉ người viết mã thấy
        // Nhánh tiếng Việt viết bằng `banQuocTe ? '...' : '...'` kéo dài tới dòng kết thúc bằng dấu phẩy.
        if (d.startsWith(": '")) trongNhanhViet = true;
        final ma = dong.split(' // ').first;
        if (!trongNhanhViet && !ma.contains('dich(')) {
          for (final m in RegExp("'[^']*'").allMatches(ma)) {
            expect(chuViet.hasMatch(m[0]!), isFalse, reason: '$tep:${i + 1} chưa có bản tiếng Anh: ${m[0]}');
          }
        }
        if (trongNhanhViet && d.endsWith(',')) trongNhanhViet = false;
      }
    }
  });
}
