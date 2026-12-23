#!/usr/bin/env python3
"""Mở và đóng hình trong trận (hinh/*.px) để sửa bằng phần mềm vẽ thường. Cần Python 3, Pillow và numpy.

  python3 cong-cu/hinh.py mo [tên ...]      hinh/<tên>.px      -> hinh-mo/<tên>.png, màu thật
  python3 cong-cu/hinh.py dong [tên ...]    hinh-mo/<tên>.png  -> hinh/<tên>.px

Không ghi tên thì làm hết. Tệp .px gồm ba số nguyên 4 byte (rộng, cao, số byte), rồi tới dữ liệu nén zlib, mỗi pixel 1 byte là số thứ tự màu:
0 trong suốt, 255 trắng, còn lại tra ở hinh/bang-mau.png. Cột pixel cuối của tấm ghi hàng màu nào trong bảng, nên chương trình giữ nguyên cột đó.
Màu không có trong hàng được đổi sang màu gần nhất. Giữ nguyên cỡ tấm, vì chỗ cắt từng khung nằm ở so/hinh.json và so/khung.bin."""
import glob, os, struct, sys, zlib
import numpy as np
from PIL import Image
G = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); H = f"{G}/hinh"; M = f"{G}/hinh-mo"
def doc(ten):
    b = open(f"{H}/{ten}.px", "rb").read(); w, h, n = struct.unpack("<III", b[:12])
    return np.frombuffer(zlib.decompress(b[12:]), np.uint8).reshape(h, w)
def bang(ten, a):   # bảng 256 màu cho từng hàng pixel của tấm
    if ten == "ga-nen": return np.repeat(np.asarray(Image.open(f"{H}/ga-nen_mau.png").convert("RGBA"))[:1], a.shape[0], 0)
    b = np.asarray(Image.open(f"{H}/bang-mau.png").convert("RGBA")).copy(); b[..., 3] = 255; b[:, 0] = 0; b[:, 255] = 255
    return b[np.minimum(a[:, -1], b.shape[0] - 1)]
def mau(a, b): return b[np.arange(a.shape[0])[:, None], a]
def mo(ten):
    a = doc(ten); m = mau(a, bang(ten, a)).copy()
    if ten != "ga-nen": m[:, -1] = 0
    os.makedirs(M, exist_ok=True); Image.fromarray(m, "RGBA").save(f"{M}/{ten}.png")
def dong(ten):
    a = doc(ten); b = bang(ten, a); cu = mau(a, b).copy(); m = np.asarray(Image.open(f"{M}/{ten}.png").convert("RGBA"))
    if m.shape != cu.shape: sys.exit(f"{ten}: cỡ tấm phải giữ nguyên {a.shape[1]} x {a.shape[0]}")
    if ten != "ga-nen": cu[:, -1] = 0
    trong = (m[..., 3] < 128) & (cu[..., 3] < 128); khac = ~trong & (m != cu).any(-1); r = a.copy()
    for y in np.flatnonzero(khac.any(1)):
        x = np.flatnonzero(khac[y]); d = ((m[y, x, None, :3].astype(int) - b[y, None, :, :3].astype(int)) ** 2).sum(-1)
        if ten != "ga-nen": d[:, 0] = 1 << 30
        r[y, x] = np.where(m[y, x, 3] < 128, 0, d.argmin(1))
    if ten != "ga-nen": r[:, -1] = a[:, -1]
    if (r == a).all(): return
    open(f"{H}/{ten}.px", "wb").write(struct.pack("<III", a.shape[1], a.shape[0], a.size) + zlib.compress(r.tobytes(), 9)); print("đã đóng", ten, int((r != a).sum()), "pixel đổi")
if __name__ == "__main__":
    viec = {"mo": mo, "dong": dong}.get(sys.argv[1] if len(sys.argv) > 1 else "")
    if not viec: sys.exit(__doc__)
    ds = sys.argv[2:] or sorted(os.path.basename(f)[:-len(duoi)] for duoi in [".px" if viec is mo else ".png"] for f in glob.glob((H if viec is mo else M) + "/*" + duoi))
    for t in ds: viec(t)
    print(len(ds), "tấm")
