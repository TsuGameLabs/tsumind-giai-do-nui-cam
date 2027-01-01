import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import '../loi/bo_suu_tap.dart';
import '../loi/vat_pham.dart';
import 'man_choi.dart';
import 've_vat.dart';

Future<void> moManChoi(BuildContext context) {
  Future<void> mo() => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ManChoi()));
  return DichVuGame.cua(context).phien?.trongVan(mo) ?? mo();
}

/// Màn chính: mở đầu + lộ trình hợp thành + kỷ lục.
class ManChinh extends StatefulWidget {
  const ManChinh({super.key});

  @override
  State<ManChinh> createState() => _ManChinhState();
}

class _ManChinhState extends State<ManChinh> {
  @override
  Widget build(BuildContext context) {
    final kl = DichVuGame.cua(context).kyLuc.tot(0);
    return ManMoDau(
      nutChinh: kl == null ? dich('Chơi ngay', 'Play') : dich('Chơi tiếp', 'Play'),
      khiChoi: () async {
        await moManChoi(context);
        if (mounted) setState(() {});
      },
      dongTrangThai: kl == null ? null : dich('Kỷ lục: ${kl.diem} điểm', 'Best: ${kl.diem} points'),
      nutPhu: [
        (dich('Lộ trình hợp thành', 'Merge path'), Icons.route_rounded, () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ManLoTrinh()))),
        (dich('Kỷ lục', 'Records'), Icons.emoji_events_outlined, () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ManKyLuc()))),
      ],
    );
  }
}

class ManLoTrinh extends StatelessWidget {
  const ManLoTrinh({super.key});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final bst = BoSuuTap(DichVuGame.cua(context).noi);
    return Scaffold(
      appBar: AppBar(title: Text(dich('Lộ trình hợp thành', 'Merge path'))),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: dsVatPham.length,
          separatorBuilder: (_, _) => const SizedBox(height: 4),
          itemBuilder: (context, i) {
            final v = dsVatPham[i];
            return ListTile(
              leading: SizedBox(width: 44, height: 44, child: CustomPaint(painter: _VeBieuTuong(i))),
              title: Text('${i + 1}. ${v.tenHienThi}'),
              subtitle: Text(
                '${bst.daMo(i) ? '${gioiThieuCap[i]}\n' : dich('Chưa sưu tầm - tạo ra vật này để mở giới thiệu.\n', 'Not found yet - create this item to read its story.\n')}'
                '${i == dsVatPham.length - 1 ? dich('Hai vật cuối chạm nhau: +$diemHaiCapCuoi điểm', 'Two of these touching: +$diemHaiCapCuoi points') : dich('Điểm khi tạo ra: ${v.diem}', 'Points when created: ${v.diem}')}',
                style: tt.bodySmall,
              ),
              isThreeLine: true,
              trailing: Icon(bst.daMo(i) ? Icons.check_circle_rounded : Icons.lock_outline_rounded, size: 20, semanticLabel: bst.daMo(i) ? dich('Đã sưu tầm', 'Found') : dich('Chưa sưu tầm', 'Not found yet')),
            );
          },
        ),
      ),
    );
  }
}

class _VeBieuTuong extends CustomPainter {
  _VeBieuTuong(this.cap);
  final int cap;
  @override
  void paint(Canvas canvas, Size size) => veVat(canvas, cap, size.center(Offset.zero), size.width / 2);
  @override
  bool shouldRepaint(covariant _VeBieuTuong old) => old.cap != cap;
}

class ManKyLuc extends StatelessWidget {
  const ManKyLuc({super.key});

  @override
  Widget build(BuildContext context) {
    final ds = DichVuGame.cua(context).kyLuc.top(0);
    return Scaffold(
      appBar: AppBar(title: Text(dich('Kỷ lục', 'Records'))),
      body: SafeArea(
        child: ds.isEmpty
            ? Center(child: Text(dich('Chưa có ván nào. Chơi một ván để lập kỷ lục!', 'No rounds yet. Play one to set a record!')))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: ds.length,
                itemBuilder: (context, i) {
                  final k = ds[i];
                  return ListTile(
                    leading: CircleAvatar(child: Text('${i + 1}')),
                    title: Text(dich('${k.diem} điểm', '${k.diem} points')),
                    subtitle: Text(dich('${k.ngay.day}/${k.ngay.month}/${k.ngay.year} · ${k.luot} lần thả', '${k.ngay.day}/${k.ngay.month}/${k.ngay.year} · ${k.luot} drops')),
                    trailing: HangSao(sao: k.sao, co: 20),
                  );
                },
              ),
      ),
    );
  }
}
