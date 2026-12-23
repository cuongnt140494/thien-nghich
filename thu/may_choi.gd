extends Node
# MÁY TỰ CHƠI: chạy nhiều ván không hình để dò lỗi và cân độ khó.
# godot --headless --path . res://thu/may_choi.tscn -- so_van=6 kieu=kha cap=1 hat=100
var o := {"so_van": 4, "kieu": "kha", "cap": 1, "hat": 100, "toi": 760.0, "bat": 0.0, "giam": 1.0}
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var p := a.split("=")
		if p.size() == 2: o[p[0]] = float(p[1]) if p[1].is_valid_float() else p[1]
	await get_tree().process_frame
	var kq := []
	for i in int(o.so_van):
		kq.append(chay(int(o.hat) + i))
	var th := kq.filter(func(k): return k.thang).size()
	printerr("TONG kieu=%s cap=%d van=%d thang=%d" % [o.kieu, o.cap, kq.size(), th])
	get_tree().quit()

func chay(hat: int) -> Dictionary:
	var v := Van.new({"hat": hat, "cap_kiep": int(o.cap), "rong": float(o.get("rong", 1200)), "cao": float(o.get("cao", 675))})
	var may := preload("res://thu/nao.gd").new(o.kieu, hat); may.nghe = o.has("nghe"); may.nut = str(o.get("nut", ""))
	if o.get("nut", "") in ["luot", "khong"]: v.S.nhan_vat["nghich"] = {"bat": false}; v.ng_so = {}; v.tinh_chi_so()
	var t0 := Time.get_ticks_msec()
	var buoc := 0
	var nhieu := 0
	var mau_cu := 100.0
	var mat := {}
	var moc := {}
	var hoa := []
	while v.trang_thai != "het" and v.t < o.toi and buoc < 60 * 900:
		if v.trang_thai == "the": may.chon(v); continue
		if v.trang_thai == "thang": v.rut(); break
		v.buoc(1.0 / 60, may.nghi(v))
		for e in v.su_kien:
			if e.k == "nghich": may.dem.bam += 1; may.dem.mac += v.ng.mat.size(); may.dem.dai += v.ng.dai
			elif e.k == "nghich-dap": may.dem.tra += e.tra
			elif e.k == "luot": may.dem.bam += 1
		v.su_kien.clear(); buoc += 1
		if v.mau < mau_cu:
			mat[int(v.t / 60)] = mat.get(int(v.t / 60), 0.0) + mau_cu - v.mau
			if o.bat > 0: v.mau = v.cs.mau
		mau_cu = v.mau
		if v.boss and v.boss.ma == "kiep-linh" and not moc.has("b"): moc["b"] = "boss@%d" % v.t
		nhieu = maxi(nhieu, v.quai.size())
		var nh := v.bao.filter(func(b): return b.dang != "").size()
		if nh > hoa.size(): hoa.append(int(v.t))
		var ph := int(v.t / 60)
		if not moc.has(ph): moc[ph] = "%d:c%d/%s%s" % [ph, v.cap, v.canh_gioi, " g%d dat%d/%d" % [v.giet, v.nhat.reduce(func(a, o): return a + (o.gt if o.loai == "linh-khi" else 0.0), 0.0), v.can_khi] if o.has("soi") else ""]
	var ms := Time.get_ticks_msec() - t0
	var tk := []
	var tong := 0.0
	for k in v.thong_ke: tong += v.thong_ke[k]
	for k in v.thong_ke: tk.append([v.thong_ke[k] / tong, k])
	tk.sort_custom(func(a, b): return a[0] > b[0])
	printerr("hat=%d %s t=%.0f cap=%d cg=%d giet=%d da=%d ruong=%d tu=%s nhieu=%d hoa=%s ms/buoc=%.2f bao=%s phap=%s | %s | %s" % [hat, "THANG" if v.thang else "thua", v.t, v.cap, v.canh_gioi, v.giet, v.da_tong, v.ruong_mo, v.ket_qua.get("tu", "-"), nhieu, str(hoa), ms / float(maxi(buoc, 1)), str(v.bao.map(func(b): return b.dang if b.dang != "" else "%s%d" % [b.ma, b.cap])), str(v.phap.map(func(f): return "%s%d" % [f.ma, f.cap])), " ".join(moc.values()) + " tu=" + str(v.nhan_sat) + " mat=" + str(mat.values().map(func(m): return int(m))), " ".join(tk.slice(0, 5).map(func(a): return "%s %d%%" % [a[1], a[0] * 100]))])
	printerr("NUT %s kieu=%s cap=%d hat=%d thang=%d t=%.0f bam=%d mac=%.1f tra=%.1f dai=%.0f phan=%.3f mat=%.0f" % [str(o.get("nut", "nghich")), o.kieu, int(o.cap), hat, int(v.thang), v.t, may.dem.bam, may.dem.mac / float(maxi(1, may.dem.bam)), may.dem.tra / maxi(1, may.dem.bam), may.dem.dai / maxi(1, may.dem.bam), v.thong_ke.get("nghich", 0.0) / maxf(1, tong), v.nhan_sat.values().reduce(func(a, b): return a + b, 0.0)])
	return {"thang": v.thang, "t": v.t}
