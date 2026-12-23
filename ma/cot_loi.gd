class_name CotLoi
extends RefCounted
# BA CỐT LÕI: viên châu (chau), thân Cự Thần (than), phân thân (phan). Luật ở đây, hình ở cot_loi_ve.gd.
# Số lấy ở so-lieu.json mục "cot_loi", thiếu mục đó thì dùng SO. van.gd chỉ gọi vào các hàm: khi_ha, buoc, tq, che, con_o, vao_cuoi.
const SO := {
	"bat": {"chau": true, "than": false, "phan": false},   # Mỗi nhân vật chỉ một cơ chế riêng, nhân vật đầu là viên châu; hai món kia để dành. Công tắc từng món: tắt món nào thì mọi thứ khác chạy như cũ
	"chau": {"can": [7, 11, 17, 26, 38, 52, 68, 86, 105, 125], "san": [4.0, 6.0, 7.5, 8.5, 9.0], "tinh_anh": 12, "cham": 0.1, "keo_dai": 4.0, "vao": 0.35, "ra": 0.3, "dong_it_nhat": 10, "cho_toi_da": 6.0, "cach": 1.1, "bot_hoi": 6.0, "nghich_can": 1.25},
	"than": {"sao": {"tinh-anh": 1, "boss": 2}, "moc": [3, 6, 9], "mau_moi_sao": 6, "keo_dai": 6.0, "len": 0.82, "quet": 1.1, "quet_xa": 280, "quet_it_nhat": 5, "quet_nghi": 0.9,
		"r_bep": [58, 66, 74, 84], "r_hat": [235, 255, 280, 310], "phan_bep": 1.3, "phan_hat": 1.0, "tinh_anh_bep": 0.18, "tinh_anh_hat": 0.07, "boss": 0.03, "giam": 0.85, "dong_it_nhat": 20, "cho_toi_da": 22.0,
		"r_cuoi": [330, 350, 380, 420], "cao": [230, 265, 300, 340]},
	"phan": {"tu_hang": 2, "cap_moi": 15.0, "cap_sau": 24.0, "xa": 215, "xa_doc": 330, "toc": 520, "tam_nhat": 130, "ve_sau": 14.0, "mau_do": 40, "nhap": 1.5, "suc": 0.55},
	"duong": {"kiem": ["truy-nguyet-cung", "tan-suong-kiem"], "hon": ["dan-hon-phuon", "thon-van-ho"], "loi": ["thiem-loi-an"], "hoa": ["co-dang-hoa"], "the": ["huyen-bang-phien", "kho-moc-chau"]},
	"gop": {"loi_choi": false, "than_thong": false, "dan_uy": false}}
const HANH := ["thuy", "moc", "hoa", "tho", "kim"]   # vòng tương sinh, nước trước kim sau
class Phan:   # phân thân: đủ các trường mà phần vẽ cần để đi theo nó như theo quái
	var x := 0.0
	var y := 0.0
	var px := 0.0
	var py := 0.0
	var gx := 0.0
	var gy := 0.0
	var nhin := 0         # phần vẽ: đang quay mặt về hướng nào
	var ra_cu := 0.0
	var ke := 0.0         # người chơi đứng yên che nhau với phân thân bao lâu rồi
	var tt := "hien"      # hien (tách ra), ngoi, luot, vang (vừa đỡ thay), nhap (nhập lại)
	var t := 0.0
	var tu := 0.0         # tự tu tới đâu trong cấp này
	var huong := 0
	var z := 0.0
	var ra := 0.0         # vừa ra đòn
var v: Van
var C: Dictionary
# viên châu
var hanh := 0             # đã đủ mấy hành
var nap := 0.0            # hành đang nạp được mấy phần
var vong := 0
var hanh_t := 0.0         # hành này nạp được bao lâu
var ngung_t := -1.0       # đang ngưng: đếm từ lúc mở
var ngung_so := 0
var day_t := 0.0
var vc := {}               # Bước vào châu: đang chạy tới đâu (vao_chau.gd), rỗng là đang ở ngoài
var vc_kh := -1; var vc_so := {}   # bảng số của nút theo hạng
var vc_tan := 99.0        # bước ra được bao lâu
var hut_t := 99.0         # bấm lúc chưa đầy được bao lâu
# thân Cự Thần
var sao := 0
var than_cho := 0         # mấy lần hiện thân còn nợ
var than_lan := 0
var than_cho_t := 0.0
var than_t := -1.0
var da_nhac := []
var tan_t := 9.0         # thân vỡ được bao lâu
var khep_t := 9.0        # châu khép được bao lâu
var than_ha := 0
var buoc_n := 0
var buoc_t := 0.0
var chan := [Vector2.ZERO, Vector2.ZERO]
# phân thân
var phan: Phan = null
var mon := {}             # pháp bảo của nó, cũng nằm trong v.bao
var do_roi := false       # đã đỡ thay một mạng
var dang_phan := false    # đang tính đòn của phân thân
var da_nhap := false
var tu_chon := false      # máy thử: tự chọn đường

func _init(v_: Van) -> void:
	v = v_; C = SO.duplicate(true); C["vao"] = VaoChau.SO.duplicate(true)
	var s: Dictionary = v.S.get("cot_loi", {})
	for k in s: if C.has(k) and s[k] is Dictionary: C[k].merge(s[k], true)
	if C.vao.bat: hanh = int(C.vao.dau_van)
func nut_tt() -> Dictionary: return {"hanh": hanh, "nap": nap, "trong": vc.t if VaoChau.an(v) else -1.0, "tan": vc_tan if vc.is_empty() else (vc.t - vc.ra if vc.pha == 2 else -1.0), "hut": hut_t if hut_t < 9 else -1.0, "day": day_t if hanh >= 5 else 0.0, "hang": v.canh_gioi}
func dong_goi() -> Dictionary: return {"hanh": hanh if vc.is_empty() else 5, "nap": nap, "vong": vong, "sao": sao, "cho": than_cho + (1 if than_t >= 0 and b_kieu != "dam" else 0), "lan": than_lan, "do": do_roi, "nhap": da_nhap, "mon": mon.get("ma", ""), "tu": phan.tu if phan else 0.0}
func mo_goi(d: Dictionary) -> void:
	hanh = d.hanh; nap = d.nap; vong = d.vong
	if C.bat.than: sao = d.sao; than_cho = d.cho; than_lan = d.lan
	if C.bat.phan:
		do_roi = d.do; da_nhap = d.nhap
		if d.mon != "" and not da_nhap: mon = v.co_bao(d.mon); mon["phan"] = true; _tach(); phan.tu = d.tu
	elif d.mon != "":   # ván dở của bản còn phân thân: món nó cầm không phải món người chơi chọn, cất đi cùng nó
		for i in range(v.bao.size() - 1, -1, -1): if v.bao[i].ma == d.mon: v.bao.remove_at(i)

# ---------- VIÊN CHÂU ----------
func cs_vong(ds: Array) -> float: return ds[mini(vong, ds.size() - 1)]
func dang_ngung() -> bool: return ngung_t >= 0
func vua_ngung() -> bool: return ngung_t >= 0 and ngung_t < 1.5
func tq() -> float:   # giờ bên ngoài chạy nhanh mấy phần
	if ngung_t < 0: return 1.0
	var H: Dictionary = C.chau
	if ngung_t < H.vao: return lerpf(1.0, H.cham, smoothstep(0.0, 1.0, ngung_t / H.vao))
	if ngung_t > H.keo_dai: return lerpf(H.cham, 1.0, clampf((ngung_t - H.keo_dai) / H.ra, 0, 1))
	return H.cham
func _nap(n: float) -> void:
	if hanh >= 5 or ngung_t >= 0 or not vc.is_empty(): return
	if VaoChau.bat(v): nap = minf(1.0, nap + n / VaoChau.can(v) * (1.0 + float(v.cs.get("hoi_luot", 0.0)))); return   # "chiêu hồi sớm" nay là châu đầy sớm
	nap = minf(1.0, nap + n / cs_vong(C.chau.can) / (float(C.chau.nghich_can) if co_nghich() else 1.0))   # đã có Ngược Dòng thì châu mở thưa đi chừng một phần năm
func _chau(dt: float) -> void:
	var H: Dictionary = C.chau
	if ngung_t >= 0:
		ngung_t += dt
		if ngung_t >= H.keo_dai + H.ra: _chau_dong()
		return
	if not vc.is_empty(): return
	hanh_t += dt; var nut := VaoChau.bat(v)
	if hanh < 5:
		if nut: _nap(float(C.vao.moi_giay) * dt * VaoChau.can(v))   # vắng quái thì châu vẫn tự đầy, chậm hơn
		if nap >= 1.0 and hanh_t >= (float(C.vao.san) if nut else cs_vong(H.san)):
			v.ev("chau-hanh", {"hanh": hanh, "x": v.x, "y": v.y}); hanh += 1; nap = 0.0; hanh_t = 0.0; day_t = 0.0
		return
	day_t += dt
	if nut: return   # đầy thì chờ bấm, không tự mở
	if than_t >= 0 or v.ban_t > 0.4 or v.thang_cho > 0 or day_t < 0.35 or tan_t < C.chau.cach + 1.3 or _ban_viec(): return   # đá còn đang đổ thì khoan mở, chừa chừng một giây giữa hai cảnh
	if (v.quanh(v.x, v.y, 330).size() >= H.dong_it_nhat or day_t > H.cho_toi_da) and co_hinh("chau"):
		ngung_t = 0.0; ngung_so = 0; vong += 1; v.ev("chau-mo", {"x": v.x, "y": v.y})
func _chau_dong() -> void:
	ngung_t = -1.0; hanh = 0; nap = 0.0; hanh_t = 0.0; khep_t = 0.0
	if co_nghich(): v.call("bot_hoi", float(C.chau.bot_hoi))   # châu khép thì trả bớt hồi cho Ngược Dòng
	v.ev("chau-dong", {"x": v.x, "y": v.y, "so": ngung_so})
	for q in v.quanh(v.x, v.y, 420): v.choang(q, 0.35)
	v.hut_ca_bai_sau(0.25)

# ---------- THÂN CỰ THẦN ----------
func bac() -> int: return clampi(than_lan - 1, 0, 3)
func dang_than() -> bool: return than_t >= 0
func bam_nut() -> bool:   # nút chiêu lúc đang là Cự Thần: xong bước đang dở thì quét tay. Trả về true là nút đã dùng ở đây
	if not dang_than(): return false
	if b_kieu == "buoc" and quet_cho <= 0.35: quet_nut = 1.2
	return true
func an_nguoi() -> bool: return than_t >= 0 or tan_t < 0.8   # thân vừa vỡ thì người còn khuất sau đá rơi
func than_di() -> bool: return than_t >= C.than.len and than_t < C.than.len + C.than.keo_dai
func _sao(q: Quai, n: int) -> void:
	for i in n:
		if sao >= 9: break
		sao += 1; v.ev("sao", {"x": q.x, "y": q.y, "so": sao, "tre": i * 0.18})
		if sao in C.than.moc: than_cho += 1; than_cho_t = 0.0
	v.tinh_chi_so()
func _than(dt: float) -> void:
	var T: Dictionary = C.than
	tan_t += dt; khep_t += dt
	if than_t < 0:
		if than_cho <= 0: return
		than_cho_t += dt
		if than_cho_t < 1.6 or khep_t < C.chau.cach or ngung_t >= 0 or v.ban_t > 0 or v.thang_cho > 0 or not v.kiep.is_empty() or _ban_viec(): return
		var so := v.quanh(v.x, v.y, 300).size()
		if (so >= T.dong_it_nhat or (than_cho_t > T.cho_toi_da and so >= 8) or da_nhap) and co_hinh("than"):
			than_cho -= 1; than_lan = 4 if da_nhap else than_lan + 1; than_t = 0.0; than_ha = 0; buoc_n = 0; quet_cho = 0.4
			b_kieu = "troi"; b_f = 0; b_t = TH_TROI[0]; b_st = 1; b_vao = Vector2.ZERO; var h := tay_lai if tay_lai.length() > 0.2 else Vector2.from_angle(v.goc); _doi_huong(Vector2(-1 if h.x < 0 else 1, 1), true)
			v.ev("than-hien", {"x": v.x, "y": v.y, "bac": bac()}); v.dat_quai(v.x, v.y, 120)
		return
	than_t += dt; quet_cho -= dt
	if b_kieu != "buoc": v.vx = 0.0; v.vy = 0.0
	match b_kieu:
		"troi":
			var f0 := b_f; var xong := _chay_khung(dt, TH_TROI)
			if f0 < 3 and b_f >= 3:   # đứng thẳng dậy: hất cả đám đang bám quanh ra
				var ch: float = v.cs.canh * v.cs.sat_thuong
				for q in v.quanh(b_O.x, b_O.y, 260): var u := 1 - Vector2(q.x - b_O.x, q.y - b_O.y).length() / 300.0; _hat(q, q.mau_max * (0.25 if q.bac == "" else 0.02) / ch, "than", 0, b_O, 0, Vector2.ZERO, {"kieu": "hat", "lau": 0.6, "cao": 60 + 60 * u, "xa": 100 + 90 * u, "quay": true, "dong": true, "tran": 260, "tiep": Giam.DAY})
			if xong: _ve_buoc(0.12)
		"buoc":
			if b_f == 0 and than_t >= T.len + T.keo_dai:   # hết giờ thì xong bước đang dở rồi mới giáng cú cuối
				b_kieu = "dam"; b_t = TH_DAM[0]; b_st = 1; var trai := 0; for q in v.quanh(b_O.x, b_O.y, 300): trai += 1 if q.x < b_O.x else -1
				_doi_huong(Vector2(-1 if (trai > 3 or (than_lat and trai >= -3)) else 1, 1), false, true); v.ev("than-the", {"x": b_O.x, "y": b_O.y}); return
			quet_nut -= dt
			if b_f == 0 and quet_cho <= 0 and (quet_nut > 0 or (tay_lai.length() <= 0.2 and v.quanh(b_O.x, b_O.y, T.quet_xa).size() >= T.quet_it_nhat)):   # đứng yên thì tự quét tay, đang đi mà bấm nút cũng quét
				quet_nut = 0.0
				b_kieu = "quet"; b_t = TH_QUET[0]; b_st = 1; _doi_huong([Vector2(0, 1), Vector2(-1 if than_lat else 1, 0), Vector2(-1 if than_lat else 1, 0), Vector2(0, -1), Vector2(0, -1)][than_hg], false, true); v.ev("than-the", {"x": b_O.x, "y": b_O.y}); return
			_buoc(dt)
		"quet":
			var f0 := b_f; var xong := _chay_khung(dt, TH_QUET)
			for f in range(f0 + 1, b_f + 1): if f >= 3 and f <= 6: _quet_trung([[125.0, 65.0], [65.0, 12.0], [12.0, -32.0], [-32.0, -75.0]][f - 3], f)
			if xong or (b_f >= 7 and tay_lai.length() > 0.2): quet_cho = T.quet_nghi; _ve_buoc(0.05)
		"dam":
			var f0 := b_f; var xong := _chay_khung(dt, TH_DAM)
			if f0 < 5 and b_f >= 5: buoc_n += 1; dam(b_O + b_d * SAI * 0.5 - _ben() * BE, T.r_bep[bac()] * 1.5, T.r_cuoi[bac()], 1.6, true)
			if xong: than_t = -1.0; tan_t = 0.0; b_f = 7; v.bat_tu = maxf(v.bat_tu, 1.0); v.ev("than-tan", {"x": b_O.x, "y": b_O.y, "so": than_ha, "bac": bac()})
const TH_TROI := [0.16, 0.13, 0.12, 0.12, 0.13, 0.16]
const TH_QUET := [0.10, 0.14, 0.24, 0.07, 0.065, 0.065, 0.085, 0.17, 0.13]   # vung ra sau thì chậm, quét thì nhanh, cuối tay thì dừng
const TH_DAM := [0.10, 0.12, 0.12, 0.30, 0.055, 0.10, 0.26, 0.20]            # nhấc chân lên cao, treo một nhịp, giáng xuống
var b_kieu := "buoc"
var quet_cho := 0.0
var quet_nut := 0.0      # vừa bấm nút, chờ xong bước
func _chay_khung(dt: float, th: Array) -> bool:   # chạy khung tại chỗ; true là hết
	b_t -= dt
	while b_t <= 0:
		if b_f + 1 >= th.size(): return true
		b_f += 1; b_t += th[b_f]
	return false
func _ve_buoc(giu: float) -> void: b_kieu = "buoc"; b_f = 0; b_t = giu
func _quet_trung(g: Array, f: int) -> void:   # bàn tay quét qua một góc: con trong góc đó bị hất theo chiều tay
	var T: Dictionary = C.than; var n0 := v.giet; var ch: float = v.cs.canh * v.cs.sat_thuong; var dau := -1.0 if than_lat else 1.0; var mat := b_d.angle()
	for q in v.quanh(b_O.x, b_O.y, T.quet_xa):
		if q.chet: continue
		var r := Vector2(q.x - b_O.x, q.y - b_O.y); var a := rad_to_deg(wrapf(r.angle() - mat, -PI, PI)) * dau
		if a > g[0] or a <= g[1] or r.length() < 20: continue
		var pt: float = T.quet; if q.bac == "boss": pt = T.boss * 0.8
		elif q.bac != "": pt = T.tinh_anh_hat
		var h := (r.normalized().rotated(-PI / 2 * dau) * 0.8 + r.normalized() * 0.6).normalized()
		_hat(q, q.mau_max * pt / ch, "than", 0, b_O, 0, h, {"kieu": "loi", "lau": 0.62, "cao": 95, "xa": 230, "quay": true, "dong": true, "tran": 260, "tiep": Giam.DAY})
	than_ha += v.giet - n0
	var g_ := deg_to_rad((g[0] + g[1]) / 2 * dau) + mat; v.ev("than-quet", {"x": b_O.x + cos(g_) * 165, "y": b_O.y + sin(g_) * 165, "g": g_ - PI / 2 * dau, "dau": f == 3, "f": f})
# ---------- ĐI BẰNG BƯỚC: chân trụ ghim một điểm trên đất, thân chỉ tiến lúc chân kia ở trên không, chạm đất thì khựng ----------
const TIEN := [0.0, 0.03, 0.10, 0.22, 0.36, 0.50, 0.66, 0.82, 0.94, 1.0, 1.0]                    # thân đã tiến bao nhiêu phần của một bước, theo khung
const THOI := [0.150, 0.085, 0.062, 0.060, 0.060, 0.060, 0.060, 0.060, 0.055, 0.080, 0.110]      # mỗi khung giữ bao lâu
const SAI := 120.0
const BE := 17.0
var tay_lai := Vector2.ZERO    # hướng tay lái lúc này
var b_vao := Vector2.ZERO
var b_f := 0               # khung 0..10
var b_t := 0.0
var b_st := 1              # chân trụ: -1 hay 1 theo hình
var b_d := Vector2(1, 0)   # hướng của bước
var b_tru := Vector2.ZERO  # chỗ chân trụ đang đứng, đứng yên suốt một bước
var b_O := Vector2.ZERO    # chỗ đặt hình thân, tính ngược từ chân trụ nên chân không bao giờ trượt
var than_hg := 2           # hàng hình: 0 xuống, 1 chéo xuống, 2 ngang, 3 chéo lên, 4 lên
var than_lat := false
func _ben() -> Vector2: return Vector2(-b_d.y, b_d.x) if than_lat else Vector2(b_d.y, -b_d.x)
func _goc(f: int) -> Vector2: return b_tru - b_d * SAI * (0.5 - TIEN[f]) - _ben() * b_st * BE
func _doi_huong(h: Vector2, dau := false, giu := false) -> void:   # chỉ đổi lúc thân đang đi qua ngay trên chân trụ: lúc đó xoay mà không ai phải trượt
	var g := roundf(h.angle() / (PI / 4)) * (PI / 4)
	if not dau and not giu: g = b_d.angle() + clampf(wrapf(g - b_d.angle(), -PI, PI), -PI / 2, PI / 2)
	var cu := b_O; b_d = Vector2.from_angle(g).snapped(Vector2(0.0001, 0.0001)); than_hg = clampi(int(round(rad_to_deg(atan2(absf(b_d.x), b_d.y)) / 45.0)), 0, 4)
	if absf(b_d.x) > 0.1: than_lat = b_d.x < 0
	if dau or giu: b_tru = (Vector2(v.x, v.y) if dau else cu) + b_d * SAI * 0.5 + _ben() * b_st * BE
	else:   # chọn chân nào của hình mới cho thân lệch ít nhất
		var a := _goc(b_f); b_st = -b_st; var b := _goc(b_f)
		if a.distance_to(cu) <= b.distance_to(cu): b_st = -b_st
	b_O = _goc(b_f)
func _con_dat(p: Vector2) -> bool: return p.x > 110 and p.x < v.map.W - 110 and p.y > 190 and p.y < v.map.H - 110
func _buoc(dt: float) -> void:
	var T: Dictionary = C.than
	if tay_lai.length() > 0.2: b_vao = tay_lai
	b_t -= dt
	while b_t <= 0:
		if b_f == 0 and (tay_lai.length() <= 0.2 or not _con_dat(b_O + b_d * SAI)):   # không lái thì đứng lặng; sát mép bản đồ thì xoay tại chỗ rồi mới đi
			b_t = 0.0001; b_O = _goc(0)
			if tay_lai.length() > 0.2 and _con_dat(b_O + tay_lai.normalized() * SAI): _doi_huong(tay_lai, false, true); b_t = 0.12; v.ev("than-the", {"x": b_O.x, "y": b_O.y})
			break
		b_f += 1
		if b_f > 10: b_tru = b_tru + b_d * SAI - _ben() * b_st * BE * 2; b_st = -b_st; b_f = 0
		b_t += THOI[b_f]
		if b_f == 5 and tay_lai.length() > 0.2: _doi_huong(tay_lai)
		b_O = _goc(b_f)
		if b_f == 1: v.ev("than-nhac", {"x": b_O.x, "y": b_O.y})
		if b_f == 9: buoc_n += 1; dam(b_tru + b_d * (SAI + 12) - _ben() * b_st * BE * 2, T.r_bep[bac()], T.r_hat[bac()], 1.0, false)
	for q in v.quanh(b_tru.x, b_tru.y, 70):   # quanh chân trụ thì trống: bàn chân luôn thấy rõ
		if q.chet or q.bac != "": continue
		var g := Vector2(q.x - b_tru.x, q.y - b_tru.y); var d := maxf(1, g.length()); g /= d; q.x += g.x * 210 * dt * (1.3 - d / 70); q.y += g.y * 210 * dt * (1.3 - d / 70)
	var o := b_O.lerp(_goc(mini(b_f + 1, 10)), 1 - clampf(b_t / THOI[b_f], 0, 1)) if b_f > 0 else b_O   # chỗ của mình và máy quay thì lướt êm giữa hai khung
	v.vx = (o.x - v.x) / maxf(dt, 0.001); v.vy = (o.y - v.y) / maxf(dt, 0.001); v.x = clampf(o.x, 120, v.map.W - 120); v.y = clampf(o.y, 200, v.map.H - 120)
func _hat(q: Quai, k: float, ma: String, d: float, p: Vector2, cm: int, h: Vector2, da: Dictionary) -> void:   # con đang lấy đà hay đang lao cũng bị hất: bỏ dở đòn của nó
	if q.bac == "" and q.tt != 0: q.tt = 0; q.z = 0.0; q.hoi_don = maxf(q.hoi_don, 1.2); q.danh_t = 0.0
	v.gay_lon(q, k, ma, d, p, cm, h, da)
func dam(p: Vector2, rb: float, rh: float, he: float, cuoi: bool) -> void:   # một cú giẫm. Ba vòng: dưới chân bẹp rồi vỡ bụi, vòng giữa văng đi rồi bò dậy, xa thì loạng choạng, con to thì khuỵu. Hình của các phản ứng ở ma/giam.gd (thay cho Giam.dam(), vì tầm ở đây đo theo mắt nhìn nghiêng)
	var T: Dictionary = C.than; var ds := v.quanh(p.x, p.y, rh * 1.4); var ch: float = v.cs.canh * v.cs.sat_thuong; var n0 := v.giet; var rv := rb + (rh - rb) * (0.75 if cuoi else 0.52); var m := 1.4 if cuoi else 1.0; var so := [0, 0, 0]
	for q in ds:
		if q.chet: continue
		var d := Vector2(q.x - p.x, (q.y - p.y) * 0.72).length()   # nhìn nghiêng nên tầm dọc phải dài hơn thì mắt mới thấy tròn
		if d > rh: continue
		var i := 0 if d < rb + q.r * 0.5 else (1 if d < rv else 2); so[i] += 1; var u := clampf((d - rb) / maxf(1, rh - rb), 0, 1)
		var pt: float = T.phan_bep if i == 0 else T.phan_hat * (1.0 - 0.45 * u); var da: Dictionary
		if q.bac == "boss": pt = T.boss
		elif q.bac != "": pt = T.tinh_anh_bep if i == 0 else T.tinh_anh_hat
		if Giam.la_to(q): da = {"kieu": "khuyu", "lau": [1.0, 0.8, 0.5][i] * (0.7 if q.bac == "boss" else 1.0), "sau": [1.0, 0.8, 0.45][i] * (0.6 if q.bac == "boss" else 1.0), "dong": true, "tran": 260}
		elif i == 0: da = {"kieu": "vo-bui", "lau": Giam.NAM, "dong": true, "tran": 260}
		elif i == 1: da = {"kieu": "hat", "lau": 0.5 + 0.22 * (1 - u), "cao": (56 + 100 * (1 - u)) * m, "xa": (84 + 96 * (1 - u)) * m, "quay": true, "tiep": Giam.DAY, "dong": true, "tran": 260}
		else: da = {"kieu": "loang", "lau": 0.62 + 0.25 * fposmod(q.id * 0.618, 1.0), "xa": 44.0 - 14.0 * u, "dong": true, "tran": 260}
		var k: float = q.mau_max * pt * he / ch
		if i == 0: _hat(q, k, "than", 0, p, 0, Vector2.ZERO, da)
		else: v.sau_do(d / 2100.0, func(): if not q.chet: var n1 := v.giet; _hat(q, k, "than", 0, p, 0, Vector2.ZERO, da); than_ha += v.giet - n1)
	v.ev("than-dam", {"x": p.x, "y": p.y, "r": rb, "rh": rh, "cuoi": cuoi, "chan": buoc_n % 2, "so": so[0] + so[1] + so[2], "bep": so[0]})
	than_ha += v.giet - n0

# ---------- PHÂN THÂN ----------
func con_o() -> bool:   # người chơi còn được cầm thêm pháp bảo không. Món của phân thân là món riêng, không chiếm ô nào
	var rieng := 0
	for b in v.bao: if not b.has("phan"): rieng += 1
	return rieng < v.o_bao()
func la_phan(nguon: String) -> bool: return not da_nhap and not mon.is_empty() and mon.has("phan") and (nguon == mon.ma or nguon == mon.dang)
func _sap() -> void:   # món của phân thân luôn nằm cuối, để ô thứ mấy của mình vẫn là thứ mấy
	for i in v.bao.size() - 1: if v.bao[i].has("phan"): var b = v.bao[i]; v.bao.remove_at(i); v.bao.append(b); return
func dang_giup() -> bool: return phan != null and phan.tt != "vang" and phan.tt != "nhap"
func ba_duong() -> Array:   # ba đường tu còn chọn được: món chưa ai cầm, chưa bị bỏ
	var ds := []
	for k in C.duong:
		for m in C.duong[k]:
			if v.co_bao(m).is_empty() and not v.cam.has(m) and v.S.phap_bao.has(m): ds.append([k, m]); break
	var ra := []
	while ra.size() < 3 and not ds.is_empty(): ra.append(ds.pop_at(v.R.randi_range(0, ds.size() - 1)))
	return ra
func co_nghich() -> bool: return v.has_method("bot_hoi") and v.S.nhan_vat.get("nghich", {}).get("bat", true)   # game đã lắp chiêu Ngược Dòng và đang bật
func dang_nguoc() -> bool: var g = v.get("ng"); return g is Dictionary and not g.is_empty()   # đang bị kéo về chỗ cũ
func _ban_viec() -> bool:   # đang thử thách nhịn đánh, hay thần binh đang ra cú lớn: châu và Cự Thần chờ, để mỗi lúc chỉ có một thứ lớn
	var im = v.get("tb_im"); return MvThu.nghi_danh(v.mv) or im != null and v.t < im + 1.0 or dang_nguoc()
const HINH := {"chau": ["chau_"], "than": ["cu-than", "dam_", "quet_gio", "buoc_bui"], "phan": ["phan-than_dat", "phan-than_ket-dan"]}
var _ds := {}
func co_hinh(n: String) -> bool:   # bản web tải hình dần: món nào chưa về đủ hình thì chờ, chưa bật
	if not _ds.has(n): _ds[n] = SL.hinh.keys().filter(func(m): return HINH[n].any(func(d): return m.begins_with(d)))
	var du := true
	for m in _ds[n]: du = Hinh.san_sang(m) and du
	return du
func mo_chon() -> bool:   # gọi lúc bày thẻ: vừa lên Kết Đan thì hỏi phân thân tu đường nào
	if not C.bat.phan or phan != null or da_nhap or v.canh_gioi < C.phan.tu_hang or not mon.is_empty() or not co_hinh("phan"): return false
	var ds := ba_duong()
	if ds.is_empty(): return false
	v.trang_thai = "the"
	v.the = {"kieu": "phan-than", "toi": 0, "ds": ds.map(func(d): return {"loai": "bao", "phan": true, "duong": d[0], "ma": d[1], "bac": 0, "moi": true, "cap": 1, "dong": [], "than_thong": ""})}
	v.ev("mo-the", {"kieu": "phan-than"}); return true
func chon(c: Dictionary) -> void:
	v.them_bao(c.ma); mon = v.bao[-1]; mon["phan"] = true; mon["duong"] = c.duong; _tach(); v.tinh_chi_so()
func _tach() -> void:
	phan = Phan.new(); phan.x = v.x; phan.y = v.y; phan.px = v.x; phan.py = v.y; phan.huong = v.huong
	_cho_ben()
	v.ev("phan-tach", {"x": v.x, "y": v.y})
	v.dat_quai(v.x, v.y, 190)   # dạt bầy quanh người ra một nhịp cho thấy rõ lúc tách làm hai
func _cho_ben() -> void:   # chỗ ngồi ngang bên phía sau lưng người chơi, để hai người ở cạnh nhau chứ không che nhau
	var g := 0.45 if cos(v.goc) < 0 else PI - 0.45; var xa_ := 118.0 if not dang_than() else 225.0   # người đang là Cự Thần thì ngồi hẳn ra ngoài thân
	if absf(v.x + cos(g) * xa_ - clampf(v.x + cos(g) * xa_, 120, v.map.W - 120)) > 20: g = PI - g
	phan.gx = clampf(v.x + cos(g) * xa_, 120, v.map.W - 120); phan.gy = clampf(v.y + sin(g) * xa_, 180, v.map.H - 120)
func _phan(dt: float) -> void:
	if phan == null: return
	var P: Dictionary = C.phan; var p := phan; _sap()
	p.px = p.x; p.py = p.y; p.t += dt; p.ra = maxf(0, p.ra - dt)
	match p.tt:
		"hien":
			var k := 1 - pow(1 - minf(1.0, p.t / 0.7), 3); p.x = lerpf(v.x, p.gx, k); p.y = lerpf(v.y, p.gy, k)
			if p.t >= 0.7: p.tt = "ngoi"; p.t = 0.0
		"vang":
			p.x = v.x; p.y = v.y; p.px = p.x; p.py = p.y
			if p.t > P.ve_sau: p.tt = "hien"; p.t = 0.0; _cho_ben(); v.ev("phan-tach", {"x": v.x, "y": v.y})
		"nhap":
			var k := clampf((p.t - 0.55) / (P.nhap - 0.55), 0, 1); k = k * k * (3 - 2 * k)
			p.x = lerpf(p.gx, v.x, k); p.y = lerpf(p.gy, v.y, k)
			if p.t >= P.nhap: _quy_nhat()
			return
		"luot":
			var d := Vector2(p.gx - p.x, p.gy - p.y); var l := d.length(); var b: float = P.toc * dt * clampf(minf(p.t * 5, l / 60.0), 0.25, 1.0)
			if l <= b + 2: p.x = p.gx; p.y = p.gy; p.tt = "ngoi"; p.t = 0.0
			else: p.x += d.x / l * b; p.y += d.y / l * b; p.huong = Van.huong_tu(d.x, d.y)
		"ngoi":
			if absf(p.x - v.x) > P.xa or absf(p.y - v.y) > P.xa_doc: _cho_moi()
			p.ke = p.ke + dt if absf(p.x - v.x) < (60 if not dang_than() else 135) and absf(p.y - v.y) < (175 if not dang_than() else 560) and (dang_than() or absf(v.vx) + absf(v.vy) < 40) else 0.0
			if p.ke > 0.6 and p.ra <= 0: p.ke = 0.0; _cho_ben(); p.tt = "luot"; p.t = 0.0   # đứng yên mà che nhau thì phân thân nhường chỗ
	if v.nhip_chan % 20 == 0:   # nhặt giúp linh khí quanh chỗ ngồi, gửi về cho người chơi
		for o in v.nhat: if o.tt == 2 and not o.goi and o.loai == "linh-khi" and absf(o.x - p.x) < P.tam_nhat and absf(o.y - p.y) < P.tam_nhat: v.goi_ve(o)
	if p.tt == "vang": return
	p.tu += dt / (P.cap_moi if mon.dang == "" else P.cap_sau)
	if p.tu >= 1.0: p.tu = 0.0; _len()
func _cho_moi() -> void:   # chỗ ngồi mới: phía trước mặt người chơi, gần bầy
	var h := Vector2(v.vx, v.vy); h = h.normalized() if h.length() > 40 else Vector2.from_angle(v.R.randf() * TAU)
	var g := Vector2(v.x, v.y) + h.rotated(v.R.randf_range(0.5, 0.9) * (1 if v.R.randf() < 0.5 else -1)) * ((135 if not dang_than() else 235) + 0.45 * Vector2(v.vx, v.vy).length())
	phan.gx = clampf(g.x, 120, v.map.W - 120); phan.gy = clampf(g.y, 180, v.map.H - 120); phan.tt = "luot"; phan.t = 0.0   # xa 135 + 0.45 lần tốc độ, đón đầu người đang chạy
func _len() -> void:   # tự tu lên một cấp, không hỏi thẻ
	var T: Dictionary = v.S.tien_hoa
	if mon.dang == "" and mon.cap >= T.cap_phap_bao:
		var ds: Dictionary = v.dang[mon.ma]; var ma: String = ds.values()[v.R.randi_range(0, ds.size() - 1)]
		for c in ds: if not v.co_phap(c).is_empty(): ma = ds[c]
		mon.dang = ma; mon.t = 0.3; mon.s = {}; mon["nl"] = 2.0; v.tinh_chi_so(); v.ev("phan-hoa", {"ma": ma, "x": phan.x, "y": phan.y}); return
	if mon.cap >= T.cap_toi_da_sau: return
	var c := {"loai": "bao", "ma": mon.ma, "cap": mon.cap + 1, "moi": false, "bac": 1, "hs": v.S.do_hiem.linh.he_so}
	v.chi_tiet(c); v.ap_the(c); v.ev("phan-len", {"cap": mon.cap, "x": phan.x, "y": phan.y})
func danh(w: Dictionary, dt: float) -> void:   # đòn của phân thân: mọi thứ tính từ chỗ nó ngồi
	if phan == null or phan.tt == "vang" or phan.tt == "nhap": return
	var t0: float = w.t; vao(); PhapBao.danh(v, w, dt, Vector2(phan.x, phan.y), 0.9999); NhipLon.chay(v, w, dt); ra()
	if w.t > t0 + 0.05: phan.ra = 0.45
var _cu := []
func vao() -> void: _cu.append([v.x, v.y, v.px, v.py, dang_phan]); if phan: v.x = phan.x; v.y = phan.y; v.px = phan.px; v.py = phan.py; dang_phan = true
func ra() -> void: var o: Array = _cu.pop_back(); v.x = o[0]; v.y = o[1]; v.px = o[2]; v.py = o[3]; dang_phan = o[4]
func boc(f: Callable) -> Callable:   # việc hẹn giờ do đòn của phân thân gọi ra thì lúc chạy cũng tính từ chỗ nó
	return func(): vao(); f.call(); ra()
func do_mang() -> void:   # luật thoát chết của Nguyên Anh vừa cứu: phân thân lao ra đỡ thay, vắng mặt một lúc
	if dang_giup(): do_roi = true; v.ev("phan-do", {"x": phan.x, "y": phan.y}); phan.tt = "vang"; phan.t = 0.0
func vao_cuoi() -> void:   # Kiếp Linh hạ xuống: gọi phân thân về
	if not C.bat.phan:   # chưa có phân thân: đủ ba sao thì hiện thân thêm một lần
		if C.bat.than and sao >= C.than.moc[0]: than_cho += 1; than_cho_t = 0.0
		return
	if phan == null or da_nhap: 
		if not da_nhap: _quy_nhat()
		return
	if phan.tt == "vang": phan.x = v.x + 120; phan.y = v.y
	phan.tt = "nhap"; phan.t = 0.0; phan.gx = phan.x; phan.gy = phan.y; v.ev("phan-ve", {"x": phan.x, "y": phan.y})
func _quy_nhat() -> void:
	da_nhap = true; phan = null
	if not mon.is_empty(): mon.erase("phan")
	sao = 9; than_cho = 1; than_cho_t = 0.0; than_lan = 3
	if ngung_t < 0: hanh = 5; day_t = 0.0
	v.tinh_chi_so(); v.hoi_mau(v.cs.mau * 0.5); v.ev("quy-nhat", {"x": v.x, "y": v.y})

# ---------- NỐI VỚI VAN ----------
func khi_ha(q: Quai) -> void:
	if v.dang_quet: return   # quái ngã vì sóng dọn sân của các cảnh lớn thì không tính
	if ngung_t >= 0: ngung_so += 1
	if C.bat.chau: _nap((1.0 if q.bac == "" else float(C.chau.tinh_anh)) if not VaoChau.bat(v) else (1.0 if q.bac == "" else VaoChau.can(v) * float(C.vao.tinh_anh)))
	if C.bat.than and q.bac != "" and q.ma != "kiep-linh": _sao(q, C.than.sao[q.bac])
func che(luong: float) -> float:   # giờ bên ngoài gần như đứng thì không ai đánh trúng được; thân đá thì chỉ xây xước
	if ngung_t >= 0 and tq() < 0.5: return 0.0
	if than_t >= 0: return luong * (1 - C.than.giam)
	return luong
func buoc(dt: float) -> void:
	if ngung_t >= 0 and dang_nguoc() and not v.get("ng").get("xong", true): v.get("ng")["mau"] = 0.0   # bấm lúc châu đang mở thì chỉ về chỗ cũ, không trả máu
	if C.bat.chau: _chau(dt)
	VaoChau.buoc(v, dt)
	if C.bat.than: _than(dt)
	if C.bat.phan: _phan(dt)
