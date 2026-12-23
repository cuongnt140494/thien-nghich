extends Node
# ĐỦ DẠNG: cả 27 dạng cuối và bốn thần binh phải HÓA ĐƯỢC bằng đúng đường người chơi đi (đủ cấp, đủ công pháp, thẻ mở ra, bấm chọn), rồi đánh ra sát thương thật.
# Không tự nhét bảng ghép: món nào bị luật bỏ sót thì phải lộ ở đây. res://thu/hoa_du.tscn -- tu=0 den=99
var o := {"tu": 0, "den": 99}; var hong := 0; var c; var v: Van
func sai(s: String) -> void: hong += 1; print("HỎNG ", s)
func van() -> void:
	c.mo["nguoi"] = "thu-kiep-nhan"; c.vao_van(1, 5); v = c.v; c.may = null; c.dat.goi = false; c.hoc_hang = 9; v.canh_gioi = 4; v.bao.clear(); v.phap.clear(); v.tinh_chi_so()
func chay(giay: float, k: String) -> float:
	for i in int(giay * 30):
		v.cho_len = 0; v.cho_ruong.clear(); v.hen_q = 99; v.hen_bay = 99; v.mau = v.cs.mau; v.bat_tu = maxf(v.bat_tu, 0.1)
		if v.trang_thai == "the": return -1.0
		if i % 40 == 39 and v.quanh(v.x, v.y, 260).size() < 8: bay()   # nhát mở màn vừa quét sạch thì gọi lứa mới
		c._process(1 / 30.0)
		if i % 5 == 0: await get_tree().process_frame   # để khung nhìn theo kịp người, nhiều món chỉ đánh con đang thấy
		if float(v.thong_ke.get(k, 0.0)) > 0: return i / 30.0
	return -1.0
func bay() -> void: for i in 24: var q = v.ra_quai("xac-luyen", v.x + (70 + 6 * i) * cos(i * 2.4), v.y + (70 + 6 * i) * sin(i * 2.4)); if q: q.moi = 0.0; q.mau = 1e9; q.mau_max = 1e9
func hoa(k: String, kieu: String) -> bool:   # mở thẻ như lúc chơi rồi bấm đúng lá ấy
	v.trang_thai = "choi"; v.hoan_the = 0.0; v.the = {}; v.mo_the()
	if v.trang_thai != "the" or v.the.get("kieu", "") != kieu: sai("%s: không mở thẻ %s (ra %s)" % [k, kieu, v.the.get("kieu", "không gì")]); return false
	var ds: Array = v.the.ds.map(func(x): return x.ma); var i := ds.find(k)
	if i < 0: sai("%s: thẻ không có dạng này, chỉ có %s" % [k, ds]); return false
	return v.chon_the(i)
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): var p := a.split("="); if p.size() == 2: o[p[0]] = int(p[1])
	c = load("res://ma/chinh.tscn").instantiate(); add_child(c); await get_tree().process_frame; c.set_process(false); c.da_choi = true; c.dat["mo-het"] = true   # như người chơi đã mở hết các món
	while not Hinh.da_xep or not Hinh.hang_doi.is_empty(): Hinh.nap(40.0); await get_tree().process_frame
	van(); var dc: Dictionary = v.S.dang_cuoi; var goc: Array = dc.keys().filter(func(k): return not ThanBinh.la(k) and not dc[k].get("nghi", false)); goc.sort()
	if goc.size() != 27: sai("bảng số có %d dạng cuối, phải là 27" % goc.size())
	if v.S.dang_goc.size() != 27: sai("sổ công thức có %d dạng, phải là 27: thiếu %s" % [v.S.dang_goc.size(), goc.filter(func(k): return not k in v.S.dang_goc)])
	if ThanBinh.bang.size() != 4: sai("có %d thần binh, phải là 4" % ThanBinh.bang.size())
	var ds: Array = goc + ThanBinh.bang.keys(); var xong := 0
	for n in range(int(o.tu), mini(ds.size(), int(o.den))):
		var k: String = ds[n]; van(); await get_tree().process_frame
		if not ThanBinh.la(k):
			v.them_bao(dc[k].phap_bao); v.bao[-1].cap = int(v.S.tien_hoa.cap_phap_bao); v.phap.append({"ma": dc[k].cong_phap, "cap": 1, "tong": 1.0, "quy": 0}); v.tinh_chi_so()
			if not hoa(k, "tien-hoa"): continue
		else:
			for m in ThanBinh.bang[k]:
				var d: String = goc.filter(func(x): return dc[x].phap_bao == m)[0]
				v.them_bao(m); v.bao[-1].cap = int(v.S.than_binh.cap_moi_mon); v.bao[-1].dang = d
			v.phap.append({"ma": "loi-dao", "cap": 1, "tong": 1.0, "quy": 0}); v.t = float(v.S.than_binh.som_nhat_giay) + 5; v.tinh_chi_so()
			if not hoa(k, "than-binh"): continue
		if not v.bao.any(func(b): return b.dang == k): sai("%s: đã bấm thẻ mà món không đổi dạng" % k); continue
		v.cap = 25; bay(); var u := await chay(14.0, k)
		if u < 0: sai("%s: hóa rồi mà 14 giây không gây sát thương nào, sổ ghi %s, t %.1f, quái gần %d, %s, món %s" % [k, v.thong_ke.keys(), v.t, v.quanh(v.x, v.y, 260).size(), v.trang_thai, str(v.bao[-1]).left(260)]); continue
		xong += 1
	print("ĐỦ DẠNG hỏng %d | hóa được và đánh được %d trên %d" % [hong, xong, mini(ds.size(), int(o.den)) - int(o.tu)]); get_tree().quit(int(hong > 0))
