import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import 'giao_dien/man_phu.dart';
import 'giao_dien/ve_vat.dart';

/// Id giữ nguyên ở cả hai bản: là tiền tố kho lưu, không hiện ra cho người chơi.
const thongTinGame = banQuocTe ? _banAnh : _banViet;

const _banViet = ThongTinGame(
  id: 'hop-nhat-hinh-tron',
  ten: 'Hợp Nhất Hình Tròn',
  moTa: 'Thả và hợp nhất các vật phẩm Núi Cấm - từ giọt sương đến đỉnh Núi Cấm - đừng để chúng chạm vạch đỏ!',
  phienBan: '1.0.0',
  logo: 'assets/logo.png',
  mauNhan: Color(0xFF2F77B5),
  trangWeb: 'game.tsumind.com/hop-nhat-hinh-tron/',
  cachChoi: [
    ('Thả vật phẩm', 'Kéo ngang để ngắm, nhả tay để thả. Mỗi lần thả cách nhau một nhịp ngắn.', Icons.touch_app_rounded),
    ('Hai vật giống nhau hợp nhất', 'Hai vật cùng loại chạm nhau sẽ nhập thành vật lớn hơn và được điểm. Có 10 cấp từ Giọt Sương đến Đỉnh Núi Cấm.', Icons.join_inner_rounded),
    ('Đừng chạm vạch đỏ', 'Vật nằm trên vạch đỏ quá 2,5 giây là thua. Dùng Hoa Núi mua vật hỗ trợ: Nước Suối Núi Cấm, Gió Bảy Núi, Gậy Tre.', Icons.warning_amber_rounded),
  ],
);

const _banAnh = ThongTinGame(
  id: 'hop-nhat-hinh-tron',
  ten: 'Dew to Peak',
  moTa: 'Drop and merge the treasures of a green mountain, from a dewdrop to the peak. Keep them below the red line!',
  phienBan: '1.0.0',
  logo: 'assets/logo.png',
  mauNhan: Color(0xFF2F77B5),
  cachChoi: [
    ('Drop an item', 'Drag sideways to aim, then let go to drop. There is a short pause between drops.', Icons.touch_app_rounded),
    ('Two of a kind merge', 'Matching items that touch become a bigger one and score points. There are 10 levels, from Dewdrop to The Peak.', Icons.join_inner_rounded),
    ('Stay below the red line', 'The round ends when an item stays above the red line for 2.5 seconds. Spend Blossoms on boosters: Mountain Spring, Valley Wind and Bamboo Pole.', Icons.warning_amber_rounded),
  ],
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await napAnhVat();
  await chayGame(thongTin: thongTinGame, manDau: (_) => const ManChinh());
}
