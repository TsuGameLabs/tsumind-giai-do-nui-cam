import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import 'giao_dien/man_phu.dart';

const thongTinGame = ThongTinGame(
  id: 'giai-do-nui-cam',
  ten: 'Giải Đố Núi Cấm',
  moTa: 'Thả và hợp nhất các vật phẩm Núi Cấm - từ giọt sương đến nóc nhà miền Tây - đừng để chúng chạm vạch đỏ!',
  phienBan: '1.0.0',
  logo: 'assets/logo.png',
  mauNhan: Color(0xFF2F77B5),
  trangWeb: 'game.tsumind.com/giai-do-nui-cam/',
  cachChoi: [
    ('Thả vật phẩm', 'Kéo ngang để ngắm, nhả tay để thả. Mỗi lần thả cách nhau một nhịp ngắn.', Icons.touch_app_rounded),
    ('Hai vật giống nhau hợp nhất', 'Hai vật cùng loại chạm nhau sẽ nhập thành vật lớn hơn và được điểm. Có 10 cấp từ Giọt Sương đến Nóc Nhà Miền Tây.', Icons.join_inner_rounded),
    ('Đừng chạm vạch đỏ', 'Vật nằm trên vạch đỏ quá 2,5 giây là thua. Dùng Hoa Núi mua vật hỗ trợ: Nước Hồ Thủy Liêm, Gió Bảy Núi, Gậy Tre.', Icons.warning_amber_rounded),
  ],
);

Future<void> main() => chayGame(thongTin: thongTinGame, manDau: (_) => const ManChinh());
