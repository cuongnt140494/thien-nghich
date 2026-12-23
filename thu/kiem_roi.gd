extends Node
# SOÁT ĐỒ RƠI BỐN BẬC, không cần màn hình: godot --headless --path . res://thu/kiem_roi.tscn   (in "ROI BAC hong 0" là đạt)
var hong := 0
func _dung(k: bool, s: String) -> void: if not k: hong += 1; printerr("  HONG ", s)
func _ready() -> void:
	await get_tree().process_frame
	var v := Van.new({"hat": 9, "cap_kiep": 1, "rong": 1200.0, "cao": 675.0})
	for l in ["linh-khi", "linh-thach"]:   # chia ra bao nhiêu món thì cộng lại vẫn đúng tổng
		for cao in 4: for t in [1, 3, 4, 5, 7, 25, 28, 30, 40, 80, 99, 100, 160, 333]:
			var s := 0.0; for m in RoiBac.chia(l, t, cao): s += m[1]; _dung(m[0] <= cao, "bậc quá %d" % cao)
			_dung(is_equal_approx(s, t), "%s %d chia sai: %f" % [l, t, s])
	for h in ["", "dac-biet", "tinh-anh", "hoa-than", "boss"]:
		var dem := {"linh-khi": [0, 0, 0, 0], "linh-thach": [0, 0, 0, 0]}; var tien := 0.0; var ruong := 0; var n := 400
		for i in n:
			v.nhat.clear(); var q := v.ra_quai({"dac-biet": "tinh-phong", "hoa-than": "nu-bat"}.get(h, "du-hon"), v.x + 300, v.y); v.nhat.clear()
			if h in ["", "tinh-anh", "boss"]: q.bac = h
			v.roi_theo_bac(q, {"": 1.0, "dac-biet": 5.0, "tinh-anh": 28.0, "hoa-than": 100.0, "boss": 160.0}[h]); var khi := 0.0
			for o in v.nhat:
				if o.loai == "ruong-bau": ruong += 1; continue
				dem[o.loai][RoiBac.bac(o)] += 1
				if o.loai == "linh-khi": khi += o.gt
				else: tien += o.gt; _dung(is_equal_approx(o.gt, RoiBac.gia_tri("linh-thach", RoiBac.bac(o))), "linh thạch sai giá")
			_dung(is_equal_approx(khi, {"": 1.0, "dac-biet": 5.0, "tinh-anh": 28.0, "hoa-than": 100.0, "boss": 160.0}[h]), h + " linh khí sai tổng"); v.quai.clear()
		printerr("%-9s mỗi con: tiền %.2f, rương %.1f, linh khí %s, linh thạch %s" % [h if h != "" else "thuong", tien / n, float(ruong) / n, str(dem["linh-khi"].map(func(x): return snappedf(float(x) / n, 0.01))), str(dem["linh-thach"].map(func(x): return snappedf(float(x) / n, 0.01)))])
		_dung((dem["linh-khi"][3] + dem["linh-thach"][3] > 0) == (h in ["hoa-than", "boss"]), h + " món Thần"); _dung((ruong > 0) == (h in ["tinh-anh", "hoa-than", "boss"]), h + " rương")
	v.nhat.clear(); var R := RandomNumberGenerator.new(); R.seed = 3; var tong := {"linh-khi": 0.0, "linh-thach": 0.0}   # gộp: mười giây không đổi tổng, món Tiên và Thần nằm yên
	for i in 220: var l: String = "linh-khi" if i % 3 else "linh-thach"; v.roi(l, v.x + 260 + R.randf() * 500, v.y + R.randf() * 500, 1 + i % 3)
	RoiBac.tha(v, "linh-khi", v.x + 500, v.y + 200, 25, 2); RoiBac.tha(v, "linh-thach", v.x + 520, v.y + 220, 80, 3)
	for o in v.nhat: tong[o.loai] += o.gt
	var n0 := v.nhat.size()
	for i in 600: v.t += 1.0 / 60; v.nhip_chan += 1; v.cap_nhat_do(1.0 / 60)
	var sau := {"linh-khi": 0.0, "linh-thach": 0.0}; for o in v.nhat: sau[o.loai] += o.gt
	printerr("gộp: %d món còn %d, linh khí %.0f -> %.0f, linh thạch %.0f -> %.0f" % [n0, v.nhat.size(), tong["linh-khi"], sau["linh-khi"], tong["linh-thach"], sau["linh-thach"]])
	_dung(is_equal_approx(tong["linh-khi"], sau["linh-khi"]) and is_equal_approx(tong["linh-thach"], sau["linh-thach"]), "gộp làm mất đồ"); _dung(v.nhat.size() < n0 - 60, "gộp quá ít"); _dung(v.nhat.filter(func(o): return RoiBac.bac(o) == 2).size() == 1 and v.nhat.filter(func(o): return RoiBac.bac(o) == 3).size() == 1, "món quý bị đụng tới")
	for i in 400: v.roi("linh-khi", v.x + 900, v.y, 1)   # bãi đầy: vẫn không mất
	var s2 := 0.0; for o in v.nhat: if o.loai == "linh-khi": s2 += o.gt
	_dung(is_equal_approx(s2, sau["linh-khi"] + 400), "bãi đầy làm mất linh khí"); _dung(v.nhat.size() < 330, "bãi quá đông %d" % v.nhat.size())
	printerr("ROI BAC hong ", hong); get_tree().quit()
