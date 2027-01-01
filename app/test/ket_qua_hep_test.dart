import 'package:flutter_test/flutter_test.dart';
import 'package:hop_nhat_hinh_tron/giao_dien/ket_qua.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('hộp kết quả không tràn ở máy 320 dp, chữ phóng 2 lần', (t) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(MaterialApp(
      home: Builder(
        builder: (c) => TextButton(
          onPressed: () => moKetQuaGiaiDo(c, diem: 12345, sao: 3, capCaoNhat: 9, soLanGop: 120, kyLucMoi: true, soLieu: const [
            ('Vật cao nhất', 'Bánh Xèo Rau Rừng'),
            ('Số lần hợp nhất', '120'),
          ]),
          child: const Text('mở'),
        ),
      ),
    ));
    await t.tap(find.text('mở'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.text('Chơi lại'), findsOneWidget);
  });
}
