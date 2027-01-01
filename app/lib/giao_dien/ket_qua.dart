import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import 'the_ket_qua.dart';

/// Hộp kết quả cuối ván: số liệu, chơi lại, chia sẻ thẻ ảnh (lưu tạm trên máy, không mạng), về màn chính.
Future<LuaChonKetQua> moKetQuaGiaiDo(
  BuildContext context, {
  required int diem,
  required int sao,
  required int capCaoNhat,
  required int soLanGop,
  required bool kyLucMoi,
  required List<(String, String)> soLieu,
}) async {
  final r = await showDialog<LuaChonKetQua>(
    context: context,
    barrierDismissible: false,
    builder: (c) {
      final tt = Theme.of(c).textTheme;
      return AlertDialog(
        title: const Text('Hết chỗ rồi!', textAlign: TextAlign.center),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HangSao(sao: sao, co: 44),
              if (kyLucMoi) ...[
                const SizedBox(height: 8),
                Text('Kỷ lục mới!', style: tt.titleMedium?.copyWith(color: TokenTsuMind.thanhCong, fontWeight: FontWeight.w800)),
              ],
              const SizedBox(height: 16),
              for (final (nhan, gt) in soLieu)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  // Màn hẹp hoặc chữ lớn: giá trị xuống dòng thay vì tràn ngang.
                  child: SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      // Khoảng cách nằm trong phần tử để hộp tính đủ bề rộng; `spacing` của Wrap không được tính.
                      children: [Padding(padding: const EdgeInsets.only(right: 12), child: Text(nhan, style: tt.bodyLarge)), Text(gt, style: tt.titleMedium)],
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop(c, LuaChonKetQua.choiLai),
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Chơi lại'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    try {
                      await chiaSeTheKetQua(diem: diem, sao: sao, capCaoNhat: capCaoNhat, soLanGop: soLanGop);
                    } catch (_) {
                      if (c.mounted) {
                        ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('Không tạo được thẻ ảnh trên máy này.')));
                      }
                    }
                  },
                  icon: const Icon(Icons.ios_share_rounded),
                  label: const Text('Chia sẻ thẻ kết quả'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: TextButton(onPressed: () => Navigator.pop(c, LuaChonKetQua.veManChinh), child: const Text('Về màn chính')),
              ),
            ],
          ),
        ),
      );
    },
  );
  return r ?? LuaChonKetQua.veManChinh;
}
