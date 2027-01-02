import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import 'giao_dien/man_phu.dart';
import 'giao_dien/ve_vat.dart';

const thongTinGame = ThongTinGame(
  id: 'hop-nhat-hinh-tron',
  ten: 'Hợp Nhất Hình Tròn',
  moTa: 'Thả và hợp nhất các vật phẩm Núi Cấm - từ giọt sương đến đỉnh Núi Cấm - đừng để chúng chạm vạch đỏ!',
  phienBan: '1.0.3',
  logo: 'assets/logo.png',
  mauNhan: Color(0xFF2F77B5),
  trangWeb: 'game.tsumind.com/hop-nhat-hinh-tron/',
  cachChoi: [
    ('Thả vật phẩm', 'Kéo ngang để ngắm, nhả tay để thả. Mỗi lần thả cách nhau một nhịp ngắn.', Icons.touch_app_rounded),
    ('Hai vật giống nhau hợp nhất', 'Hai vật cùng loại chạm nhau sẽ nhập thành vật lớn hơn và được điểm. Có 10 cấp từ Giọt Sương đến Đỉnh Núi Cấm.', Icons.join_inner_rounded),
    ('Đừng chạm vạch đỏ', 'Vật nằm trên vạch đỏ quá 2,5 giây là thua. Dùng Hoa Núi mua công cụ: Nước Suối Núi Cấm, Gió Bảy Núi, Gậy Tre. Mỗi lần dùng tốn 5 Hoa, mỗi ván tối đa 3 lần.', Icons.warning_amber_rounded),
  ],
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await napAnhVat();
  await chayGame(thongTin: thongTinGame, manDau: (_) => const ManChinh());
}
