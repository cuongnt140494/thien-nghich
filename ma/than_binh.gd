class_name ThanBinh
extends RefCounted
# THẦN BINH: hai pháp bảo đã thức tỉnh nhập thành một món, trống ra một ô. File này giữ luật ghép và chia việc cho từng món (tb_*.gd).
# Bảng số, công thức và chữ ở so/than-binh.json. Mỗi thần binh nằm chung bảng dang_cuoi, có thêm khóa "hai": [món thứ nhất, món thứ hai].
const XONG := ["kinh-loi", "vong-xuyen", "thuy-nguyet", "ho-thien"]     # thần binh đã có hình và cách đánh; món chưa xong thì không hiện ở đâu cả
const HE := {"kinh-loi": "loi", "vong-xuyen": "hon", "thuy-nguyet": "bang", "ho-thien": "cam"}   # nhóm màu của số sát thương và cảnh nhập
const MAU := {"kinh-loi": ["0c1a44", "1a469c", "3a86dc", "86ccf8", "f4fcff"], "vong-xuyen": ["2a2350", "5b4f9e", "d8652a", "f8a840", "fffbe6"], "thuy-nguyet": ["10244e", "2a5c9c", "5ea6dc", "a8dcf6", "effcff"], "ho-thien": ["2a1810", "5e3a24", "a06a34", "d8a850", "fff0c0"]}   # hạt văng khi trúng, tối tới sáng
static var bang := {}          # mã thần binh -> [món thứ nhất, món thứ hai]
static var cua := {}           # mã pháp bảo gốc -> mã thần binh nó nhập ra
static func la(ma: String) -> bool: return bang.has(ma)
static func gop(S: Dictionary, chu: Dictionary) -> void:
	var o: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://so/than-binh.json"))
	S["than_binh"] = o.luat; S["dang_goc"] = S.dang_cuoi.keys().filter(func(k): return not (S.dang_cuoi[k].get("hai") is Array) and not S.dang_cuoi[k].get("nghi", false)); bang.clear(); cua.clear()
	for k in XONG:
		S.dang_cuoi[k] = o.mon[k]; S.dang_cuoi[k]["phap_bao"] = o.mon[k].hai[0]; S.dang_cuoi[k]["cong_phap"] = ""; bang[k] = o.mon[k].hai
		for m in o.mon[k].hai: cua[m] = k
	for k in o.chu: if not chu.has(k): chu[k] = str(o.chu[k]).replace("{cap}", str(int(o.luat.cap_moi_mon))) if k != "than-binh.nang" else o.chu[k]

# ---------- LUẬT NHẬP ----------
# Hai pháp bảo là một đôi, cả hai đã hóa dạng cuối (dạng nào cũng được) và đủ cấp "cap_moi_mon" thì nhập được. Người chơi tự chọn nhập hay để sau. Mỗi ván "toi_da_moi_van" lần.
# Nhập xong: một ô trống ra, mọi chỉ số đã nâng của hai món cộng dồn, cấp lấy món cao hơn, hai món gốc không ra lại trên thẻ nữa.
static func doi_cua(ma: String) -> String:   # món kia trong đôi, rỗng là món này không có đôi
	if not cua.has(ma): return ""
	var h: Array = bang[cua[ma]]; return h[1] if h[0] == ma else h[0]
static func het_luot(v: Van) -> bool:   # ván này đã nhập đủ số lần
	var n := 0
	for w in v.bao: if w.has("ma2"): n += 1
	return n >= int(v.S.than_binh.toi_da_moi_van)
static func du(v: Van, w: Dictionary) -> bool: return w.dang != "" and not w.has("phan") and int(w.cap) >= int(v.S.than_binh.cap_moi_mon)
static func nhap_duoc(v: Van) -> Array:
	var ra := []
	if v.t < v.tb_sau or v.t < float(v.S.than_binh.som_nhat_giay) or het_luot(v): return ra
	for w in v.bao:
		if not du(v, w) or w.has("ma2") or not cua.has(w.ma) or bang[cua[w.ma]][0] != w.ma: continue
		var b := v.co_bao(doi_cua(w.ma))
		if not b.is_empty() and du(v, b): ra.append({"loai": "nhap", "ma": cua[w.ma], "bao": w.ma, "bao2": b.ma, "bac": 3, "moi": false, "cap": 0, "dong": []})
	return ra
static func nhap(v: Van, c: Dictionary) -> void:
	var a := v.co_bao(c.bao); var b := v.co_bao(c.bao2); var da: String = a.dang; var db: String = b.dang
	for k in b.phu: a.phu[k] = a.phu.get(k, 0.0) + b.phu[k]
	a.sat += b.sat; a.tia += b.tia; a.cap = maxi(a.cap, b.cap); a["quy"] = maxi(a.get("quy", 0), b.get("quy", 0))
	if b.get("tt", false) and not a.get("tt", false): a["tt"] = true; a["tt_ma"] = b.ma   # thần thông của món thứ hai cũng theo sang
	a["ma2"] = b.ma; a["cu"] = [da, db]; a.dang = c.ma; a.t = 0.3; a.s = {}; a["nl"] = v.S.dang_cuoi[c.ma].nhip_lon.get("cho_dau", 1.6)
	if v.S.dang_cuoi[c.ma].nhip_lon.has("nap"): a["nap"] = float(v.S.dang_cuoi[c.ma].nhip_lon.nap.can); a["nghi"] = float(a.nl)   # vừa nhập thì đã đầy sẵn: cho thấy cú đầu tiên ngay
	if not a.has("tt_ma"): a["tt_ma"] = a.ma
	for i in v.bao.size(): if is_same(v.bao[i], b): v.bao.remove_at(i); break
	v.ban_t = maxf(v.ban_t, 2.5); v.vay_moi(24, 300)
	if a.has("nap"): a["nghi"] = 0.25; v.bat_tu = maxf(v.bat_tu, 2.0)   # cảnh nhập vừa dứt là cú lớn đầu tiên giáng xuống ngay giữa bầy, đủ bốn nhịp
	else:
		v.sau_do(0.03, func(): v.dang_lon = true; v.quet(v.x, v.y, v.tam_quet_dang(), "tien-hoa", 0.6); v.dang_lon = false)   # dang_lon: xác tan dần, không chớp trắng cả bầy
		if v.S.tien_hoa.has("dot_khoe"): var dk: Dictionary = v.S.tien_hoa.dot_khoe; v.sau_do(dk.sau, func(): v.vay_moi(int(dk.so), dk.ban_kinh))
	v.ev("than-binh", {"ma": c.ma, "a": c.bao, "b": c.bao2, "da": da, "db": db}); v.hoan_the = 1.1; v.tb_tu = v.t
# Cú lớn nạp bằng hạ quái: con thường 1 phần, tinh anh nhiều hơn, tinh anh và trùm trúng đòn cũng nạp, thêm chút theo thời gian cho khỏi kẹt. Con chết vì chính cú lớn thì không tính.
static func nap_ha(v: Van, q: Quai) -> void:
	if q.nuot: return
	for w in v.bao: if w.has("ma2") and w.has("v") and w.v.D.nhip_lon.has("nap"): var x := 1.0 if q.bac == "" else float(w.v.D.nhip_lon.nap.tinh_anh); w["nap"] = w.get("nap", 0.0) + x; w["danh"] = w.get("danh", 0.0) + x
static func nap_trung(v: Van) -> void:
	for w in v.bao: if w.has("ma2") and w.has("v") and w.v.D.nhip_lon.has("nap") and v.t >= w.get("nap_t", 0.0): w["nap_t"] = v.t + 0.1; w["nap"] = w.get("nap", 0.0) + float(w.v.D.nhip_lon.nap.trung_manh); w["danh"] = w.get("danh", 0.0) + float(w.v.D.nhip_lon.nap.trung_manh)
# Vắng quái tới mấy thì "day_sau" giây cũng đầy: cú lớn luôn ra dưới 10 giây một lần. Đầy nhờ chờ chứ không nhờ đánh thì cú ấy yếu bớt (suc_cu)
static func qua_han(w: Dictionary) -> bool: return w.get("cho", 0.0) >= float(w.v.D.nhip_lon.get("nap", {}).get("day_sau", 1e9))
static func cho_than(w: Dictionary, dt: float) -> void: if w.has("ma2"): w["cho"] = w.get("cho", 0.0) + dt; w["nghi"] = w.get("nghi", 0.0) - dt   # đang hóa Cự Thần thì vẫn đếm giờ, thân vừa vỡ là cú lớn ra ngay
static func it_nhat(w: Dictionary) -> int: return 1 if qua_han(w) else int(w.v.D.nhip_lon.it_nhat)
static func suc_cu(w: Dictionary) -> float:   # gọi một lần lúc cú lớn bắt đầu
	var P: Dictionary = w.v.D.nhip_lon.get("nap", {}); var u := clampf(w.get("danh", 0.0) / maxf(1.0, 0.45 * float(P.get("can", 1.0))), 0.0, 1.0); w["danh"] = 0.0; w["cho"] = 0.0; return lerpf(float(P.get("vang", 1.0)), 1.0, u)
static func nap_day(v: Van, w: Dictionary, dt: float) -> float:   # đầy tới đâu, 0 tới 1; đầy và đã đủ quãng nghỉ thì cho cú lớn ra
	var P: Dictionary = w.v.D.nhip_lon.nap; w["nap"] = w.get("nap", 0.0) + float(P.moi_giay) * dt; w["nghi"] = w.get("nghi", 0.0) - dt; w["cho"] = w.get("cho", 0.0) + dt; TbQuet.vet_trum(v, w, dt)
	w.nap = maxf(w.nap, float(P.can) * w.cho / float(P.get("day_sau", 1e9)))
	var u := clampf(w.nap / float(P.can), 0.0, 1.0); w["nl"] = minf(w.get("nl", 0.0), 0.0) if u >= 1.0 and w.nghi <= 0.0 and not w.s.has("lon") else 5.0
	return u
static func kho(v: Van, k: String) -> float:   # đã nhập thì yêu tà đông và dữ hơn tới hết ván, tăng dần cho khỏi hẫng. Số ở "sau_nhap"
	if v.tb_tu < 0.0: return 1.0
	var o: Dictionary = v.S.than_binh.sau_nhap; return lerpf(1.0, float(o[k]), clampf((v.t - v.tb_tu) / maxf(0.1, float(o.dan_len_giay)), 0.0, 1.0))
static func uu_tien(v: Van, ma: String) -> float:   # đang mang món kia của đôi thì món này dễ ra hơn một chút
	var d := doi_cua(ma); return float(v.S.than_binh.uu_tien_doi) if not het_luot(v) and d != "" and not v.co_bao(d).is_empty() else 1.0
static func goi_hinh(k: String) -> void:   # bản web: vừa mang đủ đôi thì nhờ tải trước hình của món sẽ nhập ra, còn mấy phút nữa mới dùng tới
	var d: String = "than-binh_" + {"ho-thien": "bach-dien"}.get(k, k) + "_"
	for m: String in SL.hinh: if m.begins_with(d): Hinh.san_sang(m)
static func xem_doi(v: Van) -> void:   # vừa mang đủ một đôi thì báo, mỗi đôi một lần
	if het_luot(v): return
	for w in v.bao:
		if w.has("ma2") or not cua.has(w.ma): continue
		var k: String = cua[w.ma]; var b := v.co_bao(doi_cua(w.ma))
		if b.is_empty() or v.da_ghep.has(k) or hop_doi(v, w.ma) == "": continue   # món phân thân đang cầm thì để yên cho nó; ván này không nhập được nữa thì khỏi báo
		v.da_ghep[k] = true; goi_hinh(k); v.ev("du-doi", {"ra": k, "a": bang[k][0], "b": bang[k][1]})

# ---------- BƯỚC KẾ TIẾP ----------
# Gợi ý nhỏ cho người chơi: đang mang đủ một đôi thì còn thiếu đúng cái gì. Mỗi lúc chỉ một bước, ván này không nhập được nữa thì im.
static func con_duoc(v: Van, hai: Array) -> bool:   # hai món này còn hóa được cả không: đã hóa, đang có công pháp hợp, hay còn ô và còn công pháp để lấy
	var ds := []
	for m: String in hai:
		if not v.dang.has(m): return false   # món còn khóa ở hồ sơ mới
		var w := v.co_bao(m)
		if w.has("phan"): return false
		if w.get("dang", "") == "" and not v.hop_bao(m): ds.append(v.dang[m].keys().filter(func(c): return v._con_lay(c, v.phap.size(), "o_cong_phap")))
	if ds.any(func(x): return x.is_empty()): return false
	return ds.size() < 2 or int(v.S.canh_gioi[-1].o_cong_phap) - v.phap.size() > 1 or ds[0].any(func(c): return c in ds[1])
static func hop_doi(v: Van, ma: String) -> String:   # đang mang món kia của đôi và còn nhập được: trả về món kia
	var d := doi_cua(ma); return d if d != "" and not het_luot(v) and not v.co_bao(d).is_empty() and con_duoc(v, bang[cua[ma]]) else ""
static func doi_dang_mang(v: Van) -> String:   # đủ hai món thì trả về mã thần binh; mang hai đôi thì lấy đôi gần xong hơn
	var tot := ""; var diem := -1
	for w in v.bao:
		if not cua.has(w.ma) or w.has("ma2") or bang[cua[w.ma]][0] != w.ma or hop_doi(v, w.ma) == "": continue
		var b := v.co_bao(doi_cua(w.ma)); var k := int(w.cap) + int(b.cap) + (10 if w.dang != "" else 0) + (10 if b.dang != "" else 0)
		if k > diem: diem = k; tot = cua[w.ma]
	return tot
# loai: "phap" cần một công pháp (hai: hợp với cả hai món), "o" hết ô công pháp, "cap" nâng cấp, "gio" chờ tới giờ, "san" sẵn sàng. can: thẻ nào giúp được bước này
static func buoc(v: Van, the := []) -> Dictionary:
	var k := doi_dang_mang(v)
	if k == "": return {}
	var hai: Array = bang[k]; var thieu := hai.filter(func(m): return v.co_bao(m).dang == "" and not v.hop_bao(m))
	if not thieu.is_empty():
		var ds: Array = v.dang[thieu[0]].keys().filter(func(c): return v._con_lay(c, v.phap.size(), "o_cong_phap")); var chung := ds.filter(func(c): return thieu.size() > 1 and v.dang[thieu[1]].has(c)); var ca: String
		if not chung.is_empty(): ca = chung[0]   # một công pháp lo được cả hai món thì nêu nó
		else:
			var co := ds.filter(func(c): return the.any(func(q): return q.ma == c)); var them := ds.filter(func(c): return v.bao.any(func(b): return b.dang == "" and not b.ma in hai and v.dang[b.ma].has(c)))
			ca = (co if not co.is_empty() else (them if not them.is_empty() else ds))[0]   # đang có sẵn trên ba thẻ, rồi tới cái hợp thêm món khác, rồi tới cái đứng đầu
		return {"ra": k, "loai": "o" if v.phap.size() >= v.o_phap() else "phap", "ten": ca, "mon": thieu[0], "hai": not chung.is_empty(), "can": [ca]}
	var c1 := int(v.S.tien_hoa.cap_phap_bao); var c2 := int(v.S.than_binh.cap_moi_mon)
	for o in [hai.filter(func(m): return v.co_bao(m).dang == ""), hai.filter(func(m): return int(v.co_bao(m).cap) < c2)]:
		if not o.is_empty(): return {"ra": k, "loai": "cap", "mon": o[0], "hai": o.size() > 1, "cap": c1 if v.co_bao(o[0]).dang == "" else c2, "can": o}
	return {"ra": k, "loai": "gio" if v.t < float(v.S.than_binh.som_nhat_giay) else "san", "hai": true, "can": []}
static func dong_doi(v: Van, ma: String) -> Dictionary:   # món này với món kia của đôi, viết như một dòng công thức. Rỗng là không có đôi hay ván này không nhập được nữa
	var d := doi_cua(ma); if d == "" or het_luot(v): return {}
	var w := v.co_bao(d); var c := int(v.S.than_binh.cap_moi_mon); var co := not w.is_empty()
	if not con_duoc(v, bang[cua[ma]]) or (not co and not v._con_lay(d, v.bao.filter(func(q): return not q.has("phan")).size(), "o_phap_bao")): return {}
	var da: bool = co and w.dang != ""   # món kia đã hóa thì gọi đúng tên và hình đang nằm trong ô
	return {"loai": "dang-cuoi" if da else "phap-bao", "voi": w.dang if da else d, "ra": cua[ma], "tt": "co" if co else "can", "cap": int(w.cap) if co else 0, "con": maxi(1, c - int(w.cap)) if co else c, "doi": true}
static func them_dong(v: Van, c: Dictionary, ds: Array) -> Array:   # dòng đeo dưới thẻ: thẻ làm đủ đôi, hay món đã hóa (trước giờ để trống), thì nói về thần binh. Đang có công pháp hợp thì cách ấy vẫn gần hơn
	if c.loai != "bao" or c.get("phan", false) or (not ds.is_empty() and ds[0].tt == "co"): return ds
	var o := dong_doi(v, c.ma)
	if o.is_empty() or (o.tt != "co" and not ds.is_empty()) or (not c.moi and not ds.is_empty()): return ds
	return [o] + ds

static func da_gay(v: Van, w: Dictionary) -> float:   # đã gây trong ván, tính cả hai món gốc và dạng cũ
	var tong := 0.0; for k in [w.ma, w.dang, w.get("ma2", "")] + w.get("cu", []): if k != "": tong += v.thong_ke.get(k, 0.0)
	return tong

# ---------- CHIA VIỆC ----------
static func danh(v: Van, w: Dictionary, dt: float) -> void:
	match w.dang:
		"kinh-loi": TbLoiKiem.danh(v, w, dt)
		"vong-xuyen": TbDoHon.danh(v, w, dt)
		"thuy-nguyet": TbThuyNguyet.danh(v, w, dt)
		"ho-thien": TbHoLo.danh(v, w, dt)
static func cu_lon(v: Van, w: Dictionary) -> void:
	match w.dang:
		"kinh-loi": TbLoiKiem.cu_lon(v, w)
		"vong-xuyen": TbDoHon.cu_lon(v, w)
		"thuy-nguyet": TbThuyNguyet.cu_lon(v, w)
		"ho-thien": TbHoLo.cu_lon(v, w)
# Màu nhuộm cả mặt đất lúc có cú lớn: nước dâng kín, gương liền tấm, hay đêm tối của bản gọn. Shader nền lo, không tốn thêm lớp vẽ nào
const DEM := Color(0.031, 0.035, 0.086)
static func phu(tg: TheGioi) -> Color:
	var r := Color(0, 0, 0, 0)
	for w in tg.v.bao: if la(w.dang) and w.s.has("lon"):
		var L: Dictionary = w.s.lon; var t: float = L.t + (tg.a - 1.0) / 60.0; var c := Color(0, 0, 0, 0)
		match w.dang:
			"vong-xuyen": c = TbDoHon.phu(L, t)
			"thuy-nguyet": c = TbThuyNguyet.phu(L, t)
		if c.a <= 0.0 and L.has("toi_dat"):
			var a: float = L.toi_dat * clampf(t / 0.2, 0.0, 1.0)
			if L.has("no"): var x: float = t - L.no; a = lerpf(L.toi_dat, 0.22, clampf(x / 0.25, 0.0, 1.0)) * (1.0 - clampf((x - 0.4) / 0.4, 0.0, 1.0))
			c = Color(DEM, a)
		if c.a > r.a: r = c
	return r
static func ve_dat(tg: TheGioi, ci: CanvasItem) -> void:
	for w in tg.v.bao: match w.dang:
		"kinh-loi": TbLoiKiem.ve_dat(tg, ci, w)
		"vong-xuyen": TbDoHon.ve_dat(tg, ci, w)
		"thuy-nguyet": TbThuyNguyet.ve_dat(tg, ci, w)
		"ho-thien": TbHoLo.ve_dat(tg, ci, w)
static func xep_than(tg: TheGioi, w: Dictionary, them: Callable) -> void:   # các phần xếp lớp theo điểm chân: them(vật, x màn, y màn)
	match w.dang:
		"kinh-loi": TbLoiKiem.xep(tg, w, them)
		"vong-xuyen": TbDoHon.xep(tg, w, them)
		"thuy-nguyet": TbThuyNguyet.xep(tg, w, them)
		"ho-thien": TbHoLo.xep(tg, w, them)
static func ve_mot(tg: TheGioi, ci: CanvasItem, w: Dictionary, o: Dictionary) -> void:
	match w.dang:
		"kinh-loi": TbLoiKiem.ve_mot(tg, ci, o)
		"vong-xuyen": TbDoHon.ve_mot(tg, ci, w, o)
		"thuy-nguyet": TbThuyNguyet.ve_mot(tg, ci, w, o)
		"ho-thien": TbHoLo.ve_mot(tg, ci, w, o)
static func ve_tren(tg: TheGioi, ci: CanvasItem) -> void:
	for w in tg.v.bao: match w.dang:
		"kinh-loi": TbLoiKiem.ve_tren(tg, ci, w)
		"vong-xuyen": TbDoHon.ve_tren(tg, ci, w)
		"thuy-nguyet": TbThuyNguyet.ve_tren(tg, ci, w)
		"ho-thien": TbHoLo.ve_tren(tg, ci, w)
# Cảnh của cú lớn: đất tối dần lúc tụ, tối nhất lúc lặng; lúc giáng thì đất rung, sáng một nhịp quanh mũi kiếm, rồi trời sáng lại
static func canh(n: CanhLonNoi, e: Dictionary) -> void:
	var L: Dictionary = e.cho; var cho := func() -> Vector2: var g: Vector2 = L.get("g3", L.get("g", Vector2(n.v.x, n.v.y))); return Vector2(g.x, g.y * n.tg.D - 30.0)
	if e.get("nhip", "") == "lang":
		if not L.day: L["toi_dat"] = e.toi   # bản gọn: chỉ mặt đất tối đi, shader nền lo
		n.canh.p.canh["than-binh"] = {"dai": e.dai, "gio": "tran", "dong": [{"luc": 0.0, "toi": [e.toi if L.day else 0.0, 0.20]}]}   # tối và lặng ngay
	elif e.get("nhip", "") == "giang":   # chạm đất: khung mực, khựng, rồi chậm lại một nhịp cho thấy cả bầy bị nhấc lên, trời sáng dần
		var day: bool = L.day; n.tg.muc_in = 0.07 if day else 0.0   # không dừng, không làm chậm cả game: tay lái luôn trơn, chỉ hình của cú lớn tự chậm lại (TbQuet.nhip_hinh)
		n.canh.p.canh["than-binh-giang"] = {"dai": e.dai, "gio": "tran", "dong": [{"luc": 0.0, "rung": 1.0 if day else 0.6, "sang": ["cho", BaNhip.ba_mau(e.ma)[1], 700.0, 1.0 if day else 0.7, 0.9 if day else 0.5], "toi": [0.46 if day else 0.0, 0.15]}, {"luc": 0.4, "toi": [0.0, 0.5 if day else 0.4]}]}
		n.canh.chay(&"than-binh-giang", {"nguoi": n._nguoi, "cho": cho}); return
	else: n.canh.p.canh["than-binh"] = {"dai": e.dai, "gio": "tran", "dong": [{"luc": 0.0, "toi": [e.toi, 0.7]}, {"luc": e.luc, "rung": 0.62, "khung": 0.06, "sang": ["cho", BaNhip.ba_mau(e.ma)[1], 330.0, 0.8, 0.5]}, {"luc": e.luc + 0.55, "toi": [0.0, 0.8]}]}
	n.canh.chay(&"than-binh", {"nguoi": n._nguoi, "cho": cho})
static func ngam(tg: TheGioi) -> void:   # máy quay: nhích vào trong quãng lặng, bật ra lúc chạm đất
	tg.ngam = 1.0
	for w in tg.v.bao: if la(w.dang) and w.s.has("lon") and w.s.lon.has("K"): var L: Dictionary = w.s.lon; var c: float = L.K.lang; tg.ngam = 1.0 + (0.09 if L.day else 0.03) * smoothstep(0.15, c - 0.1, L.t) if L.t < c else 1.0
static func ve_so(tg: TheGioi, ci: CanvasItem) -> void:   # vẽ ở lớp số sát thương
	for w in tg.v.bao: if la(w.dang) and w.s.has("lon"): TbQuet.ve_so(tg, ci, w.s.lon, HE[w.dang])
