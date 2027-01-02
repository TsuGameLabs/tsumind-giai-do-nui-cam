import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show HapticFeedback;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import '../loi/van_choi.dart';
import 'bieu_tuong.dart';
import 'ket_qua.dart';
import '../am_thanh/dich_vu_am_thanh.dart';
import '../loi/bo_suu_tap.dart';
import '../loi/vat_pham.dart';
import '../loi/vi_hoa.dart';
import 've_bang.dart';
import 've_vat.dart';

class ManChoi extends StatefulWidget {
  const ManChoi({super.key, this.hatGiong});

  /// Cho test: cố định chuỗi vật thả.
  final int? hatGiong;

  @override
  State<ManChoi> createState() => _ManChoiState();
}

enum _VatPhamHoTro { vanNang, doi, xoa }

/// Bề dày thành khung tre. Thành nằm NGOÀI lòng bảng để không bao giờ che vật chạm mép.
const double beDayKhung = 7;

class _ManChoiState extends State<ManChoi> with SingleTickerProviderStateMixin {
  late VanChoi _van = VanChoi(hatGiong: widget.hatGiong);
  late final Ticker _ticker;
  final ValueNotifier<int> _tick = ValueNotifier<int>(0);
  /// Chỉ đổi khi điểm hoặc vật kế tiếp đổi: ô số liệu và thanh sao khỏi dựng lại mỗi khung.
  final ValueNotifier<int> _soLieu = ValueNotifier<int>(0);

  /// Từ lần thả đầu tới khi hộp kết quả đóng: màn khoá cập nhật chờ hết ván (`GiuVan`). Báo riêng, không dựng lại màn giữa lúc chơi.
  final ValueNotifier<bool> _giuVan = ValueNotifier<bool>(false);
  Future<(bool, int)>? _dangGhi;
  int _diemCu = -1, _capKeCu = -1;
  bool _vanNangCu = false;
  final List<HieuUng> _hieuUng = [];
  Duration _truoc = Duration.zero;
  VoidCallback? _huyVeMoi;

  /// Chạy khi vòng lặp nghỉ vì mọi vật đã nằm yên.
  final Stopwatch _dongHoNghi = Stopwatch();
  ViHoa? _vi;
  AmThanhGame? _am;
  bool _daKhoiTao = false;
  bool _tamDung = false;
  bool _dangMoHop = false;
  bool _dangXoa = false;
  bool _daKetThuc = false;
  int _hoaHienThi = 0;
  int _maxCap = 0;
  bool _dangXoaDo = false;
  double _rung = 0;
  int _daDungVatPham = 0;
  double _tCombo = 99;
  int _combo = 0;

  @override
  void initState() {
    super.initState();
    VeBang.chuanBi();
    _ticker = createTicker(_moiKhung)..start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_daKhoiTao) return;
    _daKhoiTao = true;
    _huyVeMoi = veMoiHopKetQua(context);
    final dv = DichVuGame.cua(context);
    _vi = ViHoa(dv.noi);
    _am = AmThanhGame(dv.noi);
    unawaited(_am!.batNen(choPhep: dv.caiDat.amThanh));
    unawaited(_am!.chuanBi(choPhep: dv.caiDat.amThanh));
    _hoaHienThi = _vi!.hoa;
    if (_vi!.thuongNgayConKhong(DateTime.now())) {
      unawaited(_vi!.nhanThuongNgay(DateTime.now()).then((n) {
        if (!mounted || n == 0) return;
        setState(() => _hoaHienThi = _vi!.hoa);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Quà hằng ngày: +$n Hoa Núi')));
      }));
    }
    if (!dv.caiDat.daXemHuongDan) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_xemHuongDan());
      });
    }
  }

  Future<void> _xemHuongDan() async {
    _tamDung = true;
    await moHuongDan(context);
    if (!mounted) return;
    _tamDung = false;
    _thuc();
    _batLaiNhac();
  }

  /// Rời app lúc đang mở hộp thì nhạc tắt: đóng hộp để chơi tiếp phải bật lại (đang phát sẵn thì không đổi gì).
  void _batLaiNhac() => unawaited(_am?.batNen(choPhep: DichVuGame.cua(context).caiDat.amThanh));

  void _rungNhe(DichVuGame dv, Future<void> Function() f) {
    if (dv.caiDat.rung) unawaited(f());
  }

  /// Cho vòng lặp chạy lại: gọi ở mọi chỗ làm bảng đổi (ngắm, thả, vật hỗ trợ, đóng hộp, ván mới).
  /// Đồng hồ nghỉ chạy tới khung đầu tiên sau đó ([_chotNghi]), để quãng từ lúc chạm tới lúc vẽ không bị mất.
  void _thuc() {
    if (!mounted || _ticker.isActive) return;
    _truoc = Duration.zero;
    unawaited(_ticker.start());
  }

  /// Cộng thời gian đã nghỉ vào ván.
  void _chotNghi() {
    if (!_dongHoNghi.isRunning) return;
    final nghi = _dongHoNghi.elapsedMicroseconds / 1e6;
    _dongHoNghi
      ..stop()
      ..reset();
    _van.nghi(nghi);
    _tCombo += nghi;
  }

  /// Không còn gì chuyển động thì thôi vẽ: máy đỡ nóng, đỡ tốn pin, không bị hệ thống giảm tốc vì nhiệt khi chơi lâu.
  void _nghi({bool tinhGio = false}) {
    _ticker.stop();
    if (tinhGio) _dongHoNghi.start();
  }

  /// Đang kéo ngắm trên bảng đã yên thì chưa nghỉ vẽ: nghỉ rồi thức lại ở từng nấc kéo làm hụt tới hai nhịp quét của màn hình.
  double _choNghi = 0;

  void _ngam(double x) {
    _van.ngam(x);
    _choNghi = 0.3;
    _thuc();
  }

  void _tha() {
    if (_van.tha()) _giuVan.value = true;
    _thuc();
  }

  void _moiKhung(Duration t) {
    final dt = (t - _truoc).inMicroseconds / 1e6;
    _truoc = t;
    _chotNghi();
    if (_tamDung || _dangMoHop) return _nghi();
    if (!_van.ketThuc) _van.tien(dt);
    final dv = DichVuGame.cua(context);
    for (final s in _van.laySuKien()) {
      switch (s.loai) {
        case LoaiSuKien.gop:
          _combo = _tCombo < 1.2 ? _combo + 1 : 1;
          _tCombo = 0;
          _rungNhe(dv, HapticFeedback.lightImpact);
          unawaited(_am?.phat(_combo >= 2 ? 'combo' : 'gop', toc: 1 + 0.05 * s.cap, choPhep: dv.caiDat.amThanh));
          _hieuUng.add(HieuUng(s.x, s.y, _combo >= 2 ? '+${s.diem} x$_combo' : '+${s.diem}', s.cap));
          if (s.cap >= 6) _rung = 0.3;
          if (s.cap > _maxCap) {
            _maxCap = s.cap;
            unawaited(BoSuuTap(dv.noi).ghiNhan(s.cap));
          }
        case LoaiSuKien.haiCapCuoi:
          _rungNhe(dv, HapticFeedback.heavyImpact);
          unawaited(_am?.phat('thang', choPhep: dv.caiDat.amThanh));
          _hieuUng.add(HieuUng(s.x, s.y, '+${s.diem}', s.cap));
        case LoaiSuKien.tha:
          _rungNhe(dv, HapticFeedback.selectionClick);
          unawaited(_am?.phat('tha', choPhep: dv.caiDat.amThanh));
        case LoaiSuKien.thua:
          _rungNhe(dv, HapticFeedback.mediumImpact);
          unawaited(_am?.phat('thua', choPhep: dv.caiDat.amThanh));
      }
    }
    _tCombo += dt;
    _rung = (_rung - dt).clamp(0.0, 1.0);
    _choNghi = math.max(0, _choNghi - dt);
    for (final h in _hieuUng) {
      h.tuoi += dt;
    }
    _hieuUng.removeWhere((h) => h.tuoi > 0.7);
    _tick.value++;
    if (_van.diem != _diemCu || _van.capKe != _capKeCu || _van.vanNangDangCam != _vanNangCu) {
      _vanNangCu = _van.vanNangDangCam;
      _diemCu = _van.diem;
      _capKeCu = _van.capKe;
      _soLieu.value++;
    }
    if (_van.ketThuc && !_daKetThuc) {
      _daKetThuc = true;
      unawaited(_ketThuc());
    }
    if (_hieuUng.isEmpty && _rung == 0 && _choNghi == 0 && (_van.ketThuc || _van.dungYen)) _nghi(tinhGio: !_van.ketThuc);
  }

  @override
  void dispose() {
    _huyVeMoi?.call();
    _ticker.dispose();
    unawaited(_am?.giaiPhong());
    _tick.dispose();
    _soLieu.dispose();
    _giuVan.dispose();
    super.dispose();
  }

  void _batDauLai() {
    _batLaiNhac();
    _giuVan.value = false;
    _dangGhi = null;
    setState(() {
      _van = VanChoi();
      _hieuUng.clear();
      _tamDung = false;
      _dangXoa = false;
      _daKetThuc = false;
      _maxCap = 0;
      _rung = 0;
      _daDungVatPham = 0;
      _combo = 0;
      _tCombo = 99;
    });
    _thuc();
  }

  /// Đã bấm Quay lại thì màn còn `mounted` tới hết hoạt ảnh thoát: không mở hộp nữa, kẻo hộp đè lên màn chính.
  bool get _conMo => ModalRoute.of(context)?.isActive ?? false;

  /// Ghi kỷ lục, bộ sưu tập và Hoa Núi của ván, đúng một lần; trả (kỷ lục mới, Hoa nhận được).
  Future<(bool, int)> _ghiVan() => _dangGhi ??= () async {
    final dv = DichVuGame.cua(context);
    final vi = _vi!;
    final diem = _van.diem, cap = _van.capCaoNhat;
    final kq = KetQuaLuot(diem: diem, sao: saoTheoDiem(diem), giay: _van.thoiGian.round(), luot: _van.luotTha, ngay: DateTime.now());
    final moi = await dv.kyLuc.ghi(0, kq);
    await BoSuuTap(dv.noi).ghiNhan(cap);
    return (moi, await vi.thuongCuoiVan(diem));
  }();

  Future<void> _ketThuc() async {
    // Ghi kết quả TRƯỚC khi chờ: cổng cập nhật có thể gỡ màn chơi ngay trong 700 ms này.
    final cho = Future<void>.delayed(const Duration(milliseconds: 700));
    final diem = _van.diem;
    final sao = saoTheoDiem(diem);
    final (moi, hoa) = await _ghiVan();
    if (!mounted) return;
    // Dựng lại màn chơi ngay, không dồn vào cùng khung với lúc mở hộp kết quả.
    setState(() => _hoaHienThi = _vi!.hoa);
    await cho;
    if (!mounted || !_conMo) return;
    _dangMoHop = true;
    final chon = await moKetQuaGiaiDo(
      context,
      diem: diem,
      sao: sao,
      capCaoNhat: _van.capCaoNhat,
      soLanGop: _van.soLanGop,
      kyLucMoi: moi,
      soLieu: [
        ('Điểm', '$diem'),
        ('Vật cao nhất', dsVatPham[_van.capCaoNhat].ten),
        ('Số lần hợp nhất', '${_van.soLanGop}'),
        ('Hoa Núi nhận được', '+$hoa'),
      ],
    );
    _dangMoHop = false;
    if (!mounted) return;
    switch (chon) {
      case LuaChonKetQua.choiLai || LuaChonKetQua.capTiep:
        _batDauLai();
      case LuaChonKetQua.veManChinh:
        Navigator.of(context).pop();
    }
  }

  Future<void> _moTamDung() async {
    if (!mounted || !_conMo || _dangMoHop || _van.ketThuc) return;
    _chotNghi(); // trước khi dừng, để lúc tạm dừng không bị tính
    setState(() => _tamDung = true);
    _dangMoHop = true;
    unawaited(_am?.tatNen());
    final chon = await moTamDung(context);
    _dangMoHop = false;
    if (!mounted) return;
    switch (chon) {
      case LuaChonTamDung.tiepTuc:
        _batLaiNhac();
        setState(() => _tamDung = false);
        _thuc();
      case LuaChonTamDung.choiLai:
        _batDauLai();
      case LuaChonTamDung.veManChinh:
        Navigator.of(context).pop();
    }
  }

  Future<void> _dungVatPham(_VatPhamHoTro loai) async {
    if (_van.ketThuc || _tamDung || _dangMoHop) return;
    final vi = _vi!;
    if (loai == _VatPhamHoTro.xoa && _dangXoa) {
      setState(() => _dangXoa = false);
      return;
    }
    if (_daDungVatPham >= gioiHanVatPhamMoiVan) return _hetLuot();
    if (loai == _VatPhamHoTro.xoa) {
      if (_van.bi.isEmpty) return;
      if (vi.hoa < giaVatPham) return _thieuHoa();
      setState(() => _dangXoa = true);
      return;
    }
    if (vi.hoa < giaVatPham) return _thieuHoa();
    final ok = loai == _VatPhamHoTro.vanNang ? _van.datVanNang() : _van.doiVat();
    if (!ok) return;
    _giuVan.value = true; // đã trừ Hoa Núi thì cũng là đang giữa ván
    _thuc();
    await _tru(vi);
  }

  /// Trừ giá một lần dùng (nơi gọi đã kiểm đủ Hoa). Ví trừ ngay trong bộ nhớ, nên ô Hoa Núi và số lượt đổi liền, không chờ ghi xuống máy.
  Future<void> _tru(ViHoa vi) {
    final ghi = vi.tieu();
    setState(() {
      _daDungVatPham++;
      _hoaHienThi = vi.hoa;
    });
    return ghi;
  }

  void _hetLuot() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Đã dùng hết $gioiHanVatPhamMoiVan lần vật hỗ trợ của ván này.')));
  }

  void _thieuHoa() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Hết Hoa Núi. Chơi tiếp để kiếm thêm nhé!')));
  }

  Future<void> _chamBang(Offset viTri, double k) async {
    final x = viTri.dx / k, y = viTri.dy / k;
    if (_dangXoa) {
      final b = _van.timTai(x, y);
      if (b == null || _dangXoaDo || _daDungVatPham >= gioiHanVatPhamMoiVan) return;
      final vi = _vi!;
      if (vi.hoa < giaVatPham) return _thieuHoa(); // công cụ khác đã tiêu mất trong lúc chờ chạm
      _dangXoaDo = true;
      if (!_van.xoaBi(b.id)) {
        _dangXoaDo = false;
        return;
      }
      _thuc();
      _hieuUng.add(HieuUng(b.x, b.y, '', b.cap));
      _dangXoa = false;
      _dangXoaDo = false;
      await _tru(vi);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final dv = DichVuGame.cua(context);
    final kl = dv.kyLuc.tot(0);
    return ValueListenableBuilder<bool>(
      valueListenable: _giuVan,
      builder: (_, ban, con) => GiuVan(ban: ban, ghi: _ghiVan, child: con!),
      child: _man(context, tt, dv, kl),
    );
  }

  Widget _man(BuildContext context, TextTheme tt, DichVuGame dv, KetQuaLuot? kl) {
    final khoa = _daDungVatPham >= gioiHanVatPhamMoiVan ? 'Hết lượt' : (_hoaHienThi < giaVatPham ? 'Thiếu Hoa' : null);
    return TuTamDung(
      khiAn: () {
        unawaited(_am?.tatNen());
        if (!_van.ketThuc && !_tamDung && !_dangMoHop) unawaited(_moTamDung());
      },
      child: PopScope(
        // Luôn chặn rồi mới quyết định: thả vật không dựng lại màn, nên điều kiện tính sẵn ở đây sẽ cũ và làm mất ván.
        canPop: false,
        onPopInvokedWithResult: (daPop, _) {
          if (daPop) return;
          if (_van.ketThuc || _van.luotTha == 0) {
            Navigator.of(context).pop();
          } else {
            unawaited(_moTamDung());
          }
        },
        child: Scaffold(
          appBar: AppBar(
            // Máy hẹp chỉ còn khoảng 128 dp cạnh ba nút: co chữ thay vì cắt thành "…".
            title: const FittedBox(fit: BoxFit.scaleDown, child: Text('Hợp Nhất Hình Tròn')),
            actions: [
              IconButton(
                tooltip: _am?.nhac ?? true ? 'Tắt nhạc nền' : 'Bật nhạc nền',
                // Đổi biểu tượng ngay, không chờ nạp bài.
                onPressed: () => setState(() => unawaited(_am?.datNhac(!(_am?.nhac ?? true), choPhep: dv.caiDat.amThanh))),
                icon: Icon(_am?.nhac ?? true ? Icons.music_note_rounded : Icons.music_off_rounded),
              ),
              IconButton(
                tooltip: _am?.hieuUng ?? true ? 'Tắt âm hiệu ứng' : 'Bật âm hiệu ứng',
                onPressed: () async {
                  await _am?.datHieuUng(!(_am?.hieuUng ?? true));
                  if (mounted) setState(() {});
                },
                icon: Icon(_am?.hieuUng ?? true ? Icons.volume_up_rounded : Icons.volume_off_rounded),
              ),
              IconButton(tooltip: 'Tạm dừng', onPressed: _van.ketThuc ? null : _moTamDung, icon: const Icon(Icons.pause_rounded)),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 2, 12, 6),
                  child: ValueListenableBuilder<int>(
                    valueListenable: _soLieu,
                    // Đủ chỗ thì dàn đều; điểm dài hoặc màn hẹp thì co cả hàng thay vì tràn ngang.
                    builder: (context, _, _) => LayoutBuilder(
                      builder: (context, c) => FittedBox(
                        fit: BoxFit.scaleDown,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minWidth: c.maxWidth),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              CustomPaint(
                                painter: _NapChuSo(
                                  kieu: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800, fontFeatures: const [FontFeature.tabularFigures()]),
                                  coChu: MediaQuery.textScalerOf(context),
                                  matDoMan: MediaQuery.devicePixelRatioOf(context),
                                ),
                                child: OSoLieu(nhan: 'Điểm', giaTri: '${_van.diem}', bieuTuong: Icons.emoji_events_outlined),
                              ),
                              OSoLieu(nhan: 'Kỷ lục', giaTri: '${kl?.diem ?? 0}', bieuTuong: Icons.military_tech_outlined),
                              _OHoa(hoa: _hoaHienThi, luot: _daDungVatPham, giam: dv.caiDat.giamChuyenDong || MediaQuery.disableAnimationsOf(context)),
                              _TiepTheo(cap: _van.capKe, ten: tt.labelSmall),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                ValueListenableBuilder<int>(
                  valueListenable: _soLieu,
                  builder: (context, _, _) => _ThanhSao(diem: _van.diem),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: LayoutBuilder(builder: (context, c) {
                      final k = math.max(0.0, math.min((c.maxWidth - 2 * beDayKhung) / beRongBang, (c.maxHeight - 2 * beDayKhung) / chieuCaoBang));
                      final size = Size(beRongBang * k, chieuCaoBang * k);
                      double xBang(Offset o) => (o.dx - beDayKhung) / k;
                      final giam = dv.caiDat.giamChuyenDong || MediaQuery.of(context).disableAnimations;
                      return Center(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onPanStart: (d) => _ngam(xBang(d.localPosition)),
                          onPanUpdate: (d) => _ngam(xBang(d.localPosition)),
                          onPanEnd: (_) {
                            if (!_tamDung && !_dangMoHop && !_dangXoa) _tha();
                          },
                          onTapDown: (d) {
                            if (!_dangXoa) _ngam(xBang(d.localPosition));
                          },
                          onTapUp: (d) {
                            if (_tamDung || _dangMoHop) return;
                            if (_dangXoa) {
                              unawaited(_chamBang(d.localPosition - const Offset(beDayKhung, beDayKhung), k));
                            } else {
                              _ngam(xBang(d.localPosition));
                              _tha();
                            }
                          },
                          // Rung cả khung lẫn vật: nếu chỉ dịch phần vẽ bên trong thì vật sát thành bị cắt mất mép.
                          // Ranh giới vẽ: mỗi khung chỉ ghi lại bảng chơi, không ghi lại thanh trên, ô số liệu và nút.
                          child: RepaintBoundary(
                            child: AnimatedBuilder(
                              animation: _tick,
                              builder: (_, con) {
                                final bien = giam ? 0.0 : _rung * 12 * k;
                                return Transform.translate(
                                  offset: bien == 0 ? Offset.zero : Offset(math.sin(_van.thoiGian * 90), math.cos(_van.thoiGian * 77)) * bien,
                                  child: con,
                                );
                              },
                              child: DecoratedBox(
                                // Khung góc vuông: mép nhìn thấy trùng đúng vùng vật lý nên dễ căn vật sát góc.
                                decoration: const BoxDecoration(color: Color(0xFF7A4B26)),
                                child: Padding(
                                  padding: const EdgeInsets.all(beDayKhung),
                                  child: CustomPaint(
                                    key: const ValueKey('long-khung'),
                                    size: size,
                                    painter: VeBang(
                                      van: _van,
                                      hieuUng: _hieuUng,
                                      dangXoa: _dangXoa,
                                      tick: _tick,
                                      giamChuyenDong: giam,
                                      matDoMan: MediaQuery.devicePixelRatioOf(context),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  child: Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: ValueListenableBuilder<int>(
                          valueListenable: _soLieu,
                          builder: (context, _, _) => _NutHoTro(
                            loai: LoaiCongCu.nuocSuoi,
                            ten: 'Nước Suối Núi Cấm',
                            tenNgan: 'Nước Suối',
                            mo: 'Vật kế tiếp hợp nhất được với mọi vật',
                            dangDung: _van.vanNangDangCam ? 'Sẵn sàng' : null,
                            khoa: khoa,
                            khiCham: () => _dungVatPham(_VatPhamHoTro.vanNang),
                          ),
                        ),
                      ),
                      Expanded(
                        child: _NutHoTro(
                          loai: LoaiCongCu.gioBayNui,
                          ten: 'Gió Bảy Núi',
                          mo: 'Đổi vật đang cầm sang vật khác',
                          khoa: khoa,
                          khiCham: () => _dungVatPham(_VatPhamHoTro.doi),
                        ),
                      ),
                      Expanded(
                        child: _NutHoTro(
                          loai: LoaiCongCu.gayTre,
                          ten: 'Gậy Tre',
                          mo: 'Chạm một vật trên bảng để gỡ bỏ',
                          dangDung: _dangXoa ? 'Chạm vật' : null,
                          khoa: khoa,
                          khiCham: () => _dungVatPham(_VatPhamHoTro.xoa),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TiepTheo extends StatelessWidget {
  const _TiepTheo({required this.cap, required this.ten});
  final int cap;
  final TextStyle? ten;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Vật kế tiếp: ${dsVatPham[cap].ten}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 34, height: 34, child: CustomPaint(painter: _VeNho(cap))),
          Text('Kế tiếp', style: ten),
        ],
      ),
    );
  }
}

class _VeNho extends CustomPainter {
  _VeNho(this.cap);
  final int cap;
  @override
  void paint(Canvas canvas, Size size) {
    veVat(canvas, cap, size.center(Offset.zero), size.width / 2);
  }

  @override
  bool shouldRepaint(covariant _VeNho old) => old.cap != cap;
}

/// Nạp sẵn mười chữ số của ô Điểm vào bảng chữ của bộ vẽ, ở đúng tỉ lệ đang hiện và bốn vị trí lẻ của điểm ảnh mà bộ vẽ phân biệt. Chữ số
/// gặp lần đầu giữa ván buộc bộ vẽ nới bảng chữ, mất tới 15 ms đúng lúc vật vừa gộp. Vẽ MỘT lần ra ảnh riêng, không vẽ gì lên màn: mọi
/// thứ để trong cảnh đều bị vẽ lại ở mỗi khung.
class _NapChuSo extends CustomPainter {
  _NapChuSo({required this.kieu, required this.coChu, required this.matDoMan});
  final TextStyle? kieu;
  final TextScaler coChu;
  final double matDoMan;

  static (TextStyle?, TextScaler, double)? _daNap;
  static ui.Image? _anh; // giữ lại tới lần nạp sau để luồng vẽ kịp dựng

  @override
  void paint(Canvas canvas, Size size) {
    final tiLe = canvas.getTransform()[0] * matDoMan; // gồm cả mức co của FittedBox
    final khoa = (kieu, coChu, tiLe);
    if (_daNap == khoa) return;
    _daNap = khoa;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec)..scale(tiLe);
    var rong = 0.0, cao = 0.0;
    for (var so = 0; so < 10; so++) {
      final tp = TextPainter(text: TextSpan(text: '$so', style: kieu), textScaler: coChu, textDirection: TextDirection.ltr)..layout();
      for (var nac = 0; nac < 4; nac++) {
        tp.paint(c, Offset(((rong * tiLe).floor() + nac / 4) / tiLe, 0));
        rong += tp.width + 1;
      }
      cao = tp.height;
      tp.dispose();
    }
    final hinh = rec.endRecording();
    _anh?.dispose();
    _anh = hinh.toImageSync((rong * tiLe).ceil(), (cao * tiLe).ceil());
    hinh.dispose();
  }

  @override
  bool shouldRepaint(covariant _NapChuSo old) => old.kieu != kieu || old.coChu != coChu || old.matDoMan != matDoMan;
}

/// Ô số Hoa Núi đang có: cùng khuôn với [OSoLieu], dùng đúng bông hoa ở dòng giá của công cụ. Mỗi lần trả giá, số "−5" bay lên rồi tắt.
class _OHoa extends StatelessWidget {
  const _OHoa({required this.hoa, required this.luot, required this.giam});
  final int hoa;

  /// Số lần đã dùng công cụ trong ván: đổi là vừa trả giá.
  final int luot;
  final bool giam;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final mau = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Đang có $hoa Hoa Núi',
      child: ExcludeSemantics(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: mau.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: mau.outline)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(mainAxisSize: MainAxisSize.min, spacing: 4, children: [
                    const BieuTuongHoa(),
                    Text('Hoa Núi', style: tt.labelSmall?.copyWith(color: mau.onSurfaceVariant)),
                  ]),
                  Text('$hoa', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800, fontFeatures: const [FontFeature.tabularFigures()])),
                ],
              ),
            ),
            if (luot > 0 && !giam)
              Positioned(
                right: 6,
                bottom: 6,
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(luot),
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 900),
                  builder: (_, v, con) => v >= 1 ? const SizedBox.shrink() : Transform.translate(offset: Offset(0, -14 * v), child: Opacity(opacity: 1 - v * v, child: con)),
                  child: Text('−$giaVatPham', style: tt.labelLarge?.copyWith(color: mau.error, fontWeight: FontWeight.w800)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NutHoTro extends StatelessWidget {
  const _NutHoTro({required this.loai, required this.ten, required this.mo, required this.khiCham, this.tenNgan, this.dangDung, this.khoa});
  final LoaiCongCu loai;
  final String ten;
  final String? tenNgan;
  final String mo;
  final VoidCallback khiCham;

  /// Chữ thay dòng giá khi công cụ đang bật.
  final String? dangDung;

  /// Lý do chưa dùng được (hết lượt, thiếu Hoa): nút mờ đi nhưng vẫn chạm được để xem lời giải thích.
  final String? khoa;

  @override
  Widget build(BuildContext context) {
    final mau = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final bat = dangDung != null;
    final moDi = !bat && khoa != null;
    final chuPhu = tt.labelSmall?.copyWith(color: bat ? mau.onPrimaryContainer : mau.onSurfaceVariant, fontWeight: FontWeight.w600);
    return Semantics(
      button: true,
      label: '$ten, giá $giaVatPham Hoa Núi mỗi lần. $mo${bat ? '. $dangDung' : moDi ? '. $khoa' : ''}',
      excludeSemantics: true,
      onTap: khiCham,
      child: Tooltip(
        message: '$ten · giá $giaVatPham Hoa mỗi lần\n$mo',
        child: InkWell(
          onTap: khiCham,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: bat ? mau.primaryContainer : mau.surface,
              border: Border.all(color: bat ? mau.primary : mau.outlineVariant, width: bat ? 2 : 1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              spacing: 8,
              children: [
                Opacity(opacity: moDi ? 0.4 : 1, child: BieuTuongCongCu(loai)),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tenNgan ?? ten, style: tt.labelMedium?.copyWith(color: bat ? mau.onPrimaryContainer : mau.onSurface, fontWeight: FontWeight.w700)),
                        if (bat || moDi)
                          Text(dangDung ?? khoa!, style: chuPhu)
                        else
                          Row(mainAxisSize: MainAxisSize.min, spacing: 3, children: [Text('Giá $giaVatPham', style: chuPhu), const BieuTuongHoa(co: 12)]),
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
}

/// Thanh tiến tới mốc sao kế (2000 / 5000 / 9000 điểm).
class _ThanhSao extends StatelessWidget {
  const _ThanhSao({required this.diem});
  final int diem;

  @override
  Widget build(BuildContext context) {
    const moc = [0, 2000, 5000, 9000];
    final sao = saoTheoDiem(diem);
    final tu = moc[sao], den = sao >= 3 ? moc[3] : moc[sao + 1];
    final ti = sao >= 3 ? 1.0 : ((diem - tu) / (den - tu)).clamp(0.0, 1.0);
    final mau = Theme.of(context).colorScheme;
    return Semantics(
      label: sao >= 3 ? 'Đã đạt 3 sao' : 'Tiến tới sao ${sao + 1}: $diem trên $den điểm',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
        child: Row(
          children: [
            for (var i = 1; i <= 3; i++) Icon(i <= sao ? Icons.star_rounded : Icons.star_border_rounded, size: 18, color: mau.primary),
            const SizedBox(width: 8),
            Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: ti, minHeight: 6))),
          ],
        ),
      ),
    );
  }
}
