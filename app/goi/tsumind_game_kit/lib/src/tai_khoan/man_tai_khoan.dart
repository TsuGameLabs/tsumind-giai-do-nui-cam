import 'package:material_ui/material_ui.dart';

import '../man_hinh.dart';
import '../ung_dung.dart';
import 'phien_choi.dart';

const cauRiengTuSaoLuu =
    'Tiến độ và kỷ lục lưu trên máy của bạn. Nếu bạn chọn đăng nhập Google, một bản sao được gửi thẳng vào thư mục riêng của '
    'ứng dụng trong Google Drive của bạn; TsuMIND không nhận bản sao này và không xem được tên, email của bạn';

Future<bool> _hoiGhep(BuildContext context) => xacNhan(
  context,
  tieuDe: 'Giữ tiến độ trên máy này?',
  noiDung: 'Máy này đang có tiến độ chơi ở chế độ khách. Bạn có muốn chép vào tài khoản không? Bản của khách vẫn còn trên máy.',
  nutDongY: 'Chép vào',
);

/// Giải thích, mở trang của Google, rồi báo kết quả. Dùng chung cho màn đầu và Cài đặt.
Future<void> dangNhapGoogle(BuildContext context, PhienChoi phien) async {
  final tb = ScaffoldMessenger.of(context);
  final dongY = await xacNhan(
    context,
    tieuDe: 'Đăng nhập bằng Google',
    noiDung:
        'Gửi gì: tiến độ và kỷ lục của trò chơi này.\n\n'
        'Lưu ở đâu: thư mục riêng của ứng dụng trong Google Drive của bạn. TsuMIND không nhận bản sao này. Trò chơi không xem '
        'được tệp khác trong Drive và không xin tên, email.\n\n'
        'Xoá thế nào: Cài đặt, mục Tài khoản và dữ liệu.',
    nutDongY: 'Tiếp tục',
  );
  if (!dongY || !context.mounted) return;
  final kq = await phien.dangNhap(hoiGhep: () async => context.mounted && await _hoiGhep(context));
  final chu = switch (kq) {
    KetQuaDangNhap.xong => phien.loiLanCuoi ? 'Đã đăng nhập, nhưng chưa sao lưu được' : 'Đã đăng nhập và sao lưu',
    KetQuaDangNhap.tuChoi => 'Chưa đăng nhập. Bạn vẫn chơi được như khách',
    KetQuaDangNhap.khongDocDuoc => 'Không đọc được bản sao lưu trên Drive. Hãy cập nhật trò chơi rồi thử lại',
    KetQuaDangNhap.loi => 'Chưa đăng nhập được. Kiểm tra mạng rồi thử lại',
  };
  if (tb.mounted) tb.showSnackBar(SnackBar(content: Text(chu)));
}

/// Lần mở đầu: hai lối vào ngang hàng (ADR-0072 mục 2.1).
class ManChonLoiVao extends StatelessWidget {
  const ManChonLoiVao({super.key});

  @override
  Widget build(BuildContext context) {
    final dv = DichVuGame.cua(context);
    final p = dv.phien!;
    final tt = Theme.of(context).textTheme;
    final mau = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: ListenableBuilder(
                listenable: p,
                builder: (context, _) => Column(
                  children: [
                    ExcludeSemantics(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(32),
                        child: Image.asset(dv.thongTin.logo, width: 132, height: 132, fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(dv.thongTin.ten, style: tt.headlineMedium?.copyWith(fontWeight: FontWeight.w800), textAlign: TextAlign.center),
                    const SizedBox(height: 32),
                    if (p.cach.sanSang) ...[
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: p.dangLam ? null : () => dangNhapGoogle(context, p),
                          child: const Text('Đăng nhập bằng Google'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Giữ tiến độ khi đổi máy.', style: tt.bodyMedium?.copyWith(color: mau.onSurfaceVariant), textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(onPressed: p.dangLam ? null : p.chonKhach, child: const Text('Chơi với tư cách khách')),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Điểm chỉ lưu trên máy này, không đồng bộ. Gỡ trò chơi là mất.',
                      style: tt.bodyMedium?.copyWith(color: mau.onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),
                    if (p.dangLam) const Padding(padding: EdgeInsets.only(top: 24), child: CircularProgressIndicator(semanticsLabel: 'Đang xử lý')),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Mục "Tài khoản và dữ liệu" trong Cài đặt: ba việc xoá, ngắt tách riêng (ADR-0070 mục 2.4).
class MucTaiKhoan extends StatelessWidget {
  const MucTaiKhoan({super.key, required this.phien});
  final PhienChoi phien;

  Future<void> _lam(BuildContext context, {String? hoi, String noiDung = '', String nut = '', required Future<bool> Function() viec, required String xong, required String loi}) async {
    final tb = ScaffoldMessenger.of(context);
    if (hoi != null && !await xacNhan(context, tieuDe: hoi, noiDung: noiDung, nutDongY: nut)) return;
    var duoc = false;
    try {
      duoc = await viec();
    } catch (_) {
      // Báo bằng chữ bên dưới; không đưa chi tiết lỗi của Google ra màn hình.
    }
    if (tb.mounted) tb.showSnackBar(SnackBar(content: Text(duoc ? xong : loi)));
  }

  String _trangThai() {
    if (phien.tamNgung) return 'Đang ngừng sao lưu. Bấm để bật lại';
    if (phien.loiLanCuoi) return 'Chưa sao lưu được. Kiểm tra mạng, hoặc đăng xuất rồi đăng nhập lại';
    final l = phien.lanCuoi;
    return l == null ? 'Tự sao lưu khi mở trò chơi và khi xong ván' : 'Lần cuối lúc ${l.hour}:${l.minute.toString().padLeft(2, '0')}';
  }

  static Future<bool> _roi(Future<void> f) => f.then((_) => true);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: phien,
    builder: (context, _) {
      final ban = phien.dangLam;
      final loi = Theme.of(context).colorScheme.error;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text('Tài khoản và dữ liệu', style: Theme.of(context).textTheme.titleSmall),
          ),
          if (!phien.coTaiKhoan && phien.cach.sanSang)
            ListTile(
              enabled: !ban,
              leading: const Icon(Icons.login),
              title: const Text('Đăng nhập bằng Google'),
              subtitle: const Text('Đang chơi với tư cách khách. Điểm chỉ lưu trên máy này'),
              onTap: () => dangNhapGoogle(context, phien),
            ),
          if (phien.coTaiKhoan) ...[
            ListTile(
              enabled: !ban,
              leading: const Icon(Icons.cloud_upload_outlined),
              title: const Text('Sao lưu ngay'),
              subtitle: Text(_trangThai()),
              onTap: () => _lam(context, viec: () => phien.saoLuu(chuDong: true), xong: 'Đã sao lưu', loi: 'Chưa sao lưu được'),
            ),
            ListTile(
              enabled: !ban,
              leading: const Icon(Icons.logout),
              title: const Text('Đăng xuất'),
              subtitle: const Text('Ngừng sao lưu, chơi tiếp như khách. Bản trên Drive vẫn còn'),
              onTap: () => _lam(context, viec: () => _roi(phien.dangXuat()), xong: 'Đã đăng xuất', loi: 'Chưa đăng xuất được'),
            ),
            ListTile(
              enabled: !ban,
              leading: Icon(Icons.cloud_off_outlined, color: loi),
              title: const Text('Xoá bản sao lưu trên Drive'),
              subtitle: const Text('Tiến độ trên máy này vẫn còn'),
              onTap: () => _lam(
                context,
                hoi: 'Xoá bản sao lưu?',
                noiDung: 'Bản sao lưu của trò chơi này trong Google Drive sẽ bị xoá và ngừng sao lưu. Tiến độ trên máy này vẫn còn.',
                nut: 'Xoá',
                viec: () => _roi(phien.xoaBanTrenDrive()),
                xong: 'Đã xoá bản sao lưu trên Drive',
                loi: 'Chưa xoá được. Bản sao lưu vẫn còn trên Drive',
              ),
            ),
            ListTile(
              enabled: !ban,
              leading: const Icon(Icons.link_off),
              title: const Text('Ngắt kết nối Google'),
              subtitle: const Text('Thu hồi quyền đã cấp cho trò chơi'),
              onTap: () => _lam(
                context,
                hoi: 'Ngắt kết nối Google?',
                noiDung:
                    'Quyền đã cấp sẽ bị thu hồi, kể cả ở trò chơi khác của TsuMIND dùng cùng tài khoản. '
                    'Muốn xoá cả bản sao lưu thì hãy chọn "Xoá bản sao lưu trên Drive" trước.',
                nut: 'Ngắt kết nối',
                viec: () => _roi(phien.ngatKetNoi()),
                xong: 'Đã ngắt kết nối',
                loi: 'Chưa ngắt được. Kiểm tra mạng rồi thử lại',
              ),
            ),
          ],
          ListTile(
            enabled: !ban,
            leading: Icon(Icons.delete_outline, color: loi),
            title: const Text('Xoá dữ liệu trên máy này'),
            subtitle: const Text('Xoá tiến độ của khách và mọi tài khoản trên máy'),
            onTap: () => _lam(
              context,
              hoi: 'Xoá dữ liệu trên máy này?',
              noiDung:
                  'Mọi tiến độ và kỷ lục trên máy này sẽ mất, không hoàn tác được. '
                  'Bản sao lưu trên Drive, nếu có, vẫn còn.',
              nut: 'Xoá',
              viec: () => _roi(phien.xoaTrenMay()),
              xong: 'Đã xoá dữ liệu trên máy này',
              loi: 'Chưa xoá hết được. Hãy thử lại',
            ),
          ),
        ],
      );
    },
  );
}
