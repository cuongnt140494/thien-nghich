extends Node
# CHỤP ẢNH: chạy game thật có hình, máy tự chơi, chụp ở các mốc. Dưới xvfb:
# godot --rendering-driver opengl3 --path . --resolution 1920x1080 res://thu/chup.tscn -- moc=10,60 hat=3 ra=/tmp/a
var o := {"moc": "8", "hat": 3, "ra": "/tmp/a", "kieu": "kha", "cap": 1, "cham": 0, "man": "", "nhanh": 1, "bat": 1, "dung": 0, "bao": "", "phap": "", "cg": 0, "t": 0}
var c: Node
var moc: PackedStringArray
var i := 0
var n := 0
var tong := 0.0
var xau := 0.0
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var p := a.split("=")
		if p.size() == 2: o[p[0]] = float(p[1]) if p[1].is_valid_float() else p[1]
	moc = str(o.moc).split(",")
	c = load("res://ma/chinh.tscn").instantiate()
	add_child(c)
	if int(o.cham): c.cham = true; c.dat_co()
	if o.man != "":
		var m: String = o.man
		if o.has("ghi"): c.so_tay = {"dang": ["kiem-ha", "dan-loi-kiem", "hon-trieu", "ngu-hoa-luan", "coc-kien-troi"], "quai": ["du-hon", "xac-luyen", "tho-lau", "quy", "hao-tre"]}; c.co_van_do = true; c.gd.trang = int(o.ghi) - 1; c.gd.so_chon = "kiem-ha" if int(o.ghi) == 1 else "quy"
		if o.has("trong") and m == "so-tay": o["sotay"] = 1
		elif m == "the-dang" or m == "the" or m == "ruong" or m == "tam-dung" or m == "thua" or m == "thang": pass
		else: c.gd.man = m; c.gd.ve_ = "menu"; c.mo_kiep = 4; c.gd.cap_kiep = 4; return
	c.vao_van(int(o.cap), int(o.hat)); c.may = preload("res://thu/nao.gd").new(o.kieu, int(o.hat))
	var v: Van = c.v
	if o.bao != "":   # dựng sẵn đồ để soi hình
		v.bao.clear(); v.canh_gioi = int(o.cg); v.cap = 20
		for m in str(o.bao).split(","):
			var dang: String = m if v.S.dang_cuoi.has(m) else ""
			v.them_bao(v.S.dang_cuoi[m].phap_bao if dang != "" else m)
			v.bao[-1].dang = dang; v.bao[-1].cap = 6 if dang != "" else 4
		if o.phap != "": for m in str(o.phap).split(","): v.phap.append({"ma": m, "cap": 3, "tong": 3.0})
		v.tinh_chi_so(); v.mau = v.cs.mau
	if int(o.t) > 0:
		v.t = float(o.t)
		while v.hen_q < v.S.lich_quai.su_kien.size() and v.S.lich_quai.su_kien[v.hen_q].giay < v.t: v.hen_q += 1
		if int(o.cg) > 0: v.canh_gioi = int(o.cg); v.cap = maxi(v.cap, 20); v.tinh_chi_so(); v.mau = v.cs.mau
	if int(o.nhanh) > 1: Engine.time_scale = float(o.nhanh)
var do_n := 0
var do_t0 := 0
var do_x := 0
func _process(dt: float) -> void:
	n += 1
	if o.has("do"):   # đo thời gian một khung phần mã (không hình): không giới hạn nhịp
		c.muc_i = int(o.do); c.do_t = 0; c.dat_muc(); c.v.tran_he = 1.0; c.v.mau = c.v.cs.mau
		OS.low_processor_usage_mode_sleep_usec = 1
		if c.tg.rong < 700: c.sv_tran.size = Vector2i(960, 540); c.sv_gd.size = Vector2i(960, 540); c.tg.rong = 960; c.tg.cao = 540; c.gd.W = 960; c.gd.H = 540; c.v.dat_khung(960, 540)
		if c.v.t - float(o.t) < 14: Engine.max_fps = 60; return
		Engine.max_fps = 0
		do_n += 1
		if do_n == 1: do_t0 = Time.get_ticks_usec(); return
		if do_n == 601:
			var us := (Time.get_ticks_usec() - do_t0) / 600.0
			c.set_process(false); c.tg.visible = false; c.gd.visible = false
			printerr("muc ", o.do, " khung=", c.tg.rong, "x", c.tg.cao, " quai=", c.v.quai.size(), " ve=", c.tg.dem_ve, " hat=", c.tg.hat.size(), " vẽ+vòng lặp tb=%.2f ms" % (us / 1000), " buoc=", (c.v.t - do_x))
			do_t0 = Time.get_ticks_usec()
		if do_n == 1201:
			printerr("  khung trống tb=%.2f ms" % ((Time.get_ticks_usec() - do_t0) / 600000.0)); get_tree().quit()
		return
	if n > 30: tong += dt; xau = maxf(xau, dt)
	var v = c.v
	var t: float = v.t - float(o.t) if v else n / 30.0
	if int(o.bat) and v and v.trang_thai == "choi": v.mau = maxf(v.mau, v.cs.mau * 0.4)
	if i < moc.size() and t >= float(moc[i]) and n > 12:
		if o.man == "tam-dung": c.dung = true
		if o.has("sotay"): c.dung = true; c.gd.man = "so-tay"; c.gd.ve_ = "tran"
		if v and o.has("cap"): v.ev("du-cap", {"bao": "tan-suong-kiem", "phap": "loi-dao", "ra": "dan-loi-kiem", "con": 3}); o.erase("cap"); moc[i] = str(float(moc[i]) + 1.2); return
		if o.man == "the" and v.trang_thai == "choi":
			c.may = null; v.cho_len += int(o.get("luot", 1)); v.the_lien = 0
			if o.has("xep"):   # bày sẵn ba thẻ để soi gợi ý ghép
				v.canh_gioi = 1; v.phap = [{"ma": "loi-dao", "cap": 2, "tong": 2.0}] as Array[Dictionary]; v.bao.clear(); v.them_bao("tan-suong-kiem"); v.bao[0].cap = 3 if int(o.xep) == 1 else 5; v.them_bao("kho-moc-chau"); v.bao[1].cap = 2; v.tinh_chi_so()
			v.mo_the()
			if o.has("xep"):
				var ds := [{"loai": "phap", "ma": "nghich-menh-quyet", "cap": 1, "moi": true}, {"loai": "bao", "ma": "tan-suong-kiem", "cap": v.bao[0].cap + 1, "moi": false}, {"loai": "bao", "ma": "thiem-loi-an", "cap": 1, "moi": true}]
				if int(o.xep) == 2: ds[2] = {"loai": "phap", "ma": "loi-dao", "cap": 3, "moi": false}
				for d in ds: v._dien(d, 0)
				v.the.ds = ds
			return
		if o.man == "the" and c.gd.the_t < 0.6: c.may = null; return
		if o.man == "the-dang" and v.trang_thai == "choi":
			v.phap = [{"ma": "kiem-y", "cap": 1, "tong": 1.0}, {"ma": "loi-dao", "cap": 1, "tong": 1.0}, {"ma": "luyen-hon", "cap": 1, "tong": 1.0}] as Array[Dictionary]
			v.bao[0].cap = 6; c.may = null; v.mo_the(); return
		if o.man == "the-dang" and c.gd.the_t < 0.8: return
		if o.man == "thua" and v.trang_thai == "choi": c.moi_ghi = 3; v.mau = 0.1; v.bat_tu = 0; o.bat = 0; v.trung_don(99, "tranh"); return
		if o.man == "thang" and v.trang_thai == "choi": v.pha(); return
		if o.man in ["thua", "thang"] and c.xong_t < 2.4: return
		await RenderingServer.frame_post_draw
		if i >= moc.size(): return
		get_viewport().get_texture().get_image().save_png("%s_%s.png" % [o.ra, moc[i]])
		printerr("chup ", moc[i], " quai=", v.quai.size() if v else 0, " ve=", c.tg.dem_ve, " hat=", c.tg.hat.size(), " ms/khung tb=%.1f xau=%.1f" % [tong / maxi(1, n - 30) * 1000, xau * 1000], " draw=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		i += 1
		if i >= moc.size(): get_tree().quit()
