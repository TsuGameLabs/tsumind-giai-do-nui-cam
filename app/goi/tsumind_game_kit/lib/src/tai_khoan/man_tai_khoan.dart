import 'package:material_ui/material_ui.dart';

import '../ban_phat_hanh.dart';
import '../man_hinh.dart';
import '../ung_dung.dart';
import 'phien_choi.dart';

final cauRiengTuSaoLuu = dich(
  'Tiến độ và kỷ lục lưu trên máy của bạn. Nếu bạn chọn đăng nhập Google, một bản sao được gửi thẳng vào thư mục riêng của '
      'ứng dụng trong Google Drive của bạn; TsuMIND không nhận bản sao này và không xem được tên, email của bạn',
  'Your progress and records are stored on your device. If you choose to sign in with Google, a copy goes straight to a private '
      'app folder in your own Google Drive; TsuMIND does not receive this copy and cannot see your name or email',
);

Future<bool> _hoiGhep(BuildContext context) => xacNhan(
  context,
  tieuDe: dich('Giữ tiến độ trên máy này?', 'Keep the progress on this device?'),
  noiDung: dich(
    'Máy này đang có tiến độ chơi ở chế độ khách. Bạn có muốn chép vào tài khoản không? Bản của khách vẫn còn trên máy.',
    'This device has progress from guest mode. Copy it into your account? The guest copy stays on this device.',
  ),
  nutDongY: dich('Chép vào', 'Copy'),
);

/// Giải thích, mở trang của Google, rồi báo kết quả. Dùng chung cho màn đầu và Cài đặt.
Future<void> dangNhapGoogle(BuildContext context, PhienChoi phien) async {
  final tb = ScaffoldMessenger.of(context);
  final dongY = await xacNhan(
    context,
    tieuDe: dich('Đăng nhập bằng Google', 'Sign in with Google'),
    noiDung: dich(
      'Gửi gì: tiến độ và kỷ lục của trò chơi này.\n\n'
          'Lưu ở đâu: thư mục riêng của ứng dụng trong Google Drive của bạn. TsuMIND không nhận bản sao này. Trò chơi không xem '
          'được tệp khác trong Drive và không xin tên, email.\n\n'
          'Xoá thế nào: Cài đặt, mục Tài khoản và dữ liệu.',
      'What is sent: your progress and records in this game.\n\n'
          'Where it is kept: a private app folder in your own Google Drive. TsuMIND does not receive this copy. The game cannot see '
          'your other Drive files and does not ask for your name or email.\n\n'
          'How to delete it: Settings, Account and data.',
    ),
    nutDongY: dich('Tiếp tục', 'Continue'),
  );
  if (!dongY || !context.mounted) return;
  final kq = await phien.dangNhap(hoiGhep: () async => context.mounted && await _hoiGhep(context));
  final chu = switch (kq) {
    KetQuaDangNhap.xong => phien.loiLanCuoi ? dich('Đã đăng nhập, nhưng chưa sao lưu được', 'Signed in, but the backup did not finish') : dich('Đã đăng nhập và sao lưu', 'Signed in and backed up'),
    KetQuaDangNhap.tuChoi => dich('Chưa đăng nhập. Bạn vẫn chơi được như khách', 'Not signed in. You can still play as a guest'),
    KetQuaDangNhap.khongDocDuoc => dich('Không đọc được bản sao lưu trên Drive. Hãy cập nhật trò chơi rồi thử lại', 'Could not read the backup on Drive. Update the game and try again'),
    KetQuaDangNhap.loi => dich('Chưa đăng nhập được. Kiểm tra mạng rồi thử lại', 'Could not sign in. Check your connection and try again'),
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
                          child: Text(dich('Đăng nhập bằng Google', 'Sign in with Google')),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(dich('Giữ tiến độ khi đổi máy.', 'Keep your progress when you change devices.'), style: tt.bodyMedium?.copyWith(color: mau.onSurfaceVariant), textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(onPressed: p.dangLam ? null : p.chonKhach, child: Text(dich('Chơi với tư cách khách', 'Play as a guest'))),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      dich('Điểm chỉ lưu trên máy này, không đồng bộ. Gỡ trò chơi là mất.', 'Scores stay on this device and are not synced. Uninstalling the game deletes them.'),
                      style: tt.bodyMedium?.copyWith(color: mau.onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),
                    if (p.dangLam) Padding(padding: const EdgeInsets.only(top: 24), child: CircularProgressIndicator(semanticsLabel: dich('Đang xử lý', 'Working'))),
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
    if (phien.tamNgung) return dich('Đang ngừng sao lưu. Bấm để bật lại', 'Backup is paused. Tap to turn it back on');
    if (phien.loiLanCuoi) return dich('Chưa sao lưu được. Kiểm tra mạng, hoặc đăng xuất rồi đăng nhập lại', 'Could not back up. Check your connection, or sign out and sign in again');
    final l = phien.lanCuoi;
    if (l == null) return dich('Tự sao lưu khi mở trò chơi và khi xong ván', 'Backs up when you open the game and after each round');
    final gio = '${l.hour}:${l.minute.toString().padLeft(2, '0')}';
    return dich('Lần cuối lúc $gio', 'Last backup at $gio');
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
            child: Text(dich('Tài khoản và dữ liệu', 'Account and data'), style: Theme.of(context).textTheme.titleSmall),
          ),
          if (!phien.coTaiKhoan && phien.cach.sanSang)
            ListTile(
              enabled: !ban,
              leading: const Icon(Icons.login),
              title: Text(dich('Đăng nhập bằng Google', 'Sign in with Google')),
              subtitle: Text(dich('Đang chơi với tư cách khách. Điểm chỉ lưu trên máy này', 'Playing as a guest. Scores stay on this device')),
              onTap: () => dangNhapGoogle(context, phien),
            ),
          if (phien.coTaiKhoan) ...[
            ListTile(
              enabled: !ban,
              leading: const Icon(Icons.cloud_upload_outlined),
              title: Text(dich('Sao lưu ngay', 'Back up now')),
              subtitle: Text(_trangThai()),
              onTap: () => _lam(context, viec: () => phien.saoLuu(chuDong: true), xong: dich('Đã sao lưu', 'Backed up'), loi: dich('Chưa sao lưu được', 'Could not back up')),
            ),
            ListTile(
              enabled: !ban,
              leading: const Icon(Icons.logout),
              title: Text(dich('Đăng xuất', 'Sign out')),
              subtitle: Text(dich('Ngừng sao lưu, chơi tiếp như khách. Bản trên Drive vẫn còn', 'Stops backups and continues as a guest. The Drive copy is kept')),
              onTap: () => _lam(context, viec: () => _roi(phien.dangXuat()), xong: dich('Đã đăng xuất', 'Signed out'), loi: dich('Chưa đăng xuất được', 'Could not sign out')),
            ),
            ListTile(
              enabled: !ban,
              leading: Icon(Icons.cloud_off_outlined, color: loi),
              title: Text(dich('Xoá bản sao lưu trên Drive', 'Delete backup from Drive')),
              subtitle: Text(dich('Tiến độ trên máy này vẫn còn', 'Progress on this device is kept')),
              onTap: () => _lam(
                context,
                hoi: dich('Xoá bản sao lưu?', 'Delete the backup?'),
                noiDung: dich('Bản sao lưu của trò chơi này trong Google Drive sẽ bị xoá và ngừng sao lưu. Tiến độ trên máy này vẫn còn.', "This game's backup in Google Drive will be deleted and backups will stop. Progress on this device is kept."),
                nut: dich('Xoá', 'Delete'),
                viec: () => _roi(phien.xoaBanTrenDrive()),
                xong: dich('Đã xoá bản sao lưu trên Drive', 'Backup deleted from Drive'),
                loi: dich('Chưa xoá được. Bản sao lưu vẫn còn trên Drive', 'Could not delete it. The backup is still on Drive'),
              ),
            ),
            ListTile(
              enabled: !ban,
              leading: const Icon(Icons.link_off),
              title: Text(dich('Ngắt kết nối Google', 'Disconnect Google')),
              subtitle: Text(dich('Thu hồi quyền đã cấp cho trò chơi', 'Revokes the access granted to this game')),
              onTap: () => _lam(
                context,
                hoi: dich('Ngắt kết nối Google?', 'Disconnect Google?'),
                noiDung: dich(
                  'Quyền đã cấp cho trò chơi này sẽ bị thu hồi. '
                      'Muốn xoá cả bản sao lưu thì hãy chọn "Xoá bản sao lưu trên Drive" trước.',
                  'Access granted to this game will be revoked. '
                      'To delete the backup as well, choose "Delete backup from Drive" first.',
                ),
                nut: dich('Ngắt kết nối', 'Disconnect'),
                viec: () => _roi(phien.ngatKetNoi()),
                xong: dich('Đã ngắt kết nối', 'Disconnected'),
                loi: dich('Chưa ngắt được. Kiểm tra mạng rồi thử lại', 'Could not disconnect. Check your connection and try again'),
              ),
            ),
          ],
          ListTile(
            enabled: !ban,
            leading: Icon(Icons.delete_outline, color: loi),
            title: Text(dich('Xoá dữ liệu trên máy này', 'Delete data on this device')),
            subtitle: Text(dich('Xoá tiến độ của khách và mọi tài khoản trên máy', 'Deletes guest progress and every account on this device')),
            onTap: () => _lam(
              context,
              hoi: dich('Xoá dữ liệu trên máy này?', 'Delete data on this device?'),
              noiDung: dich(
                'Mọi tiến độ và kỷ lục trên máy này sẽ mất, không hoàn tác được. '
                    'Bản sao lưu trên Drive, nếu có, vẫn còn.',
                'All progress and records on this device will be lost and cannot be restored. '
                    'A backup on Drive, if there is one, is kept.',
              ),
              nut: dich('Xoá', 'Delete'),
              viec: () => _roi(phien.xoaTrenMay()),
              xong: dich('Đã xoá dữ liệu trên máy này', 'Data on this device deleted'),
              loi: dich('Chưa xoá hết được. Hãy thử lại', 'Could not delete everything. Please try again'),
            ),
          ),
        ],
      );
    },
  );
}
