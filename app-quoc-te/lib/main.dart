import 'package:hop_nhat_hinh_tron/giao_dien/man_phu.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/ve_vat.dart';
import 'package:hop_nhat_hinh_tron/loi/tai_nguyen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

const thongTinBanQuocTe = ThongTinGame(
  id: 'hop-nhat-hinh-tron', // tiền tố kho lưu, không hiện ra cho người chơi
  ten: 'Dew to Peak',
  moTa: 'Drop and merge the treasures of a green mountain, from a dewdrop to the peak. Keep them below the red line!',
  phienBan: '1.0.0',
  logo: '$gocTaiNguyen/logo.png',
  mauNhan: Color(0xFF2F77B5),
  cachChoi: [
    ('Drop an item', 'Drag sideways to aim, then let go to drop. There is a short pause between drops.', Icons.touch_app_rounded),
    ('Two of a kind merge', 'Matching items that touch become a bigger one and score points. There are 10 levels, from Dewdrop to The Peak.', Icons.join_inner_rounded),
    ('Stay below the red line', 'The round ends when an item stays above the red line for 2.5 seconds. Spend Blossoms on boosters: Mountain Spring, Valley Wind and Bamboo Pole.', Icons.warning_amber_rounded),
  ],
);

Future<void> main() async {
  // Thiếu cờ thì chữ ra tiếng Việt và cổng cập nhật APK bật lên: dừng ngay thay vì để lọt lên Google Play.
  if (!banQuocTe) throw StateError('Dựng bản quốc tế phải có --dart-define=TSU_BAN_QUOC_TE=true');
  WidgetsFlutterBinding.ensureInitialized();
  await napAnhVat();
  // Chưa có phiên đăng nhập: bản này cần dự án Google Cloud riêng (ADR-0072 của bộ quy ước), xem ADR-0004.
  await chayGame(thongTin: thongTinBanQuocTe, manDau: (_) => const ManChinh());
}
