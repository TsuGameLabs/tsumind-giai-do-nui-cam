import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/services.dart' show rootBundle;

import '../loi/tai_nguyen.dart';
import '../loi/vat_pham.dart';
import 'o_anh_vat.dart';

// ---- Tấm ảnh chung của mọi vật phẩm ----
// Ảnh 3D kết xuất sẵn (`tools/vat-pham/`), xếp trong một tấm nên mỗi khung cả bảng chỉ là một lệnh vẽ. Mỗi vật gồm ô thân xoay theo
// vật và ô ánh sáng dùng chung đứng yên, vì nguồn sáng không quay theo vật. Nạp xong TRƯỚC khi mở màn đầu: nếu đợi tới lúc vào ván
// thì khung đầu bị khựng.

Image? _tam;

/// Giải mã tấm ảnh vật phẩm. Gọi một lần lúc khởi động; hỏng ảnh thì trò chơi vẫn chạy với hình tròn màu.
Future<void> napAnhVat() async {
  if (_tam != null) return;
  try {
    final dem = await ImmutableBuffer.fromUint8List(Uint8List.sublistView(await rootBundle.load('$gocTaiNguyen/vat_pham.webp')));
    final bo = await instantiateImageCodecFromBuffer(dem);
    _tam = (await bo.getNextFrame()).image;
    bo.dispose();
  } catch (_) {}
}

/// Vật vạn năng nằm ở ô cuối.
int _o(int cap, bool vanNang) => vanNang ? soCap : cap;

final Paint _paintAnh = Paint();

/// Cách lọc khi vẽ ảnh có [matDo] điểm ảnh/đơn vị ra màn có [tiLe] điểm ảnh/đơn vị. Thu nhỏ chưa tới một nửa thì lọc thường đã mịn;
/// chỉ màn mật độ thấp mới cần mipmap, vốn tốn GPU hơn.
FilterQuality locAnh(double tiLe, double matDo) => tiLe >= matDo / 2 ? FilterQuality.low : FilterQuality.medium;

/// Đặt cách lọc của mọi vật theo cỡ màn; gọi ở đầu mỗi khung.
void datTiLeVe(double tiLe) => _paintAnh.filterQuality = locAnh(tiLe, matDoAnhVat);

/// Gom các vật của một khung rồi vẽ bằng đúng một lệnh.
class LoVat {
  LoVat(int soVat)
      : _bien = Float32List(soVat * 8),
        _nguon = Float32List(soVat * 8);

  final Float32List _bien, _nguon;
  final List<(int, Offset, double)> _tron = []; // đường lui khi không có ảnh
  int _n = 0;

  /// [r] là bán kính hiện tại (vật đang lớn dần thì nhỏ hơn bán kính gốc của cấp), [goc] là góc xoay (radian).
  void them(int cap, Offset c, double r, {bool vanNang = false, double goc = 0}) {
    if (_tam == null) {
      _tron.add((cap, c, r));
      return;
    }
    final o = oVat[_o(cap, vanNang)];
    final k = 2 * r / (o.$3 - 2 * leO);
    _them(o, c, k * math.cos(goc), k * math.sin(goc));
    _them(oSang, c, 2 * r / (oSang.$3 - 2 * leO), 0);
  }

  void _them((double, double, double) o, Offset c, double cos, double sin) {
    final tam = o.$3 / 2;
    _bien[_n] = cos;
    _bien[_n + 1] = sin;
    _bien[_n + 2] = c.dx - cos * tam + sin * tam;
    _bien[_n + 3] = c.dy - sin * tam - cos * tam;
    _nguon[_n] = o.$1;
    _nguon[_n + 1] = o.$2;
    _nguon[_n + 2] = o.$1 + o.$3;
    _nguon[_n + 3] = o.$2 + o.$3;
    _n += 4;
  }

  void ve(Canvas canvas) {
    for (final (cap, c, r) in _tron) {
      _veTron(canvas, cap, c, r, 1);
    }
    if (_n > 0) canvas.drawRawAtlas(_tam!, _bien, _nguon, null, null, null, _paintAnh);
  }
}

/// Vẽ một vật đứng riêng ở cỡ bất kỳ (biểu tượng, thẻ kết quả), có thể mờ ([doDuc] dưới 1, vật đang cầm).
void veVat(Canvas canvas, int cap, Offset c, double r, {bool vanNang = false, double doDuc = 1}) {
  final tam = _tam;
  if (tam == null) return _veTron(canvas, cap, c, r, doDuc);
  final p = Paint()
    ..filterQuality = FilterQuality.medium
    ..color = Color.fromARGB((255 * doDuc).round(), 255, 255, 255);
  for (final (x, y, canh) in [oVat[_o(cap, vanNang)], oSang]) {
    canvas.drawImageRect(tam, Rect.fromLTWH(x, y, canh, canh), Rect.fromCircle(center: c, radius: r * canh / (canh - 2 * leO)), p);
  }
}

void _veTron(Canvas canvas, int cap, Offset c, double r, double doDuc) =>
    canvas.drawCircle(c, r, Paint()..color = Color(dsVatPham[cap].mau).withValues(alpha: doDuc));
