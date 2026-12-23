class_name MvLich
extends RefCounted
# LỊCH QUÁI MỖI VÁN MỘT KHÁC. Rút một trong năm đêm, xáo tinh anh và boss, xê dịch giờ. Trả về bản riêng của bảng lich_quai, van.gd đọc như thường.
# Độ khó giữ đều bằng phép tính: từng phút, (số con x mức nguy), (số con x máu) và (số con x linh khí) bằng đúng bảng gốc.
static func xep(S: Dictionary, hat: int, o: Dictionary) -> Dictionary:
	var L: Dictionary = S.lich_quai.duplicate(true)
	L["dem"] = "lang"
	if o.get("dau", false): return L   # ván đầu của người mới: đúng lịch gốc
	var K: Dictionary = MoiVan.SO
	var r := RandomNumberGenerator.new(); r.seed = hat * 6151 + 29
	var ds: Array = K.dem.keys().filter(func(k): return k != o.get("dem_cu", ""))
	L.dem = o.get("dem", ds[r.randi_range(0, ds.size() - 1)])
	_dem(S, L, K.dem[L.dem], K.nguy)
	_tinh_anh(S, L, r, K.lech_gio.tinh_anh)
	_boss(S, L, r)
	for b in L.bay: b.giay += r.randf_range(-1, 1) * K.lech_gio.bay
	var lech := {}   # đợt dồn và quãng thở ngay sau nó dời cùng nhau
	for d in L.don_quai:
		var k := int(d.phut)
		if not lech.has(k): lech[k] = r.randf_range(-1, 1) * K.lech_gio.don / 60.0
		if not d.get("tho", false) or k in [4, 7, 9]: d.phut += lech[k]
	return L
static func _tb(S: Dictionary, loai: Dictionary, f: Callable) -> float:
	var s := 0.0; var w := 0.0
	for k in loai: s += loai[k] * f.call(k); w += loai[k]
	return s / maxf(w, 0.001)
static func _dem(S: Dictionary, L: Dictionary, D: Dictionary, nguy: Dictionary) -> void:
	var mau := []
	for i in L.phut.size():
		var P: Dictionary = L.phut[i]
		var cu: Dictionary = P.loai
		if D.is_empty(): mau.append(1.0); continue
		var tong := 0.0
		for k in cu: tong += cu[k]
		var moi := {}
		for k in cu: moi[k] = cu[k] * D.nhan.get(k, 1.0)
		for k in D.dau: if i >= int(D.dau[k]) and not moi.has(k): moi[k] = tong * 0.16   # con chính của đêm ra sớm hơn lịch gốc
		var fn := func(k): return float(nguy[k])
		var fm := func(k): return float(S.quai[k].mau)
		var fl := func(k): return float(S.quai[k].linh_khi)
		var hl: float = L.he_so_linh_khi[mini(i, L.he_so_linh_khi.size() - 1)]; var fl0 := func(k): return maxf(1, round(S.quai[k].linh_khi * hl)) / hl   # lịch gốc làm tròn từng con
		var ra := _tb(S, cu, fn) / _tb(S, moi, fn)        # con dữ hơn thì ra thưa hơn
		mau.append(clampf(_tb(S, cu, fm) / (_tb(S, moi, fm) * ra), 0.5, 2.0))
		L.he_so_linh_khi[mini(i, L.he_so_linh_khi.size() - 1)] *= _tb(S, cu, fl0) / (_tb(S, moi, fl) * ra)
		P.loai = moi; P.ra_moi_giay *= ra; P.tran *= lerpf(1.0, ra, 0.6)
	L["mau_dem"] = mau
static func _tinh_anh(S: Dictionary, L: Dictionary, r: RandomNumberGenerator, lech: float) -> void:
	var tui: Array = []
	var truoc := ""; var dau := true
	for h in L.su_kien:
		if h.has("la_cuoi") or S.quai[h.ma].hang == "boss" or S.quai[h.ma].get("bac", "") == "hoa-than": continue
		if tui.is_empty(): tui = (["chu-yem", "tat-phuong", "phi", "cuu-vi", "ba-xa", "chieu-hon"].filter(func(m): return S.quai.has(m)))   # QUAI_MOI_TUI
		var chon: Array = tui.filter(func(m): return m != truoc and not (dau and not m in ["chu-yem", "tat-phuong"]))   # con đầu tiên không phải Phỉ: vùng độc khó với người mới
		if chon.is_empty(): tui = (["chu-yem", "tat-phuong", "phi", "cuu-vi", "ba-xa", "chieu-hon"].filter(func(m): return S.quai.has(m))); chon = tui.filter(func(m): return m != truoc)
		var m: String = chon[r.randi_range(0, chon.size() - 1)]
		tui.erase(m); truoc = m; dau = false
		h["he"] = float(S.quai[h.ma].mau) / S.quai[m].mau
		h.ma = m; h.giay += r.randf_range(-1, 1) * lech
static func _boss(S: Dictionary, L: Dictionary, r: RandomNumberGenerator) -> void:
	QuaiMoi.xao(S, L, r)      #   # hai boss giữa ván đổi chỗ cho nhau, máu vẫn theo giờ
	var b: Array = L.su_kien.filter(func(h): return not h.has("la_cuoi") and S.quai[h.ma].hang == "boss")
	if b.size() < 2 or r.randf() < 0.5: return
	var m0: String = b[0].ma; var m1: String = b[1].ma
	b[0]["he"] = float(S.quai[m0].mau) / S.quai[m1].mau; b[1]["he"] = float(S.quai[m1].mau) / S.quai[m0].mau
	b[0].ma = m1; b[1].ma = m0
