extends Node
# ĐO ĐỘ NẶNG CỦA KHỐI CƠ CHẾ (khoi_chieu.gd, phan_ung.gd): 280 quái vây quanh, mỗi giây tung khối một lần, tính ms mỗi bước, chỉ luật, không vẽ.
# godot --headless --path . res://thu/khoi.tscn
func _ready() -> void:
	await get_tree().process_frame
	var PU := {"hat": {"kieu": "hat", "lau": 0.5, "cao": 58, "xa": 34}, "cuon": {"kieu": "cuon", "lau": 0.7, "cao": 14, "goc": 2.2, "gan": 0.25}, "nhac": {"kieu": "nhac", "lau": 0.8, "cao": 66}, "ep": {"kieu": "ep", "lau": 0.35}}
	for ten in ["khong", "hat", "khong", "nhac", "khong", "ep", "khong", "dau", "khong", "lan", "khong", "chay", "khong", "duong", "khong", "tich", "khong"]:
		seed(5); var v := Van.new({"hat": 5, "cap_kiep": 1}); v.canh_gioi = 3; v.cap = 30; v.t = 300.0; var ma := "toa-hon-phuon"
		v.bao.clear(); v.phap.clear()
		if ten == "tich": v.them_bao("dan-hon-phuon"); v.bao[0].dang = ma; v.bao[0].cap = 6; v.S = v.S.duplicate(true); v.S.dang_cuoi[ma].nhip_lon["tich"] = {"day": 80, "trung": 1.0, "giet": 2.0}
		v.tinh_chi_so()
		var R := RandomNumberGenerator.new(); R.seed = 4; var tong := 0; var dinh := 0; var n := 0; var ra := 0; var day := 0
		for i in 600:
			v.hen_q = 99; v.mau = v.cs.mau; v.khi = 0; v.cho_len = 0; v.trang_thai = "choi"; v.hoan_the = 9.0
			while v.quai.size() < 280: var a := R.randf() * TAU; var r := R.randf_range(60, 420); var q = v.ra_quai(["du-hon", "xac-luyen", "tho-lau", "khoi-loi"][v.quai.size() % 4], v.x + cos(a) * r, v.y + sin(a) * r); q.mau = 60.0 if ten == "chay" else 1e9; q.mau_max = q.mau
			var g := Vector2(v.x, v.y); var t0 := Time.get_ticks_usec()
			if i % 60 == 0:
				var gn := v.quanh(g.x, g.y, 220)
				match ten:
					"hat", "cuon", "nhac", "ep": PhanUng.goi(v, gn, g, PU[ten]); for q in gn: v.gay(q, 5.0, ma)
					"dau": for q in gn: KhoiChieu.dau(v, q, ma, 6.0, 3)
					"lan": KhoiChieu.lan(v, gn.slice(0, 2), {"ma": ma, "sat": 5.0, "r": 80.0, "nhanh": 3, "doi": 6, "toi_da": 80})
					"chay": for q in gn.slice(0, 10): KhoiChieu.dot(v, q, {"ma": ma, "sat": 60.0, "lau": 3.0, "r": 70.0, "nhanh": 2, "doi": 3})
					"duong": KhoiChieu.theo_duong(v, [[0.1, -84, 0, 60], [0.3, 0, 0, 60], [0.5, 90, 0, 60]], g, i % 120 == 0, 1.0, 5.0, ma, 10.0, true)
			if i % 60 == 30 and ten == "dau": ra += KhoiChieu.no_dau(v, ma, 5.0, g, 0.03)
			v.buoc(1 / 60.0, {"x": 0.0, "y": 0.0, "luot": false, "kiep": false})
			var d := Time.get_ticks_usec() - t0; tong += d; dinh = maxi(dinh, d); n += 1
			for e in v.su_kien: if e.k in ["nhip-lon", "tl-day"]: day += 1
			v.su_kien.clear()
		var treo := 0
		for q in v.quai: if q.z > 0 and q.tt == 0 and not q.pu: treo += 1
		print("KHOI %-6s tb %.2f ms  dinh %.1f ms  dang phan ung %d  dau no %d  dang chay %d  cu lon va day %d  treo %d" % [ten, tong / 1000.0 / n, dinh / 1000.0, v.pu.size(), ra, v.lua_ds.size(), day, treo])
	get_tree().quit()
