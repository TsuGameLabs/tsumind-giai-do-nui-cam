/// Bộ biểu tượng riêng của trò chơi: ba công cụ và Hoa Núi. Vẽ bằng vectơ trên lưới 24 x 24 nên nét ở mọi cỡ.
/// Ba công cụ chung một khuôn (ô bo góc màu riêng, nét trắng dày 2, đầu nét tròn); hình nói đúng việc công cụ làm.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

enum LoaiCongCu {
  /// Giọt nước mang ngôi sao: vật kế tiếp gộp được với mọi vật.
  nuocSuoi(Color(0xFF2E86D1), Color(0xFF164F94)),

  /// Hai luồng gió ngược chiều có mũi tên: đổi vật đang cầm.
  gioBayNui(Color(0xFF178C80), Color(0xFF0B5A58)),

  /// Gậy tre gõ vào một vật: gỡ vật khỏi bảng.
  gayTre(Color(0xFF5E8A1F), Color(0xFF375A10));

  const LoaiCongCu(this.sang, this.dam);
  final Color sang;
  final Color dam;
}

class BieuTuongCongCu extends StatelessWidget {
  const BieuTuongCongCu(this.loai, {super.key, this.co = 36});
  final LoaiCongCu loai;
  final double co;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(co), painter: _VeCongCu(loai));
}

class BieuTuongHoa extends StatelessWidget {
  const BieuTuongHoa({super.key, this.co = 14});
  final double co;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(co), painter: const _VeHoa());
}

class _VeCongCu extends CustomPainter {
  const _VeCongCu(this.loai);
  final LoaiCongCu loai;

  @override
  void paint(Canvas canvas, Size size) {
    final o = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(o, Radius.circular(size.width * 0.3)),
      Paint()
        ..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [loai.sang, loai.dam]).createShader(o),
    );
    // Hình nằm trong 78% giữa ô, chừa lề đều bốn phía.
    canvas
      ..save()
      ..translate(size.width * 0.11, size.height * 0.11)
      ..scale(size.width * 0.78 / 24);
    final net = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final dac = Paint()..color = Colors.white;
    switch (loai) {
      case LoaiCongCu.nuocSuoi:
        _nuoc(canvas, dac);
      case LoaiCongCu.gioBayNui:
        _gio(canvas, net);
      case LoaiCongCu.gayTre:
        _gay(canvas, net, dac);
    }
    canvas.restore();
  }

  void _nuoc(Canvas c, Paint dac) {
    c.drawPath(
      Path()
        ..moveTo(12, 1.5)
        ..cubicTo(15.5, 6, 20, 10.4, 20, 15)
        ..cubicTo(20, 19.5, 16.4, 22.8, 12, 22.8)
        ..cubicTo(7.6, 22.8, 4, 19.5, 4, 15)
        ..cubicTo(4, 10.4, 8.5, 6, 12, 1.5)
        ..close(),
      dac,
    );
    // Sao bốn cánh: hợp với mọi vật.
    const t = Offset(12, 14.8);
    final sao = Path()..moveTo(t.dx, t.dy - 5.4);
    for (var i = 1; i <= 4; i++) {
      final g = -math.pi / 2 + i * math.pi / 2;
      sao.quadraticBezierTo(t.dx, t.dy, t.dx + 5.4 * math.cos(g), t.dy + 5.4 * math.sin(g));
    }
    c.drawPath(sao..close(), Paint()..color = loai.dam);
  }

  void _gio(Canvas c, Paint net) {
    // Luồng trên thổi sang phải, đuôi cuộn; luồng dưới là chính nó xoay nửa vòng.
    final luong = Path()
      ..moveTo(21.5, 8.5)
      ..lineTo(6.2, 8.5)
      ..arcToPoint(const Offset(2.9, 5.2), radius: const Radius.circular(3.3))
      ..arcToPoint(const Offset(8.6, 4.4), radius: const Radius.circular(2.9))
      ..moveTo(17.4, 4.4)
      ..lineTo(21.5, 8.5)
      ..lineTo(17.4, 12.2);
    c
      ..drawPath(luong, net)
      ..save()
      ..translate(24, 24)
      ..rotate(math.pi)
      ..drawPath(luong, net)
      ..restore();
  }

  void _gay(Canvas c, Paint net, Paint dac) {
    // Thân tre ba đốt, chéo từ góc dưới trái lên.
    c
      ..save()
      ..translate(2.6, 21.4)
      ..rotate(-math.pi / 4);
    for (var i = 0; i < 3; i++) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(i * 6.5, -2, 5.9, 4), const Radius.circular(0.8)), dac);
    }
    c.restore();
    // Lá tre ở mắt dưới.
    c.drawPath(
      Path()
        ..moveTo(7.2, 14)
        ..quadraticBezierTo(2.2, 13.4, 2.4, 7.2)
        ..quadraticBezierTo(7.4, 8.4, 7.2, 14)
        ..close(),
      dac,
    );
    // Tia va chạm ở đầu gậy.
    net.strokeWidth = 1.9;
    for (final (a, b) in const [
      (Offset(13.2, 4.6), Offset(12.2, 1.6)),
      (Offset(17.9, 4.6), Offset(20.4, 2.1)),
      (Offset(19.4, 9.2), Offset(22.4, 10.2)),
    ]) {
      c.drawLine(a, b, net);
    }
  }

  @override
  bool shouldRepaint(covariant _VeCongCu old) => old.loai != loai;
}

class _VeHoa extends CustomPainter {
  const _VeHoa();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2, t = size.center(Offset.zero);
    final canh = Paint()..color = const Color(0xFFE0558A);
    for (var i = 0; i < 5; i++) {
      final g = -math.pi / 2 + i * 2 * math.pi / 5;
      canvas.drawCircle(t + Offset(math.cos(g), math.sin(g)) * r * 0.54, r * 0.44, canh);
    }
    canvas.drawCircle(t, r * 0.3, Paint()..color = const Color(0xFFFFD54A));
  }

  @override
  bool shouldRepaint(covariant _VeHoa old) => false;
}
