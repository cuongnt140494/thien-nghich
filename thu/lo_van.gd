extends Node
# Thử Thủ Lô Nhân không hình: máy tự chơi một ván dài `toi` giây, in linh dược nhặt, số lần khai lò, quái bị hút, máu hồi, phần máu trùm mất mỗi lần, và mỗi bước tính mất mấy ms lúc khai lò so với lúc thường.
# godot --headless --path . res://thu/lo_van.tscn -- hat=3 toi=420 kieu=kha    mai=1: không cho chết. bat=0: tắt bảng, ván phải về người đầu. luu=1: cất và mở lại giữa mỗi lần khai lò. hang=4: cho lên ngay hạng ấy. soi=1: in từng nhịp
class Nao extends "res://thu/nao.gd":
	func nghi(v: Van) -> Dictionary:
		var r := super(v)
		if v.chieu and v.chieu.san_sang(v): var q := v.dong_nhat(v.x, v.y, 260); r.luot = q != null and (v.quanh(q.x, q.y, 210).size() >= clampf(3 + v.t / 15.0, 4, 14) or v.boss != null and Vector2(v.boss.x - v.x, v.boss.y - v.y).length() < 200)
		return r
	func muc_tieu(v: Van) -> Vector2:   # lò chưa đủ lửa thì đi nhặt thuốc, máu vơi thì nhặt đan
		var dich := super(v); if v.loi == null: return dich
		var tot := 340.0
		for o in v.loi.dan: if o.tt == 1 and v.mau < v.cs.mau * 0.95: var d := Vector2(o.x - v.x, o.y - v.y).length() * 0.6; if d < tot: tot = d; dich = Vector2(o.x, o.y)
		if not v.loi.du(): for o in v.loi.duoc: if o.tt == 0 and o.t > 0: var d := Vector2(o.x - v.x, o.y - v.y).length(); if d < tot: tot = d; dich = Vector2(o.x, o.y)
		return dich
var o := {"hat": 3, "toi": 180.0, "bat": 1, "nao": 1, "kieu": "kha", "mai": 0, "luu": 0, "cap": 1, "hang": 0, "soi": 0, "rong": 1200.0, "cao": 675.0}
func moi(tuy: Dictionary) -> Van: return Van.new({"hat": int(o.hat), "cap_kiep": int(o.cap), "rong": float(o.rong), "cao": float(o.cao), "dien_thoai": float(o.rong) < float(o.cao), "mv": tuy})
static func p95(ds: Array) -> float:
	ds.sort(); return ds[int(ds.size() * 0.95)] if not ds.is_empty() else 0.0
static func tb(ds: Array) -> float: return ds.reduce(func(a, b): return a + b, 0.0) / maxf(1, ds.size())
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): var p := a.split("="); if p.size() == 2: o[p[0]] = float(p[1]) if p[1].is_valid_float() else p[1]
	seed(int(o.hat)); if int(o.bat) == 0: MvNguoi.SO.bat = false
	NhanVat.xep()
	for k in o: if MvNguoi.SO["thu-lo"].tran.so_loi.has(k): MvNguoi.SO["thu-lo"].tran.so_loi[k] = o[k]
	var v := moi({"nguoi": "thu-lo", "mon": "", "luat": ""}); var may = Nao.new(o.kieu, int(o.hat)) if int(o.nao) else load("res://thu/nao.gd").new(o.kieu, int(o.hat))
	var khai := []; var day_ds := []; var da_du := false; var n := 0; var ms := [[], [], []]; var dong := {}; var trum := []; var tt0 := Time.get_ticks_msec(); var luu := 0; var gop := {"nhat": 0, "khai": 0, "hut": [], "hoi": 0.0, "dan": 0}; var mat_tr := [0, 0.0]
	if int(o.hang) > 0: v.canh_gioi = int(o.hang); v.tinh_chi_so(); v.mau = v.cs.mau
	while v.trang_thai != "het" and v.t < float(o.toi) and n < 60000:
		if v.trang_thai == "the": may.chon(v); continue
		if v.trang_thai == "thang": v.rut(); break
		var ra: float = v.chieu.t if v.chieu else -1.0; var bm := v.boss.mau if v.boss else 0.0; var b0 := v.boss; var t0 := Time.get_ticks_usec(); v.buoc(1 / 60.0, may.nghi(v)); var dt := (Time.get_ticks_usec() - t0) / 1000.0; n += 1; var nq := v.quai.size() / 40
		if ra >= 0 and ra < 1.9:
			ms[1].append(dt)
			if not dong.has(nq): dong[nq] = [[], []]
			dong[nq][1].append(dt); if ra > 0.55 and ra < 1.2: ms[2].append(dt)
		else:
			ms[0].append(dt)
			if not dong.has(nq): dong[nq] = [[], []]
			dong[nq][0].append(dt)
		if v.loi and v.loi.du() and not da_du: day_ds.append(int(v.t))
		da_du = v.loi != null and v.loi.du()
		if int(o.mai) and v.mau < 20: v.mau = v.cs.mau
		for e in v.su_kien:
			if e.k == "khai-lo" and e.nhip == "len": khai.append(int(v.t)); mat_tr = [v.boss.id if v.boss else 0, v.boss.mau if v.boss else 0.0]
			if e.k == "trung" and e.n == "khai-lo" and e.q.bac == "boss": trum.append("%s %.1f%%" % [e.q.ma, 100.0 * e.so / e.q.mau_max])
			if e.k == "khai-lo" and int(o.soi): printerr("   %.2f %s quai=%d trong=%d lua=%.1f" % [v.t, e.nhip, v.quai.size(), v.chieu.bung.size(), v.loi.lua])
		v.su_kien.clear()
		if int(o.luu) and v.chieu and v.chieu.t > 0.3 + 0.25 * (luu % 7) and v.chieu.t < 2.3 and khai.size() > luu:   # đóng game giữa chừng rồi mở lại, qua đúng đường ghi tệp
			luu += 1; var giua: float = v.chieu.t; var khai0: int = v.loi.dem.khai; for k in ["nhat", "dan"]: gop[k] += v.loi.dem[k]
			gop.hut.append_array(v.loi.dem.hut); var f := FileAccess.open("user://lo_van.dat", FileAccess.WRITE); f.store_var(v.dong_goi()); f.close(); f = FileAccess.open("user://lo_van.dat", FileAccess.READ); var d = f.get_var(); f.close(); v = moi(d.mv.tuy); v.mo_goi(d)
			var tra: bool = giua < float(v.chieu.so.no); printerr("  mo lai luc khai lo %.2f: lo o vai=%s du lua=%s (phai la %s) khai=%d (truoc %d) quai=%d" % [giua, v.loi.o_vai(v), v.loi.du(), tra, v.loi.dem.khai, khai0, v.quai.size()])
			if v.loi.du() != tra or not v.loi.o_vai(v) or v.quai.size() < 10: printerr("HONG mo lai")
	var tong := 0.0; for k in v.thong_ke: tong += v.thong_ke[k]
	printerr("hat=%d %s nguoi=%s t=%.0f %s cap=%d hang=%d giet=%d mau=%.0f/%.0f" % [int(o.hat), o.kieu, v.nguoi, v.t, "THANG" if v.thang else v.trang_thai, v.cap, v.canh_gioi, v.giet, v.mau, v.cs.mau])
	if v.loi: printerr("  linh duoc nhat=%d khai lo=%d hut moi lan=%s dan an=%d mau hoi=%.0f phan sat thuong cua lo=%.0f%%" % [v.loi.dem.nhat + gop.nhat, khai.size(), gop.hut + v.loi.dem.hut, v.loi.dem.dan + gop.dan, v.loi.dem.hoi, 100 * v.thong_ke.get("khai-lo", 0.0) / maxf(1, tong)])
	printerr("  day lo luc %s" % [day_ds]); printerr("  khai luc %s" % [khai]); if not trum.is_empty(): printerr("  trum mat mau: ", ", ".join(trum))
	printerr("  ms moi buoc: thuong %.2f (95%%: %.2f), khai lo %.2f (95%%: %.2f), luc hut %.2f" % [tb(ms[0]), p95(ms[0]), tb(ms[1]), p95(ms[1]), tb(ms[2])])
	var kd := dong.keys(); kd.sort(); printerr("  theo so quai: ", ", ".join(kd.filter(func(k): return dong[k][0].size() > 20 and dong[k][1].size() > 20).map(func(k): return "%d+: %.2f / %.2f" % [k * 40, tb(dong[k][0]), tb(dong[k][1])])), " (thuong / khai lo), ca van ", (Time.get_ticks_msec() - tt0) / 1000, " giay may")
	get_tree().quit()
