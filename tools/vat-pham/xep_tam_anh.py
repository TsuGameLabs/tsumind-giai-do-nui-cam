"""Xếp các ảnh vật phẩm do dung_3d.py kết xuất thành MỘT tấm ảnh chung và sinh bảng toạ độ ô cho mã Dart.

Dùng: python3 xep_tam_anh.py <thư mục ảnh 00.png..10.png>   (cần pillow, numpy)
Ghi:  app/assets/vat_pham.webp, app/lib/giao_dien/o_anh_vat.dart
"""
import pathlib
import re
import sys

import numpy as np
from PIL import Image

GOC = pathlib.Path(__file__).resolve().parents[2]
MAT_DO = 2.6  # điểm ảnh trên một đơn vị bảng
LE = 3  # lề trong suốt quanh mỗi ô, chặn màu ô bên cạnh lem sang khi nội suy
RONG = 1060
BK_SANG = 150  # bán kính ô ánh sáng dùng chung


def luoi(n):
    a = (np.arange(n) + 0.5) / n * 2 - 1
    return np.meshgrid(a, a)


def mep_tron(bk):
    """Độ đục của hình tròn bán kính bk, mép khử răng cưa một điểm ảnh."""
    x, y = luoi(round(bk * 2))
    return np.clip(bk - np.hypot(x, y) * bk + 0.5, 0, 1)


def vat(tep, bk):
    anh = Image.open(tep).convert("RGBA")
    # Thu nhỏ trên kênh đã nhân độ đục để mép không dính màu nền.
    a = np.asarray(anh, np.float32) / 255
    a[..., :3] *= a[..., 3:]
    n = round(bk * 2)
    k = np.stack([np.asarray(Image.fromarray(a[..., i]).resize((n, n), Image.LANCZOS)) for i in range(4)], -1)
    k = np.clip(k, 0, 1) * mep_tron(bk)[..., None]
    k[..., :3] = np.where(k[..., 3:] > 0, k[..., :3] / np.maximum(k[..., 3:], 1e-4), 0)
    return Image.fromarray((np.clip(k, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")


def sang(bk):
    """Lớp ánh sáng đứng yên khi vật xoay: mép dưới tối dần và vệt sáng trên trái."""
    x, y = luoi(bk * 2)
    d = np.hypot(x, y)
    toi = 0.30 * np.clip((np.hypot(x + 0.18, y + 0.24) - 0.72) / 0.58, 0, 1) ** 1.6 + 0.22 * np.clip((d - 0.9) / 0.1, 0, 1)
    g = -0.72
    u, v = (x + 0.44) * np.cos(g) - (y + 0.5) * np.sin(g), (x + 0.44) * np.sin(g) + (y + 0.5) * np.cos(g)
    vet = 0.62 * np.exp(-((u / 0.24) ** 2 + (v / 0.11) ** 2) ** 1.5)
    quang = 0.16 * np.exp(-((x + 0.35) ** 2 + (y + 0.4) ** 2) / 0.18)
    trang = 1 - (1 - vet) * (1 - quang)
    duc = trang + toi * (1 - trang)
    mau = np.where(duc > 0, trang / np.maximum(duc, 1e-4), 0)
    ra = np.stack([mau, mau, mau, duc * mep_tron(bk)], -1)
    return Image.fromarray((ra * 255 + 0.5).astype(np.uint8), "RGBA")


def main():
    nguon = pathlib.Path(sys.argv[1])
    bk = [int(r) for r in re.findall(r"banKinh: (\d+)", (GOC / "app/lib/loi/vat_pham.dart").read_text("utf-8"))]
    assert len(bk) == 10, bk
    bk.append(bk[0])  # vật vạn năng cùng cỡ cấp 0
    o = [vat(nguon / f"{i:02}.png", r * MAT_DO) for i, r in enumerate(bk)] + [sang(BK_SANG)]
    cho, x, y, cao = [None] * len(o), 0, 0, 0
    for i in sorted(range(len(o)), key=lambda i: -o[i].width):
        c = o[i].width + 2 * LE
        if x + c > RONG:
            x, y, cao = 0, y + cao, 0
        cho[i] = (x, y, c)
        x, cao = x + c, max(cao, c)
    tam = Image.new("RGBA", (RONG, y + cao))
    for anh, (x, y, _) in zip(o, cho):
        tam.paste(anh, (x + LE, y + LE))
    tep = GOC / "app/assets/vat_pham.webp"
    tam.save(tep, quality=88, alpha_quality=95, method=6)
    dong = "\n".join(f"  ({x}, {y}, {c})," for x, y, c in cho[:-1])
    (GOC / "app/lib/giao_dien/o_anh_vat.dart").write_text(
        f"""/// Toạ độ ô trong `assets/vat_pham.webp`. Tệp do `tools/vat-pham/xep_tam_anh.py` sinh ra, không sửa tay.
library;

/// Lề trong suốt quanh mỗi ô (điểm ảnh).
const double leO = {LE};

/// Điểm ảnh trên một đơn vị bảng ở cỡ gốc của vật.
const double matDoAnhVat = {MAT_DO};

/// Ô vuông (trái, trên, cạnh) theo cấp; ô cuối là vật vạn năng.
const List<(double, double, double)> oVat = [
{dong}
];

/// Ô ánh sáng dùng chung, vẽ đè lên mọi vật và không xoay.
const (double, double, double) oSang = {cho[-1]};
""", "utf-8")
    print(tam.size, tep.stat().st_size)


main()
