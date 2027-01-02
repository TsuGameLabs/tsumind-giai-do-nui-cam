import 'dart:async';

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
    builder: (c) => _hopKetQua(
      c,
      diem: diem,
      sao: sao,
      capCaoNhat: capCaoNhat,
      soLanGop: soLanGop,
      kyLucMoi: kyLucMoi,
      soLieu: soLieu,
    ),
  );
  return r ?? LuaChonKetQua.veManChinh;
}

/// Vẽ mồi hộp kết quả (gần như trong suốt, không nhận chạm) sau khi màn chơi đã mở, để lần mở thật không phải dựng phông,
/// biểu tượng và đổ bóng lần đầu. Trả về hàm huỷ, gọi khi màn chơi đóng.
VoidCallback veMoiHopKetQua(BuildContext context) {
  OverlayEntry? muc;
  Timer? hen;
  void go() {
    muc?.remove();
    muc?.dispose();
    muc = null;
  }

  hen = Timer(const Duration(seconds: 1), () {
    muc = OverlayEntry(
      builder: (c) => IgnorePointer(
        child: ExcludeSemantics(
          child: ExcludeFocus(
            child: Opacity(
              opacity: 0.01,
              child: _hopKetQua(
                c,
                diem: 0,
                sao: 1,
                capCaoNhat: 0,
                soLanGop: 0,
                kyLucMoi: true,
                soLieu: const [('Điểm', '0'), ('Vật cao nhất', '0')],
              ),
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(muc!);
    hen = Timer(const Duration(milliseconds: 300), go);
  });
  return () {
    hen?.cancel();
    go();
  };
}

Widget _hopKetQua(
  BuildContext c, {
  required int diem,
  required int sao,
  required int capCaoNhat,
  required int soLanGop,
  required bool kyLucMoi,
  required List<(String, String)> soLieu,
}) {
  final tt = Theme.of(c).textTheme;
  // Bề rộng cố định: `AlertDialog` đo bề rộng nội dung qua hai lượt dàn trang, làm khung mở hộp trễ.
  return Dialog(
    // Như `AlertDialog`: trình đọc màn hình đọc tên hộp khi mở.
    child: Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: SizedBox(
        width: 328,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                namesRoute: true,
                container: true,
                child: Text(
                  'Hết chỗ rồi!',
                  style: tt.headlineSmall,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      HangSao(sao: sao, co: 44),
                      if (kyLucMoi) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Kỷ lục mới!',
                          style: tt.titleMedium?.copyWith(
                            color: TokenTsuMind.thanhCong,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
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
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(right: 12),
                                  child: Text(nhan, style: tt.bodyLarge),
                                ),
                                Text(gt, style: tt.titleMedium),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () =>
                              Navigator.pop(c, LuaChonKetQua.choiLai),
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
                              await chiaSeTheKetQua(
                                diem: diem,
                                sao: sao,
                                capCaoNhat: capCaoNhat,
                                soLanGop: soLanGop,
                              );
                            } catch (_) {
                              if (c.mounted) {
                                ScaffoldMessenger.of(c).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Không tạo được thẻ ảnh trên máy này.',
                                    ),
                                  ),
                                );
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
                        child: TextButton(
                          onPressed: () =>
                              Navigator.pop(c, LuaChonKetQua.veManChinh),
                          child: const Text('Về màn chính'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
