"""Dựng mô hình 3D của 10 vật phẩm + vật vạn năng rồi kết xuất ra PNG nền trong suốt.

Chạy:  blender -b -P tools/vat-pham/dung_3d.py -- <thư mục ra> [mẫu] [chỉ số,...] [cỡ ảnh]
Sau đó tools/vat-pham/xep_tam_anh.py xếp thành app/assets/vat_pham.webp. Mọi hình dựng bằng mã, không dùng mô hình hay ảnh ngoài.

Hệ toạ độ: +X sang phải, +Y lên trên, +Z về phía người xem. Vật luôn nằm gọn trong hình cầu bán kính 1.
Ánh sáng đối xứng quanh trục nhìn vì ảnh này XOAY theo vật; vệt sáng đứng yên vẽ riêng ở xep_tam_anh.py.
"""
import math
import random
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector

doi = sys.argv[sys.argv.index("--") + 1:]
RA = doi[0]
MAU = int(doi[1]) if len(doi) > 1 else 64
CHON = [int(v) for v in doi[2].split(",")] if len(doi) > 2 else list(range(11))
CO = int(doi[3]) if len(doi) > 3 else 560


def mau(ma, a=1.0):
    """'#rrggbb' (sRGB) sang tuyến tính."""
    v = [int(ma[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    return tuple(x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in v) + (a,)


def chat(ten, co, nham=0.35, phu=0.0, tan=0.0, phat=0.0, thuoc_tinh=None, trong=0.0):
    m = bpy.data.materials.new(ten)
    m.use_nodes = True
    n = m.node_tree.nodes["Principled BSDF"]
    if thuoc_tinh:
        a = m.node_tree.nodes.new("ShaderNodeVertexColor")
        a.layer_name = thuoc_tinh
        m.node_tree.links.new(a.outputs["Color"], n.inputs["Base Color"])
        if phat:
            m.node_tree.links.new(a.outputs["Color"], n.inputs["Emission Color"])
    else:
        n.inputs["Base Color"].default_value = mau(co)
        n.inputs["Emission Color"].default_value = mau(co)
    n.inputs["Emission Strength"].default_value = phat
    n.inputs["Roughness"].default_value = nham
    n.inputs["Coat Weight"].default_value = phu
    n.inputs["Coat Roughness"].default_value = 0.12
    n.inputs["Subsurface Weight"].default_value = tan
    n.inputs["Subsurface Radius"].default_value = (0.25, 0.12, 0.06)
    n.inputs["Alpha"].default_value = 1 - trong
    return m


def them(luoi, m, goc=None, muot=True):
    o = bpy.data.objects.new(luoi.name, luoi)
    bpy.context.scene.collection.objects.link(o)
    luoi.materials.append(m)
    if muot:
        for p in luoi.polygons:
            p.use_smooth = True
    if goc is not None:
        o.matrix_world = goc
    return o


def bm_luoi(ten, f):
    bm = bmesh.new()
    f(bm)
    me = bpy.data.meshes.new(ten)
    bm.to_mesh(me)
    bm.free()
    return me


def cau(m, tam=(0, 0, 0), r=1.0, ti=(1, 1, 1), xoay=(0, 0, 0), chia=48, goc=None):
    me = bm_luoi("cau", lambda b: bmesh.ops.create_uvsphere(b, u_segments=chia, v_segments=chia // 2, radius=1))
    mt = Matrix.Translation(tam) @ euler(xoay) @ Matrix.Diagonal((r * ti[0], r * ti[1], r * ti[2], 1))
    return them(me, m, (goc or Matrix()) @ mt)


def euler(x):
    return Matrix.Rotation(math.radians(x[2]), 4, "Z") @ Matrix.Rotation(math.radians(x[1]), 4, "Y") @ Matrix.Rotation(math.radians(x[0]), 4, "X")


def non(m, day, dinh, r1, r2=0.0, chia=32, goc=None):
    """Hình nón/trụ từ điểm [day] tới [dinh]."""
    a, b = Vector(day), Vector(dinh)
    d = b - a
    me = bm_luoi("non", lambda bm: bmesh.ops.create_cone(bm, cap_ends=True, segments=chia, radius1=r1, radius2=r2, depth=d.length))
    return them(me, m, (goc or Matrix()) @ Matrix.Translation((a + b) / 2) @ d.to_track_quat("Z", "Y").to_matrix().to_4x4(), muot=chia > 8)


def hop(m, tam, co, goc=None, vat=0.012):
    def f(bm):
        bmesh.ops.create_cube(bm, size=1)
        bmesh.ops.scale(bm, vec=co, verts=bm.verts)
        bmesh.ops.bevel(bm, geom=bm.edges[:], offset=vat, segments=2, affect="EDGES")
    return them(bm_luoi("hop", f), m, (goc or Matrix()) @ Matrix.Translation(tam), muot=False)


def la(m, goc, dai, rong, cong=0.25, day=0.02, n=14):
    """Chiếc lá cong: gốc ở (0,0,0), mọc theo +Y, mặt hướng +Z."""
    v, f = [], []
    for i in range(n + 1):
        t = i / n
        w = rong * 1.85 * (t + 0.03) ** 0.62 * (1 - t) ** 0.85
        z = -cong * dai * t * t
        for s in (-1, -0.5, 0, 0.5, 1):
            v.append((s * w, dai * t, z + 0.14 * w * abs(s)))
    for i in range(n):
        for j in range(4):
            k = i * 5 + j
            f.append((k, k + 1, k + 6, k + 5))
    me = bpy.data.meshes.new("la")
    me.from_pydata(v, [], f)
    o = them(me, m, goc)
    s = o.modifiers.new("day", "SOLIDIFY")
    s.thickness = day
    return o


def fib(n):
    k = np.arange(n) + 0.5
    phi = np.arccos(1 - 2 * k / n)
    th = math.pi * (1 + 5 ** 0.5) * k
    return np.stack([np.cos(th) * np.sin(phi), np.cos(phi), np.sin(th) * np.sin(phi)], 1)


def huong(p, xoay=0.0):
    """Ma trận đặt +Z theo pháp tuyến [p] trên mặt cầu, +Y hướng về cực trên."""
    z = Vector(p).normalized()
    y = Vector((0, 1, 0)) - z * z.y
    y = y.normalized() if y.length > 1e-4 else Vector((1, 0, 0))
    x = y.cross(z)
    return Matrix((x, y, z)).transposed().to_4x4() @ Matrix.Rotation(xoay, 4, "Z")


def cau_nhap_nho(m, ham, chia=7):
    """Mặt cầu mịn, [ham](điểm đơn vị Nx3) trả (bán kính N, màu Nx3 tuyến tính)."""
    me = bm_luoi("nhap", lambda b: bmesh.ops.create_icosphere(b, subdivisions=chia, radius=1))
    p = np.empty(len(me.vertices) * 3, np.float32)
    me.vertices.foreach_get("co", p)
    p = p.reshape(-1, 3)
    p /= np.linalg.norm(p, axis=1, keepdims=True)
    r, c = ham(p)
    me.vertices.foreach_set("co", (p * r[:, None]).astype(np.float32).ravel())
    a = me.color_attributes.new("mau", "FLOAT_COLOR", "POINT")
    a.data.foreach_set("color", np.concatenate([c, np.ones((len(c), 1))], 1).astype(np.float32).ravel())
    return them(me, m)


def tron(a, b, t):
    t = np.clip(t, 0, 1)[:, None]
    return np.array(a[:3])[None] * (1 - t) + np.array(b[:3])[None] * t


def em(t):
    t = np.clip(t, 0, 1)
    return t * t * (3 - 2 * t)


def nhieu(p, tan, hat):
    """Nhiễu trơn rẻ tiền: tổng vài sóng hướng ngẫu nhiên."""
    g = np.random.default_rng(hat)
    s = np.zeros(len(p))
    for _ in range(7):
        d = g.normal(size=3)
        s += np.sin(p @ (d / np.linalg.norm(d)) * tan * g.uniform(0.6, 1.5) + g.uniform(0, 6.3))
    return s / 7


# ---------- khung cảnh ----------

def canh(bong):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.render.engine = "CYCLES"
    s.cycles.device = "CPU"
    s.cycles.samples = MAU
    s.cycles.use_denoising = True
    s.cycles.max_bounces = 6
    s.render.resolution_x = s.render.resolution_y = CO
    s.render.film_transparent = True
    s.render.image_settings.file_format = "PNG"
    s.render.image_settings.color_mode = "RGBA"
    s.view_settings.view_transform = "Standard"
    w = bpy.data.worlds.new("the gioi")
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (1, 1, 1, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.42
    s.world = w
    c = bpy.data.cameras.new("may")
    c.type = "ORTHO"
    c.ortho_scale = 2.0
    o = bpy.data.objects.new("may", c)
    o.location = (0, 0, 6)
    s.collection.objects.link(o)
    s.camera = o
    l = bpy.data.lights.new("den", "AREA")
    l.shape = "DISK"
    l.size = 2.4
    l.energy = 215
    d = bpy.data.objects.new("den", l)
    d.location = (0, 0, 5)
    d.visible_glossy = bong
    s.collection.objects.link(d)


def kinh(sac="#dff6ff", dam=0.85, mep=0.32):
    """Vỏ thuỷ tinh giả: trong suốt ở giữa, ánh màu ở mép."""
    m = bpy.data.materials.new("kinh")
    m.use_nodes = True
    t = m.node_tree
    t.nodes.clear()
    ra = t.nodes.new("ShaderNodeOutputMaterial")
    tr = t.nodes.new("ShaderNodeMixShader")
    a = t.nodes.new("ShaderNodeBsdfTransparent")
    b = t.nodes.new("ShaderNodeEmission")
    b.inputs[0].default_value = mau(sac)
    b.inputs[1].default_value = 1.0
    f = t.nodes.new("ShaderNodeLayerWeight")
    f.inputs[0].default_value = mep
    k = t.nodes.new("ShaderNodeMath")
    k.operation = "MULTIPLY"
    k.inputs[1].default_value = dam
    t.links.new(f.outputs["Facing"], k.inputs[0])
    t.links.new(k.outputs[0], tr.inputs[0])
    t.links.new(a.outputs[0], tr.inputs[1])
    t.links.new(b.outputs[0], tr.inputs[2])
    t.links.new(tr.outputs[0], ra.inputs[0])
    o = cau(m, r=0.999, chia=96)
    o.visible_shadow = False
    o.visible_diffuse = False
    return o


def nen_cau(tren, duoi, giua=None, r=0.985):
    """Nửa cầu sau làm phông nền, chuyển màu theo chiều dọc."""
    def f(p):
        t = em((p[:, 1] + 0.9) / 1.8)
        if giua is None:
            return np.full(len(p), r), tron(mau(duoi), mau(tren), t)
        c = np.where((t < 0.5)[:, None], tron(mau(duoi), mau(giua), t * 2), tron(mau(giua), mau(tren), t * 2 - 1))
        return np.full(len(p), r), c
    o = cau_nhap_nho(chat("nen", "#ffffff", nham=1, phat=0.55, thuoc_tinh="mau"), f, chia=5)
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z > 0.02], context="VERTS")
    bm.to_mesh(o.data)
    bm.free()
    return o


def chom_cau(m_mat, m_than, cao, goc, r=0.975, song=0.0, hat=1):
    """Phần cầu nằm dưới mặt phẳng y=cao (trong hệ nghiêng [goc]): mặt nước hoặc mặt đất."""
    def f(bm):
        bmesh.ops.create_uvsphere(bm, u_segments=96, v_segments=48, radius=r)
        bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, cao, 0), plane_no=(0, 1, 0), clear_outer=True)
    than = them(bm_luoi("than", f), m_than, goc)
    R = math.sqrt(max(0, r * r - cao * cao))
    v, fa, n, k = [(0, cao, 0)], [], 96, 28
    g = np.random.default_rng(hat)
    pha = g.uniform(0, 6.3, 5)
    for i in range(1, k + 1):
        for j in range(n):
            q = R * i / k
            a = 2 * math.pi * j / n
            x, z = q * math.cos(a), q * math.sin(a)
            h = song * (math.sin(13 * x + 7 * z + pha[0]) + math.sin(21 * z - 9 * x + pha[1]) + math.sin(5 * x + 17 * z + pha[2])) * (1 - (i / k) ** 6)
            v.append((x, cao + 0.002 + h, z))
    for j in range(n):
        fa.append((0, 1 + (j + 1) % n, 1 + j))
        for i in range(k - 1):
            a, b = 1 + i * n + j, 1 + i * n + (j + 1) % n
            fa.append((a, b, b + n, a + n))
    me = bpy.data.meshes.new("mat")
    me.from_pydata(v, [], fa)
    them(me, m_mat, goc)
    return than


def nui(goc, tam, cao, rong, m, hat, chia=5, chan=0.0):
    """Ngọn núi đá gồ ghề phủ xanh: chóp bị nhiễu đẩy."""
    n, k = 56, 26
    v, c, f = [], [], []
    g = np.random.default_rng(hat)
    pha = g.uniform(0, 6.3, 8)
    xanh, dam, sang = mau("#3f9a4a"), mau("#1f6a3a"), mau("#9ad36a")
    for i in range(k + 1):
        t = i / k
        for j in range(n):
            a = 2 * math.pi * j / n
            gan = 0.16 * math.sin(3 * a + pha[0]) + 0.12 * math.sin(5 * a + pha[1] + t * 2) + 0.07 * math.sin(9 * a + pha[2])
            q = rong * t ** 0.85 * (1 + gan * (0.35 + 0.65 * t))
            y = cao * (1 - t) ** 1.12 + 0.02 * math.sin(7 * a + 9 * t + pha[3])
            v.append((tam[0] + q * math.cos(a), tam[1] + y, tam[2] + q * math.sin(a)))
            s = 0.5 + 0.5 * math.sin(6 * a + pha[4] + 5 * t)
            e = [xanh[x] * (1 - s) + dam[x] * s for x in range(3)]
            w = max(0, 1 - t * 2.2)
            c.append([e[x] * (1 - w) + sang[x] * w for x in range(3)] + [1])
    for i in range(k):
        for j in range(n):
            a, b = i * n + j, i * n + (j + 1) % n
            f.append((a, b, b + n, a + n))
    me = bpy.data.meshes.new("nui")
    me.from_pydata(v, [], f)
    at = me.color_attributes.new("mau", "FLOAT_COLOR", "POINT")
    at.data.foreach_set("color", np.array(c, np.float32).ravel())
    return them(me, m, goc)


def may(goc, tam, co, m):
    for dx, dy, r in ((-0.75, 0, 0.5), (0, 0.16, 0.72), (0.72, 0.02, 0.52), (1.25, -0.05, 0.32), (-1.25, -0.06, 0.3)):
        cau(m, (tam[0] + dx * co, tam[1] + dy * co, tam[2]), r * co, (1.15, 0.8, 0.8), goc=goc, chia=24)


def choi(goc, tam, k):
    """Chòi tre mái lá ngắm cảnh."""
    tre, san, mai, mai2 = chat("tre", "#d8a24a", 0.5, 0.2), chat("san", "#a8682e", 0.7), chat("mai la", "#e9b95c", 0.8), chat("mai la 2", "#c98d38", 0.8)
    x, y, z = tam
    hop(san, (x, y + 0.13 * k, z), (0.86 * k, 0.06 * k, 0.66 * k), goc)
    for dx in (-0.36, 0, 0.36):
        for dz in (-0.26, 0.26):
            if dx or dz < 0:
                non(tre, (x + dx * k, y - 0.06 * k, z + dz * k), (x + dx * k, y + 0.66 * k, z + dz * k), 0.032 * k, 0.03 * k, 12, goc)
    for h in (0.24, 0.34):
        non(tre, (x - 0.36 * k, y + h * k, z + 0.26 * k), (x - 0.12 * k, y + h * k, z + 0.26 * k), 0.018 * k, 0.018 * k, 10, goc)
        non(tre, (x + 0.12 * k, y + h * k, z + 0.26 * k), (x + 0.36 * k, y + h * k, z + 0.26 * k), 0.018 * k, 0.018 * k, 10, goc)
    for lop, (r1, r2, y0, y1, m) in enumerate(((0.72, 0.44, 0.6, 0.8, mai), (0.54, 0.24, 0.76, 0.98, mai2), (0.34, 0.03, 0.93, 1.2, mai))):
        non(m, (x, y + y0 * k, z), (x, y + y1 * k, z), r1 * k, r2 * k, 28, goc)
    cau(mai2, (x, y + 1.2 * k, z), 0.05 * k, goc=goc, chia=14)


def thot_not(goc, tam, k):
    """Cây thốt nốt: thân cao thẳng, tán tròn xoè lá."""
    x, y, z = tam
    than, la_ = chat("than thot not", "#7d5a3a", 0.8), (chat("la tn", "#2c8f48", 0.5, 0.3), chat("la tn 2", "#57b548", 0.5, 0.3))
    dinh = (x + 0.03 * k, y + 0.78 * k, z)
    non(than, (x, y, z), dinh, 0.04 * k, 0.026 * k, 12, goc)
    for i in range(18):
        a, b = i * 2.4, math.acos(1 - 1.55 * (i + 0.5) / 18)
        h = Vector((math.sin(b) * math.cos(a), math.cos(b), math.sin(b) * math.sin(a)))
        la(la_[i % 2], goc @ Matrix.Translation(dinh) @ h.to_track_quat("Y", "Z").to_matrix().to_4x4(), 0.27 * k, 0.1 * k, 0.15, 0.01, 6)
    for a in (0.6, 1.5, 2.5):
        cau(chat("trai tn", "#4a2f3c", 0.4, 0.4), (dinh[0] + 0.07 * k * math.cos(a), dinh[1] - 0.05 * k, dinh[2] + 0.07 * k * math.sin(a)), 0.038 * k, goc=goc, chia=14)


def cay(goc, tam, k, m):
    non(chat("than cay", "#7a5230", 0.8), tam, (tam[0], tam[1] + 0.1 * k, tam[2]), 0.022 * k, 0.015 * k, 10, goc)
    for d, r in ((0.15, 0.1), (0.22, 0.075)):
        cau(m, (tam[0], tam[1] + d * k, tam[2]), r * k, goc=goc, chia=18)


def ca(goc, tam, dai, xoay, m, m2):
    g = goc @ Matrix.Translation(tam) @ euler((0, xoay, 0))
    cau(m, r=dai, ti=(1, 0.32, 0.36), goc=g, chia=28)
    cau(m2, (dai * 0.25, dai * 0.1, 0), dai * 0.45, (0.8, 0.5, 0.7), goc=g, chia=20)
    for s in (-1, 1):
        cau(m, (-dai * 1.15, 0, s * dai * 0.16), dai * 0.36, (1, 0.14, 0.42), (0, s * 28, 0), goc=g, chia=16)
        cau(m2, (dai * 0.25, 0, s * dai * 0.42), dai * 0.25, (0.7, 0.12, 0.8), (0, s * 30, 0), goc=g, chia=14)
        cau(chat("mat", "#1b1b1b", 0.2), (dai * 0.72, dai * 0.14, s * dai * 0.2), dai * 0.07, goc=g, chia=12)


# ---------- từng vật ----------

def giot_suong():
    nen_cau("#e6fbff", "#4fb9e6", "#9fe2f7")
    g = euler((20, 0, 0))
    chom_cau(chat("nuoc", "#b8f0ff", 0.08, 1, phat=0.45), chat("day", "#3aa6dc", 0.2, phat=0.5), -0.12, g, song=0.006)
    m = chat("la", "#58bf4f", 0.35, 0.5, phat=0.15)
    la(m, Matrix.Translation((-0.1, -0.5, 0.45)) @ euler((-8, 0, -34)), 1.2, 0.3, 0.15)
    la(m, Matrix.Translation((-0.1, -0.5, 0.45)) @ euler((-8, 0, 44)), 0.85, 0.24, 0.15)
    b = chat("bot", "#ffffff", 0.1, 1, phat=0.5)
    for x, y, r in ((0.45, 0.38, 0.09), (0.62, 0.12, 0.055), (-0.55, -0.35, 0.07), (-0.3, 0.58, 0.05)):
        cau(b, (x, y, 0.5), r, chia=20)
    kinh("#2f9fd6", 0.95, 0.42)


def trai_tram():
    # Đốm phấn nhỏ trên vỏ.
    dom_ts = fib(170) + np.random.default_rng(8).normal(0, 0.05, (170, 3))
    dom_ts /= np.linalg.norm(dom_ts, axis=1, keepdims=True)

    def f(p):
        n = nhieu(p, 5, 3)
        dom = np.exp(-(np.sqrt(np.maximum(0, 2 - 2 * (p @ dom_ts.T).max(1))) / 0.022) ** 2)[:, None]
        c = tron(mau("#4a1f78"), mau("#7c3fb4"), 0.45 + 0.3 * n)
        phan = em((p[:, 1] - 0.1) * 0.9)[:, None]
        return np.full(len(p), 0.985) + 0.004 * n, c * (1 - 0.35 * phan) + np.array(mau("#b692e0")[:3]) * 0.35 * phan + 0.22 * dom
    cau_nhap_nho(chat("tram", "#ffffff", 0.22, 0.9, 0.05, thuoc_tinh="mau"), f)
    g = euler((54, 0, 0))
    cau(chat("num", "#35124f", 0.6), (0, 0.97, 0), 0.24, (1, 0.35, 1), goc=g)
    dai = chat("dai", "#6fae4a", 0.5, 0.2)
    for i in range(5):
        la(dai, g @ Matrix.Translation((0, 0.985, 0)) @ Matrix.Rotation(i * 2 * math.pi / 5, 4, "Y") @ euler((72, 0, 0)), 0.42, 0.13, 0.55, 0.03)
    non(chat("cuong", "#8a5a34", 0.7), (0, 0.93, 0), (0.03, 1.2, 0.02), 0.05, 0.04, goc=g)


def trai_dau():
    hat = fib(74)
    g = np.array(euler((52, 0, 0)).to_3x3())
    hat = hat @ g.T

    def f(p):
        d = np.sqrt(np.maximum(0, 2 - 2 * (p @ hat.T).max(1)))
        lom = np.exp(-(d / 0.085) ** 2)
        tren = em(((p @ g)[:, 1] - 0.55) * 2)
        return 0.985 - 0.05 * lom, tron(mau("#e0202c"), mau("#ff7a58"), tren * 0.7) * (1 - 0.35 * lom[:, None])
    cau_nhap_nho(chat("dau", "#ffffff", 0.24, 0.8, 0.12, thuoc_tinh="mau"), f)
    m = chat("hat", "#ffd95a", 0.35, 0.5)
    for p in hat:
        if p[2] > -0.15:
            cau(m, r=0.05, ti=(0.62, 1, 0.4), goc=Matrix.Translation(Vector(p) * 0.955) @ huong(p), chia=14)
    e = euler((52, 0, 0))
    for lop, n, dai, goc_la in ((0, 7, 0.62, 74), (1, 5, 0.42, 58)):
        for i in range(n):
            la(chat("dai", ("#3fa845", "#6ccb57")[lop], 0.45, 0.3), e @ Matrix.Translation((0, 0.98 + 0.015 * lop, 0)) @ Matrix.Rotation((i + lop * 0.5) * 2 * math.pi / n, 4, "Y") @ euler((goc_la, 0, 0)), dai, 0.17, 0.55, 0.03)
    non(chat("cuong", "#57a24a", 0.5), (0, 0.95, 0), (0.05, 1.2, 0), 0.055, 0.045, goc=e)


def mang_cau():
    gai = fib(92)
    g = np.array(euler((52, 0, 0)).to_3x3())
    gai = gai @ g.T

    def f(p):
        k = np.sort(p @ gai.T, axis=1)
        d1, d2 = np.sqrt(np.maximum(0, 2 - 2 * k[:, -1])), np.sqrt(np.maximum(0, 2 - 2 * k[:, -2]))
        ria = em((d2 - d1) / 0.13)
        u = np.exp(-(d1 / 0.15) ** 2)
        c = tron(mau("#3f7d2c"), mau("#8ccb4e"), ria)
        c = c * (1 - 0.55 * u[:, None]) + np.array(mau("#d4f08a")[:3]) * 0.55 * u[:, None]
        return 0.86 + 0.09 * ria + 0.045 * u, c
    cau_nhap_nho(chat("mang cau", "#ffffff", 0.42, 0.25, 0.08, thuoc_tinh="mau"), f)
    e = euler((52, 0, 0))
    non(chat("cuong", "#8b6238", 0.8), (0, 0.88, 0), (0.04, 1.14, 0), 0.085, 0.07, goc=e)
    m = chat("la", "#2f8f3d", 0.35, 0.5)
    la(m, e @ Matrix.Translation((0, 1.0, 0)) @ euler((80, 0, -62)), 0.72, 0.19, 0.4, 0.025)
    la(m, e @ Matrix.Translation((0, 1.0, 0)) @ euler((78, 0, 40)), 0.6, 0.17, 0.4, 0.025)


def lua():
    cau(chat("nen lua", "#a8690f", 0.8), r=0.9)
    r = random.Random(5)
    ms = [chat("hat" + str(i), c, 0.38, 0.35, 0.05) for i, c in enumerate(("#f6c545", "#eab02c", "#ffdb70", "#d99a1e"))]
    for p in fib(330):
        if p[2] < -0.2:
            continue
        cau(ms[r.randrange(4)], r=0.135, ti=(0.42, 1, 0.42), goc=Matrix.Translation(Vector(p) * 0.925) @ huong(p, r.uniform(-0.5, 0.5)) @ euler((-16, 0, 0)), chia=14)
    xanh, song = chat("la lua", "#57ad3f", 0.45, 0.3), chat("bong", "#ffe48a", 0.35, 0.5)
    # Một bông lúa uốn cong phía trước, có lá.
    diem = [(-0.62 + 1.12 * t, -0.62 + 1.25 * t - 0.42 * t * t, 0.95 * math.sqrt(max(0.05, 1 - (-0.62 + 1.12 * t) ** 2 - (-0.62 + 1.25 * t - 0.42 * t * t) ** 2)) + 0.02) for t in np.linspace(0, 1, 15)]
    for a, b in zip(diem, diem[1:]):
        non(xanh, a, b, 0.03, 0.03, 10)
    for i, (a, b) in enumerate(zip(diem[5:], diem[6:])):
        d = (Vector(b) - Vector(a)).normalized()
        for s in (-1, 1):
            ng = Vector((-d.y, d.x, 0)) * s
            h = (d * 0.8 + ng * 0.75).normalized()
            cau(song, r=0.15, ti=(0.46, 1, 0.46), goc=Matrix.Translation(Vector(a) * 0.985 + ng * 0.085) @ Matrix.Rotation(math.atan2(-h.x, h.y), 4, "Z"), chia=16)
    la(xanh, Matrix.Translation((-0.5, -0.5, 0.72)) @ euler((-5, 0, 12)), 0.95, 0.1, 0.35, 0.02)
    la(xanh, Matrix.Translation((-0.5, -0.52, 0.72)) @ euler((0, 15, -88)), 0.95, 0.1, 0.3, 0.02)


def ca_na():
    nen_cau("#fff6bf", "#a8a21e", "#e6de62")
    g = euler((22, 0, 0))
    chom_cau(chat("ruou", "#f4ec8a", 0.1, 1, phat=0.35), chat("long", "#c4bc34", 0.25, phat=0.45), 0.36, g, song=0.006)
    m, n = chat("ca na", "#7fa52e", 0.22, 0.9, 0.1), chat("ca na 2", "#9fbf3a", 0.22, 0.9, 0.1)
    vt = ((-0.42, -0.28, 0.72, 20), (0.1, -0.5, 0.74, -35), (0.5, -0.1, 0.72, 60), (0.02, 0.0, 0.86, -10), (-0.3, 0.3, 0.72, 75), (-0.08, -0.82, 0.42, 80), (0.55, -0.55, 0.5, 20), (-0.62, 0.08, 0.5, 0), (0.33, 0.33, 0.72, 15))
    for i, (x, y, z, a) in enumerate(vt):
        gm = Matrix.Translation((x, y, z)) @ euler((0, 15, a))
        cau((m, n)[i % 2], r=0.235, ti=(0.74, 1, 0.74), goc=gm, chia=32)
        cau(chat("dau", "#4d5f17", 0.6), (0, 0.225, 0.03), 0.04, goc=gm, chia=12)
    la(chat("la", "#3c9144", 0.35, 0.5), Matrix.Translation((0.12, 0.42, 0.72)) @ euler((-15, 10, -48)), 0.62, 0.17, 0.3)
    la(chat("la", "#3c9144", 0.35, 0.5), Matrix.Translation((0.08, 0.42, 0.72)) @ euler((-15, -10, 38)), 0.55, 0.15, 0.3)
    kinh("#77741a", 0.95, 0.34)


def bup_mang(goc):
    """Búp măng: các lớp bẹ nhọn ôm chồng lên nhau, bẹ trên thò ra khỏi bẹ dưới."""
    def bk(y):
        return 0.43 * max(0.0, 1 - max(0.0, y) / 1.36) ** 0.62

    n, k = 72, 12
    m = chat("be mang", "#ffffff", 0.5, 0.2, 0.05, thuoc_tinh="mau")
    duoi, than, dau = mau("#8a5a2b"), mau("#d9b56a"), mau("#8fc04a")
    for t in range(8):
        y0, cao, pha = t * 0.155 - 0.05, 0.56 - t * 0.022, t * math.pi * 0.62 + 1.1
        v, c, f = [], [], []
        for i in range(k + 1):
            u = i / k
            for j in range(n + 1):
                a = 2 * math.pi * j / n
                y = y0 + cao * u * (0.42 + 0.58 * abs(math.cos(a - pha)) ** 1.6)
                r = bk(y) + 0.045 * (1 - u) * (1 - t / 12) + 0.018
                v.append((r * math.sin(a), y, r * math.cos(a)))
                g = 0.5 + 0.5 * math.sin(a * 24)
                d = [duoi[x] * (1 - min(1, u * 2.2)) + than[x] * min(1, u * 2.2) for x in range(3)]
                w = max(0, u - 0.55) / 0.45
                c.append([(d[x] * (1 - w) + dau[x] * w) * (0.86 + 0.14 * g) for x in range(3)] + [1])
        for i in range(k):
            for j in range(n):
                q = i * (n + 1) + j
                f.append((q, q + 1, q + n + 2, q + n + 1))
        me = bpy.data.meshes.new("be")
        me.from_pydata(v, [], f)
        at = me.color_attributes.new("mau", "FLOAT_COLOR", "POINT")
        at.data.foreach_set("color", np.array(c, np.float32).ravel())
        o = them(me, m, goc)
        s = o.modifiers.new("day", "SOLIDIFY")
        s.thickness = 0.014


def mang_chua():
    nen_cau("#fff3c4", "#d98f35", "#f7cf7c")
    g = euler((22, 0, 0))
    chom_cau(chat("nuoc mang", "#f6dc8c", 0.1, 1, phat=0.2), chat("than nuoc", "#dba646", 0.25, phat=0.3), -0.42, g, song=0.006)
    e = Matrix.Translation((0, -0.66, 0.2)) @ euler((4, 0, -6))
    bup_mang(e)
    lat, trong = chat("lat", "#fff6d0", 0.4, 0.4, 0.1), chat("trong", "#eed98a", 0.5)
    for x, y, z, a in ((-0.52, -0.5, 0.62, 25), (0.55, -0.48, 0.6, -25), (0.1, -0.68, 0.68, 5)):
        gm = Matrix.Translation((x, y, z)) @ euler((-20, 0, a))
        non(lat, (0, 0, -0.035), (0, 0, 0.035), 0.19, 0.19, goc=gm)
        for r in (0.05, 0.11):
            me = bm_luoi("vong", lambda b: bmesh.ops.create_circle(b, cap_ends=False, segments=40, radius=r))
            bm = bmesh.new()
            bm.from_mesh(me)
            ca_ = bmesh.ops.extrude_edge_only(bm, edges=bm.edges[:])
            bmesh.ops.scale(bm, vec=((r + 0.022) / r,) * 2 + (1,), verts=[v for v in ca_["geom"] if isinstance(v, bmesh.types.BMVert)])
            bm.to_mesh(me)
            bm.free()
            them(me, trong, gm @ Matrix.Translation((0, 0, 0.038)))
    ot = chat("ot", "#e5322d", 0.2, 0.9)
    for x, y, a in ((-0.6, 0.2, 35), (0.62, 0.18, -30)):
        q = [(x + 0.07 * math.sin(t * 2.6) * (1 if x < 0 else -1), y - 0.2 + 0.38 * t, 0.55) for t in np.linspace(0, 1, 13)]
        bk = [0.012 + 0.056 * t ** 0.7 for t in np.linspace(0, 1, 13)]
        for k in range(12):
            non(ot, q[k], q[k + 1], bk[k], bk[k + 1], 20)
            cau(ot, q[k + 1], bk[k + 1], chia=20)
        non(chat("cuong ot", "#3f9a3f", 0.5), (x + 0.035 * (1 if x < 0 else -1), y + 0.2, 0.55), (x, y + 0.33, 0.55), 0.03, 0.02, 10)
    kinh("#a5702a", 0.9, 0.34)


def thanh_long():
    nen_cau("#ff9a6b", "#ffe1a8", "#ffc59a")
    g = euler((24, 0, 0))
    cau(chat("mat troi", "#fff3b0", 0.5, phat=1.2), (0.38, 0.36, -0.55), 0.2)
    dat = chat("doi", "#ffffff", 0.7, thuoc_tinh="mau")
    nui(g, (-0.5, -0.12, -0.45), 0.62, 0.52, dat, 4)
    nui(g, (0.12, -0.12, -0.62), 0.46, 0.5, dat, 9)
    nui(g, (0.66, -0.12, -0.35), 0.4, 0.4, dat, 12)
    chom_cau(chat("ho", "#35c4bd", 0.08, 1, phat=0.2), chat("long ho", "#0f7f8c", 0.25, phat=0.3), -0.12, g, song=0.008)
    # Cáp treo lướt qua sườn đồi.
    day = chat("day cap", "#4a4a55", 0.5)
    p = [(-0.86, 0.5, 0.25), (-0.3, 0.36, 0.42), (0.3, 0.3, 0.45), (0.9, 0.36, 0.2)]
    for a, b in zip(p, p[1:]):
        non(day, a, b, 0.012, 0.012, 8)
    for (x, y, z), c in ((p[1], "#e8413c"), (p[2], "#ffc22e")):
        m = chat("cabin", c, 0.85)
        non(day, (x, y, z), (x, y - 0.1, z), 0.01, 0.01, 8)
        hop(m, (x, y - 0.2, z), (0.25, 0.2, 0.16), vat=0.045)
        hop(chat("kinh cabin", "#bfe6f5", 0.9), (x, y - 0.18, z + 0.078), (0.17, 0.09, 0.02), vat=0.008)
    # Sen trên mặt hồ.
    lasen, canh_sen = chat("la sen", "#3fae55", 0.4, 0.4), chat("sen", "#ff8fb8", 0.35, 0.3, 0.1)
    for x, z, r in ((-0.42, 0.5, 0.17), (0.06, 0.66, 0.15), (0.48, 0.45, 0.17), (-0.1, 0.3, 0.12)):
        cau(lasen, (x, -0.1, z), r, (1, 0.08, 1), goc=g, chia=28)
    for x, z, k in ((-0.38, 0.5, 1), (0.48, 0.44, 0.85)):
        for lop, n, a in ((0, 8, 62), (1, 6, 28)):
            for i in range(n):
                la(canh_sen, g @ Matrix.Translation((x, -0.085, z)) @ Matrix.Rotation(i * 2 * math.pi / n + lop, 4, "Y") @ euler((a, 0, 0)), 0.2 * k, 0.062 * k, -0.25, 0.012, 8)
        cau(chat("nhuy", "#ffd84a", 0.4), (x, -0.05, z), 0.045 * k, goc=g, chia=14)
    kinh("#0d6d78", 0.95, 0.3)


def thuy_liem():
    nen_cau("#8fe0ff", "#d8f8ff", "#b6eeff")
    g = euler((26, 0, 0))
    da = chat("vach", "#ffffff", 0.75, thuoc_tinh="mau")
    nui(g, (-0.5, -0.2, -0.4), 0.85, 0.5, da, 21)
    nui(g, (0.02, -0.2, -0.62), 0.72, 0.5, da, 22)
    # Thác nước đổ từ khe núi.
    thac = chat("thac", "#f2fdff", 0.2, 0.6, phat=0.5)
    xanh_thac = chat("thac xanh", "#a9dcf7", 0.2, 0.6, phat=0.3)
    for i, (x, w) in enumerate(((-0.26, 0.045), (-0.19, 0.055), (-0.115, 0.05), (-0.05, 0.035))):
        non(thac if i % 2 else xanh_thac, (x, 0.34 - 0.03 * (i % 2), -0.28), (x + 0.01, -0.2, -0.02), w, w * 1.25, 14, g)
    for x, r in ((-0.32, 0.07), (-0.2, 0.1), (-0.07, 0.085), (0.02, 0.06)):
        cau(thac, (x, -0.18, 0.02), r, (1.2, 0.5, 0.8), goc=g, chia=18)
    chom_cau(chat("ho", "#2a9df0", 0.06, 1, phat=0.15), chat("long ho", "#1456b8", 0.25, phat=0.3), -0.2, g, song=0.008)
    dao = chat("dao", "#6cbf4f", 0.7)
    cau(dao, (0.44, -0.2, -0.08), 0.36, (1, 0.16, 0.8), goc=g)
    choi(g, (0.42, -0.14, -0.05), 0.56)
    thot_not(g, (0.72, -0.16, -0.12), 0.95)
    xanh = chat("tan cay", "#2f9a48", 0.6, 0.2)
    cay(g, (0.14, -0.16, 0.0), 0.8, xanh)
    cam, trang = chat("koi", "#ff6a2a", 0.25, 0.8), chat("koi trang", "#ffffff", 0.3, 0.7)
    ca(g, (-0.34, -0.15, 0.46), 0.17, 20, cam, trang)
    ca(g, (0.16, -0.15, 0.62), 0.16, 195, trang, cam)
    ca(g, (0.5, -0.15, 0.42), 0.12, 150, cam, trang)
    kinh("#124a9c", 0.95, 0.28)


def dinh_nui():
    nen_cau("#2f86e0", "#cdefff", "#7cc4fa")
    g = euler((16, 0, 0))
    cau(chat("mat troi", "#ffe36a", 0.5, phat=1.3), (0.48, 0.46, -0.6), 0.17)
    for i in range(12):
        a = i * math.pi / 6
        non(chat("tia", "#ffd94a", 0.5, phat=1.2), (0.48 + 0.21 * math.cos(a), 0.46 + 0.21 * math.sin(a), -0.6), (0.48 + 0.31 * math.cos(a), 0.46 + 0.31 * math.sin(a), -0.6), 0.03, 0.002, 8)
    da = chat("nui", "#ffffff", 0.7, thuoc_tinh="mau")
    nui(g, (-0.52, -0.5, -0.3), 0.82, 0.55, da, 31)
    nui(g, (0.56, -0.5, -0.25), 0.72, 0.5, da, 32)
    nui(g, (0.0, -0.5, -0.1), 1.2, 0.68, da, 33)
    chom_cau(chat("dong", "#8fd45c", 0.7), chat("dat", "#5da63f", 0.7), -0.48, g)
    choi(g, (0.0, -0.45, 0.68), 0.42)
    thot_not(g, (-0.27, -0.47, 0.66), 0.72)
    thot_not(g, (0.3, -0.47, 0.6), 0.85)
    xanh, non_ = chat("tan", "#2b8f45", 0.6, 0.2), chat("tan non", "#63b845", 0.6, 0.2)
    for i, (x, z, k) in enumerate(((-0.56, 0.5, 1.0), (-0.38, 0.66, 0.8), (-0.72, 0.28, 0.9), (0.42, 0.64, 0.85), (0.6, 0.46, 1.0), (0.74, 0.22, 0.9), (-0.16, 0.84, 0.45), (0.2, 0.84, 0.45))):
        cay(g, (x, -0.48, z), k, (xanh, non_)[i % 2])
    bong = chat("may", "#ffffff", 0.9, phat=0.35)
    may(Matrix(), (-0.38, 0.1, 0.62), 0.17, bong)
    may(Matrix(), (0.42, -0.02, 0.62), 0.15, bong)
    may(Matrix(), (-0.5, 0.56, 0.2), 0.12, bong)
    kinh("#1d5fb0", 0.95, 0.26)


def van_nang():
    """Giọt nước suối bảy sắc: hợp với mọi vật."""
    sac = [mau(c) for c in ("#ff5f6d", "#ffb13d", "#ffe94f", "#5fe07a", "#43c8ff", "#8b7bff", "#ff6fd0")]

    def f(p):
        t = (np.arctan2(p[:, 1], p[:, 0]) / (2 * math.pi) + 0.35 * np.hypot(p[:, 0], p[:, 1])) % 1 * 7
        i = t.astype(int) % 7
        a = np.array([s[:3] for s in sac])
        u = em(t - np.floor(t))[:, None]
        return np.full(len(p), 0.985), a[i] * (1 - u) + a[(i + 1) % 7] * u
    cau_nhap_nho(chat("cau vong", "#ffffff", 0.18, 1, phat=0.15, thuoc_tinh="mau"), f)
    # Ngôi sao trắng nổi giữa mặt trước.
    v = [(0, 0, 1.3)] + [((0.62 if i % 2 == 0 else 0.3) * math.sin(i * math.pi / 5), (0.62 if i % 2 == 0 else 0.3) * math.cos(i * math.pi / 5), 0.98) for i in range(10)]
    me = bpy.data.meshes.new("sao")
    me.from_pydata(v, [], [(0, 1 + (i + 1) % 10, 1 + i) for i in range(10)])
    o = them(me, chat("sao", "#fff8e4", 0.8), muot=False)
    s = o.modifiers.new("day", "SOLIDIFY")
    s.thickness = 0.14
    b = o.modifiers.new("vat", "BEVEL")
    b.width = 0.03
    b.segments = 3


DS = [giot_suong, trai_tram, trai_dau, mang_cau, lua, ca_na, mang_chua, thanh_long, thuy_liem, dinh_nui, van_nang]
for i in CHON:
    canh(bong=i not in (1, 2, 3, 10))  # quả nguyên khối: bỏ đốm sáng giữa, vì ảnh xoay theo vật
    DS[i]()
    bpy.context.scene.render.filepath = f"{RA}/{i:02d}.png"
    bpy.ops.render.render(write_still=True)
    print("XONG", i, DS[i].__name__, flush=True)
