// Chạy với `--dart-define=TSU_BAN_QUOC_TE=true` (CI). Không có cờ thì chỉ kiểm bản Việt Nam giữ nguyên.
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/loi/bo_suu_tap.dart';
import 'package:hop_nhat_hinh_tron/loi/vat_pham.dart';
import 'package:hop_nhat_hinh_tron/main.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

final chuViet = RegExp('[ăâđêôơưàáảãạằắẳẵặầấẩẫậèéẻẽẹềếểễệìíỉĩịòóỏõọồốổỗộờớởỡợùúủũụừứửữựỳýỷỹỵ]', caseSensitive: false);

void main() {
  test('tên, hướng dẫn, vật phẩm đúng thứ tiếng của bản đang dựng', () {
    const t = thongTinGame;
    expect(t.ten, banQuocTe ? 'Dew to Peak' : 'Hợp Nhất Hình Tròn');
    expect(gioiThieuCap, hasLength(dsVatPham.length));
    if (!banQuocTe) return;
    expect(t.trangWeb, isNull);
    for (final c in [t.ten, t.moTa, for (final (a, b, _) in t.cachChoi) '$a $b', ...gioiThieuCap, for (final v in dsVatPham) v.tenHienThi]) {
      expect(chuViet.hasMatch(c), isFalse, reason: c);
    }
  });
}
