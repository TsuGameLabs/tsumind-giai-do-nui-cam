import 'package:dang_nhap_google/dang_nhap_google.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import 'giao_dien/man_phu.dart';
import 'giao_dien/ve_vat.dart';
import 'loi/bo_suu_tap.dart';
import 'loi/vi_hoa.dart';

const thongTinGame = ThongTinGame(
  id: 'hop-nhat-hinh-tron',
  ten: 'Hợp Nhất Hình Tròn',
  moTa: 'Thả và hợp nhất các vật phẩm Núi Cấm - từ giọt sương đến đỉnh Núi Cấm - đừng để chúng chạm vạch đỏ!',
  phienBan: '1.0.1',
  logo: 'assets/logo.png',
  mauNhan: Color(0xFF2F77B5),
  trangWeb: 'game.tsumind.com/hop-nhat-hinh-tron/',
  cachChoi: [
    ('Thả vật phẩm', 'Kéo ngang để ngắm, nhả tay để thả. Mỗi lần thả cách nhau một nhịp ngắn.', Icons.touch_app_rounded),
    ('Hai vật giống nhau hợp nhất', 'Hai vật cùng loại chạm nhau sẽ nhập thành vật lớn hơn và được điểm. Có 10 cấp từ Giọt Sương đến Đỉnh Núi Cấm.', Icons.join_inner_rounded),
    ('Đừng chạm vạch đỏ', 'Vật nằm trên vạch đỏ quá 2,5 giây là thua. Dùng Hoa Núi mua vật hỗ trợ: Nước Suối Núi Cấm, Gió Bảy Núi, Gậy Tre.', Icons.warning_amber_rounded),
  ],
);

/// Ba kho được sao lưu. Cài đặt và âm lượng ở lại trên máy.
const khoTienDo = [
  KhoTienDo(tienTo: 'hop-nhat-hinh-tron.ky-luc', phienBan: 1, ghep: SoKyLuc.ghep),
  ViHoa.kho,
  BoSuuTap.kho,
];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await napAnhVat();
  await chayGame(
    thongTin: thongTinGame,
    manDau: (_) => const ManChinh(),
    phien: (noi) => PhienChoi(goc: noi, idGame: thongTinGame.id, kho: khoTienDo, cach: CachDangNhapGoogle(idGame: thongTinGame.id)),
  );
}
