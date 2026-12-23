class_name RoiBac
extends RefCounted
# ĐỒ RƠI BỐN BẬC. Linh khí và linh thạch đều có Phàm, Linh, Tiên, Thần; mỗi bậc một dáng riêng, quái càng hiếm rơi món càng quý.
#   linh khí   tròn mềm, lơ lửng:   giọt, đôi giọt xoắn, nụ sen, sen nở ôm ngọc
#   linh thạch có cạnh, nằm đất:    mảnh, trụ, cụm xòe, tinh thể lớn treo lơ lửng
# Số ở so/thong-so.json, mục do_roi.bon_bac. Quái mới chỉ cần khai "hang" (thuong, dac-biet, tinh-anh, hoa-than, boss) và "linh_khi"; con nào chết thì van.gd gọi roi_theo_bac(q).
# Tiên và Thần chỉ rơi từ quái hiếm: bãi đông thì món Phàm gộp thành Linh chứ không bao giờ gộp lên cao hơn, nên thấy tím, thấy vàng là biết có chuyện.
const BAC := ["pham", "linh", "tien", "than"]
const LOAI := {"linh-khi": 0, "linh-thach": 1}
const MAU_BAC := ["a2a8bc", "6ca4f4", "c084fc", "f0b84c"]
const GIUA := [[7.0, 8.0, 12.0, 18.0], [6.0, 11.0, 13.0, 21.0]]      # giữa món cách điểm chân bao nhiêu px
static var tam_: Array = []           # tám tấm hình, tra một lần
static var than_ds: Array = []        # món Thần trong khung: vẽ trên bầy quái
static func so() -> Dictionary: return SL.cg.do_roi.bon_bac
static func bac(o: Dictionary) -> int: return o.get("bac", 0)
static func gia_tri(loai: String, b: int) -> float: return float(so().gia_tri[loai][b])

# ---------- LUẬT RƠI ----------
static func tha(v: Van, loai: String, x: float, y: float, gt: float, b: int, tre := 0.0) -> void:   # thả một món đúng bậc
	if b < 2: v.roi(loai, x, y, gt, tre); return
	var n := v.nhat.size(); v.roi(loai, x, y, gt, tre, true)
	if v.nhat.size() == n: return
	var o: Dictionary = v.nhat[-1]; o["bac"] = b
	if b == 3: o.cao = 70.0; o.dx *= 0.6; o.dy *= 0.6; o.erase("nay")   # món Thần không văng: hiện ra trên cao rồi hạ xuống
static func chia(loai: String, tong: float, cao: int) -> Array:   # chia tổng thành ít món nhất, không vượt bậc cho phép; phần lẻ dồn vào món cuối
	var ra := []; var con := tong
	for b in range(cao, -1, -1):
		var g := gia_tri(loai, b)
		while con >= g - 0.01:
			if con < g * 1.35: ra.append([b, con]); return ra
			ra.append([b, g]); con -= g
	if con > 0.01:
		if ra.is_empty(): ra.append([0, con])
		else: ra[-1][1] += con
	return ra
static func hang(q: Quai) -> String: return QuaiMoi.bac(q)
static func roi(v: Van, q: Quai, khi: float) -> void:   # khi: linh khí con này cho, đã nhân mọi thứ
	var H: Dictionary = so().quai; var h: Dictionary = H.get(hang(q), H.thuong); var phun: float = 1.2 if q.bac == "boss" else 0.12; var tr := 0.0
	if khi > 0:
		if q.bac == "": v.roi("linh-khi", q.x, q.y, khi)
		else:
			var ds := chia("linh-khi", khi, int(h.khi_cao)); for m in ds: tha(v, "linh-khi", q.x, q.y, m[1], m[0], tr); tr += phun / ds.size()
	var co_ruong: bool = q.ma != "kiep-linh" and not q.dau.has("bao-thu") and (h.get("ruong", 0) is bool and h.ruong or v.R.randf() < float(h.get("ruong", 0)))   # trùm, Hóa Thần: luôn có. Tinh anh: ba con một rương, không thì ván cứ dừng mãi để chọn thẻ
	var ds2 := []   # linh thạch: danh sách [bậc, số món, tỉ lệ]
	if q.bac == "" and v.R.randf() < v.S.kinh_te.linh_thach.ty_le_roi * _he_thuong(v): ds2.append(0)
	for m in (h.thach if co_ruong or not h.has("thach_thay") else h.thach_thay): for i in int(m[1]): if v.R.randf() < float(m[2]): ds2.append(int(m[0]))   # thach_thay: phần thưởng khi không có rương
	for i in ds2.size(): tha(v, "linh-thach", q.x, q.y, gia_tri("linh-thach", ds2[i]), ds2[i], i * phun / ds2.size())
	if co_ruong:
		v.roi("ruong-bau", q.x, q.y, 1)
		if q.bac == "tinh-anh": v.ev("co-ruong", {"q": q})
static var he_ := {}
static func _he_thuong(v: Van) -> float:   # đã có quái đặc biệt, Hóa Thần thì quái thường nhường bớt phần tiền, cả ván vẫn chừng ấy
	if he_.is_empty():
		var co := false
		for k in v.S.quai: if v.S.quai[k].get("bac", v.S.quai[k].hang) in ["dac-biet", "hoa-than"]: co = true
		he_[0] = float(so().thuong_nhan_co_quai_moi if co else so().thuong_nhan)
	return he_[0]
static func tuon(v: Van, q: Quai, b := 0) -> void: tha(v, "linh-thach", q.x, q.y, gia_tri("linh-thach", b), b)   # con chạy trốn làm rơi tiền theo từng nhát trúng

# ---------- GỘP: bãi đông thì các món Phàm gần nhau trôi vào một chỗ thành món Linh ----------
static func gop(v: Van) -> void:   # van.gd gọi mỗi phần tư giây
	var G: Dictionary = so().gop; var dem := 0
	for o in v.nhat: if o.tt == 2 and not o.goi and LOAI.has(o.loai) and bac(o) == 0: dem += 1
	if dem < int(G.tu): return
	var o_ := {}; var c: float = G.o * (1.0 + 0.8 * clampf((dem - G.tu) / 100.0, 0.0, 1.0)); var gan: float = pow(v.cs.tam_nhat * 1.5 + 40.0, 2)
	for o in v.nhat:
		if o.tt != 2 or o.goi or not LOAI.has(o.loai) or bac(o) != 0 or v.t - o.luc < 1.5: continue
		if (o.x - v.x) * (o.x - v.x) + (o.y - v.y) * (o.y - v.y) < gan: continue   # ngay cạnh người thì để yên cho nhặt
		var k := Vector3i(int(floor(o.x / c)), int(floor(o.y / c)), LOAI[o.loai])
		if o_.has(k): o_[k].append(o)
		else: o_[k] = [o]
	var lam := 0
	for k in o_:
		var ds: Array = o_[k]; if ds.size() < 3: continue
		var can := gia_tri(ds[0].loai, 1); var tong := 0.0; var n := 0
		for o in ds: tong += o.gt; n += 1; if tong >= can: break
		if tong < can: continue
		var cx := 0.0; var cy := 0.0
		for i in n: cx += ds[i].x / n; cy += ds[i].y / n
		var ma: int = v.gop_so; v.gop_so += 1
		for i in n: var o: Dictionary = ds[i]; o.tt = 5; o.t = 0.0; o["gx"] = o.x; o["gy"] = o.y; o["hx"] = cx; o["hy"] = cy; o["gop"] = ma; o["chu"] = i == 0; o["tong"] = tong
		lam += 1; if lam >= int(G.moi_lan): return
static func troi(v: Van, o: Dictionary) -> bool:   # một món đang trôi vào chỗ gộp; trả true nếu nó đã nhập vào món khác
	var u: float = minf(1.0, o.t / 0.32); var e := u * u * (3.0 - 2.0 * u); var dx: float = o.hx - o.gx; var dy: float = o.hy - o.gy; var cong := sin(u * PI) * 0.35
	o.x = o.gx + dx * e - dy * cong; o.y = o.gy + dy * e + dx * cong
	if u < 1.0: return false
	if not o.chu: return true
	o.tt = 2; o.t = 0.0; o.gt = o.tong; o["bac"] = 1; o.luc = v.t; v.ev("gop-do", {"x": o.x, "y": o.y, "loai": o.loai})
	if o.loai == "linh-khi": v.dh.cham_dat(o)   # đất gợn một vòng
	else: o.tt = 1; o["nay"] = 1   # nảy nhẹ một cái
	return false

# ---------- NHÌN ----------
static func hinh(l: int, b: int) -> Hinh.Tam:
	if tam_.is_empty():
		for i in 2: for j in 4: tam_.append(Hinh.lay("roi_%s-%s_8-khung" % [LOAI.keys()[i], BAC[j]]))
	return tam_[l * 4 + b]
static func ve(ci: CanvasItem, tg, o: Dictionary, x: float, y: float, m: Color) -> void:
	var t := hinh(LOAI[o.loai], bac(o)); Hinh.ve(ci, t, int((tg.tg + o.k * 7.0) * t.fps) % 8, 0, x, y, m)
static func quang(ci: CanvasItem, tg, o: Dictionary, x: float, y: float, nen := 0.0) -> void:   # hào quang thở nhẹ sau món Tiên và Thần
	var b := bac(o); var h := Hinh.lay("roi_quang-tien" if b == 2 else "roi_quang-than"); var s: float = 0.5 + 0.5 * sin(tg.tg * 3.0 + o.k * TAU)
	Hinh.ve(ci, h, int((tg.tg + o.k) * h.fps) % 8, 0, x, y - GIUA[LOAI[o.loai]][b], Color(1, 1, 3, nen + (0.42 + 0.20 * s if b == 2 else 0.50 + 0.20 * s)))
static func ve_dat(ci: CanvasItem, tg, ds: Array, tan_: bool) -> void:   # đồ nằm đất, xếp theo bậc: món quý nằm trên, mỗi tấm hình một lượt vẽ
	var lop := [[], [], [], [], [], [], [], []]
	for i in range(0, ds.size(), 3):
		var o: Dictionary = ds[i]; var l: int = LOAI.get(o.loai, -1)
		if l < 0: tg._do_roi(ci, o, ds[i + 1], ds[i + 2], Color.WHITE)
		else: lop[bac(o) * 2 + l].append(i)
	for j in 8:
		var l := j & 1; var b := j >> 1; if lop[j].is_empty(): continue
		var t := hinh(l, b); var f: float = t.fps
		if b == 2: for i in lop[j]: quang(ci, tg, ds[i], ds[i + 1], ds[i + 2] - round(ds[i].z))
		for i in lop[j]:
			var o: Dictionary = ds[i]; var m := MvVe.mo_do(tg, o) if tan_ and b < 2 else Color.WHITE
			if o.tt == 2 and o.t < 0.0: m = Color.WHITE
			if o.tt < 2 and l == 1 and DoHut.moi(o.loai): DoHut.ve_roi(ci, tg, o, ds[i + 1], ds[i + 2], m); continue
			Hinh.ve(ci, t, int((tg.tg + o.k * 7.0) * f) % 8, 0, ds[i + 1], ds[i + 2] - round(o.z) - (round(1.5 * sin(tg.tg * 2.6 + o.k * 9.0)) if b == 2 and l == 0 else 0.0), m)
static func ve_vong(ci: CanvasItem, tg) -> void:   # vòng sáng dưới đất của món Thần
	var t := Hinh.lay("vong-than_mua-linh-thach_8-khung")
	for o in than_ds: if o.tt > 0: Hinh.ve(ci, t, t.khung(tg.tg), 0, round(o.x), round(o.y * tg.D), Color(1, 1, 3, 0.85))
static func ve_than(ci: CanvasItem, tg) -> void:   # món Thần: trên bầy quái, có cột sáng đứng chờ
	for o in than_ds:
		var x: float = tg.mx(o); var y: float = tg.my(o); var z: float = o.z
		if o.tt == 0:
			if o.t < 0: continue
			var k: float = minf(1.0, o.t / float(tg.CG.do_roi.bay_trong)); z = 130.0 * (1 - k * k); ci.draw_rect(Rect2(x - 1, y - z - 96, 2, 52), Color(1.0, 0.86, 0.45 + 2.0, 0.35 + 0.5 * k))
		elif o.tt == 2: z += 2.0 + round(2.0 * sin(tg.tg * 2.4 + o.k * 9.0)); DoQuy._cot(ci, tg, "mua-linh-thach", x, y, tg.v.t - o.luc, 2.0)
		quang(ci, tg, o, x, y - round(z), 2.0); ve(ci, tg, o, x, y - round(z), TheGioi.CM)
static func no(tg, x: float, y: float) -> void:   # món Thần chạm đất: cột vụt lên, đất dội một nhịp, tàn vàng bay chậm
	tg.them("do-quy-bat", x, y, 0.6, {"ma": "mua-linh-thach"}); tg.rung("don_nang_cham_dat", 0.7); tg.ban_hat(18, x, y, 6, [30, 130], [0.5, 1.1], ["fff8cc", "ffd85c", "e09c2c"], 160, INF, PI, 120)
static func an(tg, e: Dictionary) -> void:   # món Tiên, Thần chìm vào châu: con số nảy lên, tàn sáng tỏa ra
	var p: Vector2 = tg.v.dh.tam; var o := SoDam.So.new(); o.id = -9; o.x = tg.v.x + p.x; o.y = tg.v.y; o.z = -p.y + 14.0; o.ben = -1.0; o.dat(e.gt); o.lon = true; o.mau = tg.so_dam.mau_i.get("kiem" if e.loai == "linh-khi" else "cam", 0); o.bac = 2 if e.bac == 2 else 3; tg.so_dam.ds.append(o)
	var m: Array = [["effffa", "7cf0dc", "c49cfc"], ["fff0ac", "f0b84c", "c49cfc"]][LOAI[e.loai]] if e.bac == 2 else [["ffffff", "7cf0dc", "ffd85c"], ["fffce4", "ffd85c", "e09c2c"]][LOAI[e.loai]]
	tg.ban_hat(8 if e.bac == 2 else 26, tg.v.x + p.x, tg.v.y, -p.y, [30, 90] if e.bac == 2 else [50, 170], [0.25, 0.55] if e.bac == 2 else [0.4, 0.9], m, 40, INF, PI, 60)
	if e.bac == 3: tg.rung("don_nang_cham_dat", 0.6)

# ---------- MÉP MÀN: món Thần nằm ngoài khung ----------
static func ve_mep(gd, v: Van) -> void:
	var gan := [null, null]; var xa := [1e18, 1e18]
	for o in v.nhat:
		if o.tt > 2 or bac(o) < 3: continue
		var l: int = LOAI[o.loai]; var d: float = (o.x - v.x) * (o.x - v.x) + (o.y - v.y) * (o.y - v.y)
		if d < xa[l]: xa[l] = d; gan[l] = o
	var W: float = gd.W; var H: float = gd.H; var tren := 78.0 if W < H else 56.0
	for l in 2:
		if gan[l] == null: continue
		var o: Dictionary = gan[l]; var p: Vector2 = (Vector2(o.x, o.y * v.S.don_vi.he_so_doc) - gd.C.tg.goc_v) * gd.C.s / gd.C.u
		if Rect2(6, 26, W - 12, H - 20).has_point(p): continue
		var g := Vector2(W / 2, H / 2); var m := p - g; var e := g + m * minf((W / 2 - 24) / maxf(1, absf(m.x)), (H / 2 - 28) / maxf(1, absf(m.y))); e.y = maxf(e.y, tren) + l * 0.0
		if W < H:
			if e.x < W * 0.5: e.y = minf(e.y, H - 140)
		elif absf(e.x - W / 2) < W * 0.27: e.y = minf(e.y, H - 74)
		if gd.cham and e.x > W - 76: e.y = minf(e.y, H - 190)
		if l == 1 and gan[0] != null and xa[0] < 1e17 and Vector2(gan[0].x - o.x, gan[0].y - o.y).length() < 300: e += Vector2(0, 26) if absf(m.x) * H > absf(m.y) * W else Vector2(26, 0)   # hai món cùng một chỗ thì hai huy hiệu đứng cạnh nhau
		var n := (p - e).normalized(); var q := (e + n * (16 + roundf(1.5 * sin(v.t * 7.0)))).round()
		gd.hinh("roi-bac_mep", round(e.x) - 12, round(e.y) - 12, l); gd.hinh("mui-ten-quy_mua-linh-thach_8-huong", q.x - 6, q.y - 6, Van.huong_tu(n.x, n.y))

# ---------- TRANG "ĐỒ RƠI" trong Cách chơi ----------
static func hang_nut(g, bw: float, yn: float, nh: float) -> void:   # hàng nút cuối trang Cách chơi
	var ds := [["cc-hang", SL.chu("huong-dan.thien-kiep.tieu-de")]]
	if CotLoi.SO.bat.than or CotLoi.SO.bat.phan: ds.append(["cc-ba", CachChoiBa.chu("cc-ba")])
	ds.append(["cc-do", SL.chu("do-roi.tieu-de")]); ds.append(["quay-lai", SL.chu("menu.quay-lai")])
	var n := ds.size(); var nw := clampf((bw - 32 - (n - 1) * 6) / n, 50, 170); var x: float = g.W / 2 - (nw * n + 6 * (n - 1)) / 2
	for i in n: g.nut(ds[i][0], Rect2(round(x + i * (nw + 6)), yn, nw, nh), ds[i][1], i == n - 1)
static func trang(cc: CachChoi) -> void:   # hai hàng tám món: hình, bậc, giá trị; dưới cùng ai rơi món nào
	var g: GiaoDien = cc.g; cc.an(); cc.o[0].visible = true; cc.o[0].size = Vector2.ZERO
	var W := g.W; var H := g.H; var doc := W < 600; var thap := not doc and H < 440
	var bw := minf(388, W - 8) if doc else minf(720, W - 8); var bh := minf(600, H - 16) if doc else (H - 18 if thap else minf(430, H - 20))
	var x: float = round(W / 2 - bw / 2); var y: float = round(H / 2 - bh / 2 + 6); var nh := 40.0 if g.cham else 30.0; var yn: float = y + bh - nh - 13
	g.manh9("khung-bang_9-manh", Rect2(x, y, bw, bh), 24, 24); g.tieu_de(SL.chu("do-roi.tieu-de"), y - 13)
	var cw: float = floor((bw - 44) / 4); var ai := 4 * 20 if not thap else 22; var rh: float = clampf(floor((yn - 14 - ai - (y + 32)) / 2), 74, 178); var k := 2.0 if rh >= 118 else 1.0
	for l in 2:
		var y0: float = y + 30 + l * rh; g.chu(SL.chu("do-roi.%s" % LOAI.keys()[l]), x + 24, y0 + 14, 20 if not thap else 14, GiaoDien.VANG)
		for b in 4:
			var cx: float = round(x + 22 + (b + 0.5) * cw); var t: Hinh.Tam = Hinh.lay("roi-bac_o"); var ca := 52.0 * k; var yc: float = y0 + rh - 30
			if t: g.draw_texture_rect_region(t.tex, Rect2(cx - ca / 2, yc - 46 * k - 2, ca, ca), Rect2((l * 4 + b) * 52, 0, 52, 52))
			var gt: Array = so().gia_tri[LOAI.keys()[l]]; var s := SL.chu("do-roi.bac.%s" % BAC[b]); var so_ := "+%d" % int(gt[b]); var r1: float = g.rong_chu(s + " ", 14)
			var r: float = r1 + g.rong_chu(so_, 14); g.chu(s, cx - r / 2, yc + 14, 14, MAU_BAC[b]); g.chu(so_, cx - r / 2 + r1, yc + 14, 14, GiaoDien.SANG)
	var yy: float = yn - 14 - ai + 14
	if thap: g.chu(SL.chu("do-roi.gop"), W / 2, yy + 4, 14, GiaoDien.PHU, "c"); return hang_cuoi(g, bw, yn, nh)
	for i in 4: g.chu(SL.chu("do-roi.ai.%d" % (i + 1)), W / 2, yy + i * 19, 14, GiaoDien.CHINH if i < 3 else GiaoDien.PHU, "c")
	hang_cuoi(g, bw, yn, nh)
static func hang_cuoi(g, bw: float, yn: float, nh: float) -> void:
	var nw := clampf((bw - 60) / 2, 60, 200); g.nut("cc-do", Rect2(g.W / 2 - nw - 5, yn, nw, nh), SL.chu("menu.cach-choi")); g.nut("quay-lai", Rect2(g.W / 2 + 5, yn, nw, nh), SL.chu("menu.quay-lai"), true)
