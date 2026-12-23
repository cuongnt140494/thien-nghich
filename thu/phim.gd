extends Node
# QUAY PHIM một cảnh theo bước cố định (không phụ thuộc máy nhanh chậm): res://thu/phim.tscn -- canh=tien-hoa dang=kiem-ha giay=3 fps=30 ra=/tmp/p
# canh: tien-hoa | tran (đánh bình thường với bao=dạng cuối, dạng cuối) | nhip (một cú lớn của dang)
var o := {"canh": "tien-hoa", "dang": "kiem-ha", "giay": 3.0, "fps": 30, "ra": "/tmp/p", "hat": 3, "t": 300, "cg": 3, "bao": "", "cham": 0, "quai": 90, "giam": 0, "bo": 0.0, "tua": 1.5, "phap": "", "do": 0}
var c: Node
var da_: Dictionary = {}
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var p := a.split("="); if p.size() == 2: o[p[0]] = float(p[1]) if p[1].is_valid_float() else p[1]
	seed(5)
	c = load("res://ma/chinh.tscn").instantiate(); add_child(c)
	await get_tree().process_frame
	while not Hinh.hang_doi.is_empty() or not Hinh.da_xep: await get_tree().process_frame
	if int(o.cham): c.cham = true; c.dat_co()
	c.set_process(false); c.dat.goi = false; c.dat.fps = false; c.set("chi_thu", true)
	c.dat.giam = int(o.giam) > 0
	c.vao_van(1, int(o.hat)); c.may = load("res://thu/nao.gd").new("kha", int(o.hat)); c.muc_i = 0; c.dat_muc()
	var v: Van = c.v; c.gd.huong = -1.0; c.gd.tin.clear()
	v.canh_gioi = int(o.cg); v.cap = 25; v.t = float(o.t); v.hen_q = 99; v.can_khi = 1e9; if not o.has("thu"): v.mv.tuy["thu"] = []   # phim xem chiêu thì không có thử thách chen vào
	v.bao.clear()
	var ds: Array = str(o.bao).split(",", false) if str(o.bao) != "" else [o.dang]
	for d: String in ds:
		if v.S.phap_bao.has(d): v.them_bao(d); v.bao[-1].cap = 4; continue   # món gốc chưa thức tỉnh
		v.them_bao(v.S.dang_cuoi[d].phap_bao); v.bao[-1].cap = 6
		if o.canh != "tien-hoa": v.bao[-1].dang = d; Hinh.nap_nhip(d)
	for m: String in str(o.phap).split(",", false): v.phap.append({"ma": m, "cap": 3, "tong": 3.0})
	v.tinh_chi_so(); v.mau = v.cs.mau
	while not Hinh.hang_doi.is_empty(): Hinh.nap(50.0); await get_tree().process_frame
	var R := RandomNumberGenerator.new(); R.seed = 4
	for i in int(o.quai): var a := R.randf() * TAU; var r := R.randf_range(150, 640); v.ra_quai(["du-hon", "xac-luyen", "tho-lau", "kham-nguyen", "khoi-loi"][i % 5], v.x + cos(a) * r, v.y + sin(a) * r * 1.2)
	if o.has("pu"):   # thử phản ứng của quái: pu=hat | cuon | siet | ep | khung | loi | nhac
		v.S.dang_cuoi[o.dang].nhip_lon["phan_ung"] = {"hat": {"kieu": "hat", "lau": 0.5, "cao": 58, "xa": 34}, "cuon": {"kieu": "cuon", "lau": 0.7, "cao": 14, "goc": 2.2, "gan": 0.25}, "siet": {"kieu": "siet", "lau": 0.45, "gan": 0.5},
			"ep": {"kieu": "ep", "lau": 0.35, "nut": true}, "khung": {"kieu": "khung", "lau": 0.4}, "loi": {"kieu": "loi", "lau": 0.5, "xa": 80, "cao": 10}, "nhac": {"kieu": "nhac", "lau": 0.8, "cao": 66}}[o.pu]
	var dt := 1.0 / float(o.fps)
	for i in int(float(o.tua) / dt): _giu(v); c._process(dt); await RenderingServer.frame_post_draw   # đợi vẽ để nền kịp nướng
	if o.canh == "tien-hoa": var dc: Dictionary = v.S.dang_cuoi[o.dang]; v.ap_the({"loai": "dang", "ma": o.dang, "bao": dc.phap_bao, "phap": dc.cong_phap}); c._su_kien(); c.gd.tin.clear()
	elif o.canh == "dot-pha": v.kiep = {"den": v.canh_gioi + 1, "t": 90.0, "lau": 90.02, "nhip": 9.0, "moi": 9.0, "n": 0, "danh": 1.0}   # lên hạng kế
	elif o.canh == "chuong": v.ho_the = v.t + float(o.get("con", 4.2)); v.ev("ho-the", {"lau": 7.0})   # Chuông Hộ Thân
	elif o.canh == "quai": v.ra_quai(o.con, v.x + 150, v.y - 40); v.ev("tinh-anh", {"ma": o.con})   # con lớn vừa tới, xem cả dòng báo
	elif o.canh == "trum": v.boss_giang(o.get("con", "quy"))   # trùm giáng vào sân
	elif o.canh == "rieng": v.bao[0]["tl"] = 999.0; v.bao[0]["nl"] = 0.0; v.nl_cuoi = -9.0   # ra ngay cú lớn có cách đánh riêng
	elif o.canh == "nhip": var q = v.dong_nhat(v.x, v.y, 330); v.bao[0]["nl"] = 0.0; NhipLon.tung(v, v.bao[0], Vector2(v.x, v.y) if NhipLon.b_cua(o.dang, v.S.dang_cuoi[o.dang].nhip_lon).cho in ["chan", "bay"] or q == null else Vector2(q.x, q.y))
	for i in int(float(o.giay) / dt):
		_giu(v)
		if float(o.bo) > 0 and i == int(float(o.bo) / dt) and "hoa" in c.cl: c.cl.hoa.bam()
		if o.has("roi") and i == int(float(o.roi) / dt): v.roi("dan-tu-khi", v.x, v.y, 1); v.roi("dan-tu-khi", v.x + 60, v.y - 30, 1)   # đồ quý rơi ngay chân lúc đang lên hạng
		if o.has("nhat") and i == 1: for k in int(o.nhat): var a := k * 2.399; var r := 60.0 + 260.0 * k / float(o.nhat); v.roi("linh-khi" if k % 4 else "linh-thach", v.x + cos(a) * r, v.y + sin(a) * r, [1, 1, 5, 25][k % 4] if k % 4 else 1)   # rải đồ quanh người, xem đồ bay về
		if o.has("khoi"):   # thử khối cơ chế: khoi=dau | lan | chay | tl
			var md: String = o.dang; var gn := v.quanh(v.x, v.y, 230)
			match o.khoi:
				"dau":
					if i in [2, 8, 14]: for q in gn.slice(0, 50): KhoiChieu.dau(v, q, md, 6.0, 3)
					if i == 24: KhoiChieu.no_dau(v, md, 160.0, Vector2(v.x, v.y), 0.04)
				"lan": if i == 4 or i == 28: KhoiChieu.lan(v, gn.slice(0, 1), {"ma": md, "sat": 200.0, "r": 90.0, "nhanh": 3, "doi": 6, "tre": 0.1, "toi_da": 60, "lon": true})
				"chay": if i == 4: for q in gn.slice(0, 5): KhoiChieu.dot(v, q, {"ma": md, "sat": 300.0, "lau": 3.0, "r": 70.0, "nhanh": 2, "doi": 4})
				"nhac":
					if i == 4: PhanUng.goi(v, gn, Vector2(v.x, v.y), {"kieu": "nhac", "lau": 0.8, "cao": 70})
					if i == 25: for q in gn: v.gay_lon(q, 200.0, md, 0, Vector2(v.x, v.y))
				"tl":
					if not v.tl.has(md): v.S.dang_cuoi[md].nhip_lon["tich"] = {"day": 60, "trung": 1.0, "giet": 3.0}; KhoiChieu.xep(v)
		if o.has("da"):   # cho người bay ngang một tảng đá, soi lúc bay qua vật cản
			c.may = null
			if i == 0:
				var xa := 1e9
				for w in v.map.quanh_vat(v.x - 900, v.y - 900, v.x + 900, v.y + 900): if w.hop.size() > 0 and str(w.ma).contains(str(o.da)) and Vector2(w.x - v.x, w.y - v.y).length() < xa: xa = Vector2(w.x - v.x, w.y - v.y).length(); da_ = w
				printerr(da_.get("ma", "khong thay"))
			v.x = da_.x - 130 + i * 260.0 * dt / 1.6; v.y = da_.y - 6; v.px = v.x; v.py = v.y; v.vx = 160; v.vy = 0; v.goc = 0.0; v.huong = 2
			c.tg.lech = Vector2.ZERO
		c._process(dt)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8)
		im.save_png("%s_%03d.png" % [o.ra, i])
	printerr("xong ", int(float(o.giay) / dt), " khung, quai=", v.quai.size(), " giet=", v.giet, "")
	get_tree().quit()
func _giu(v: Van) -> void: v.mau = v.cs.mau * 50; v.cho_len = 0; v.cho_ruong.clear()
