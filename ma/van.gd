class_name Van
extends RefCounted
# LUẬT CHƠI. Không vẽ, không phát tiếng, chỉ tính; nhờ vậy máy tự chơi được để dò lỗi và cân số.
# Mọi con số lấy từ so-lieu.json (SL.so) và thong-so.json (SL.cg). Phần vẽ đọc trạng thái và danh sách su_kien.
const PHAM := ["pham", "linh", "tien", "than"]
var S: Dictionary
var CG: Dictionary
var hat := 1
var R := RandomNumberGenerator.new()
var cap_kiep := 1
var dk: Dictionary
var nua_rong := 480.0
var nua_cao := 510.0
var map: BanDo
var dang := {}               # pháp bảo -> {công pháp: dạng cuối}

var coi: CotLoi              # ba cốt lõi: viên châu, thân Cự Thần, phân thân
# người chơi
var x := 0.0
var y := 0.0
var px := 0.0
var py := 0.0
var vx := 0.0
var vy := 0.0
var goc := PI / 2
var huong := 0
var mau := 1.0
var bat_tu := 0.0
var yen := -1.0            # tới giờ này thì hết yên trong đài sen: không bị thương mà không nhấp nháy
var luot := {}               # đang lướt thì có dữ liệu
var luot_con := 1
var luot_hoi := 0.0
var nho := 0.0
var ng := {}                 # đang dùng chiêu Nghịch (nghich.gd)
var ng_vet: Array = []       # đường chạy 3 giây vừa rồi
var ng_so := {}              # số của chiêu theo hạng và hướng đang có
var ng_huong := ""           # hướng rẽ ở Nguyên Anh: "sau" hoặc "mau"
var ng_px := Vector2.ZERO
var ng_da := 0.0             # chạy được bao xa kể từ lần bóng giày lao thêm
var dt_ten := "dung"         # dáng: dung, luot, dau, guc, dot-pha
var dt_t := 0.0
var chay := false
var di_duoc := 0.0
var uy := 0.0
var cs := {}

var t := 0.0
var t_boss := 0.0
var cap := 1
var khi := 0.0
var can_khi := 5
var canh_gioi := 0
var da := 0
var da_tong := 0
var giet := 0
var ruong_mo := 0
var mua_da_den := 0.0       # Mưa linh thạch còn tới lúc nào
var mua_n := 0              # còn được mấy lần nổ tiền
var bao: Array[Dictionary] = []
var phap: Array[Dictionary] = []
var cam := {}
var doi := 2
var loai := 1
var quai: Array[Quai] = []
var dan: Array[Dictionary] = []
var dan_dich: Array[Dictionary] = []
var vung: Array[Dictionary] = []
var song: Array[Dictionary] = []     # vòng lan ra
var set_: Array[Dictionary] = []      # đòn báo trước
var nhat: Array[Dictionary] = []
var hen: Array[Dictionary] = []
var su_kien: Array[Dictionary] = []
var trang_thai := "choi"     # choi, the, thang, het
var cho_len := 0
var cho_ruong: Array[Dictionary] = []
var the := {}
var kiep := {}
var boss: Quai = null
var hen_q := 0
var ra_t := 0.0
var ma_q := 1
var dem_vua := 0          # đã ra bao nhiêu con thường kể từ con cỡ vừa trước
var mv: MoiVan               # mỗi ván mỗi khác, xem mv.gd
var nguoi := "thu-kiep-nhan" # ai đang chơi. Ba biến dưới chỉ có khi không phải kẻ gác bãi, xem nhan_vat.gd
var nv := {}                 # mục của người đó trong so/nhan-vat.json
var loi: LoiNguoi = null     # luật bẩm sinh
var chieu: ChieuNguoi = null # chiêu riêng ở nút
var q_cham: Quai = null      # con đang chạm vào người ở lần xét này
var dan_cham := false        # đang xét đạn chạm người
var mang_na := 0
var mang_chau := 0
var ket_qua := {}
var o_lai_t := 0.0
var o_lai_tong := 0.0
var thang := false
var hen_cuoi := false
var thong_ke := {}
var nhan_sat := {}
var he := 0
var he_t := 0.0
var da_don := {}
var LN := 1
var tran_he := 1.0           # máy yếu thì bớt số quái cùng lúc
var tran_so := 280.0         # trần số quái: máy tính và điện thoại khác nhau
var giot_t := 0.0
var kiem_khi_t := 0.8
var ho_the := 0.0            # đan hộ thể còn tới giây nào
var chuong_n := 0            # Chuông Hộ Thân đã đỡ mấy đòn trong lần che này
var hen_bay := 0
var khi_dat := 0.0            # linh khí đang nằm trên đất
var tu_khi_sau: float = SL.so.kinh_te.dan_tu_khi.tu_roi.tu_giay       # sớm nhất từ giây nào mới cho viên tụ khí kế tiếp
var the_lien := 0
var the_cuoi := -99.0
var dau := PackedInt32Array()
var sau := PackedInt32Array()
var nhip_chan := 0
var tam_nhat2 := 0.0

func _init(o := {}) -> void:
	S = SL.so
	CG = SL.cg
	hat = o.get("hat", 1)
	R.seed = hat
	cap_kiep = o.get("cap_kiep", 1)
	dk = S.thien_kiep_cap[cap_kiep - 1]
	mv = MoiVan.new(self, o.get("mv", {}))   # lịch quái riêng của ván, luật của trọng
	if mv.tuy.has("nguoi"): NhanVat.vao(self)   # người khác kẻ gác bãi: đè số riêng, dựng luật bẩm sinh và chiêu
	tran_so = S.lich_quai.tran_so_con_dien_thoai if o.get("dien_thoai", false) else S.lich_quai.tran_so_con
	dat_khung(o.get("rong", 960), o.get("cao", 540))
	map = BanDo.new(hat, S.ban_do, S.cong_phap.keys(), S.don_vi.he_so_doc, SL.hinh)
	for k in S.dang_cuoi:
		var d: Dictionary = S.dang_cuoi[k]
		if d.get("hai") is Array or d.get("nghi", false): continue   # nghi: dạng đang vẽ lại, tạm không ra thẻ và công thức; ván dở đang cầm nó vẫn chơi tiếp được
		if not dang.has(d.phap_bao): dang[d.phap_bao] = {}
		dang[d.phap_bao][d.cong_phap] = k
	x = map.W / 2.0; y = map.H / 2.0 + 40; px = x; py = y
	can_khi = tinh_can(1); mv.khoa_mon(self)   # món chưa mở thì không ra trong thẻ và công thức
	doi = int(S.len_cap.doi_the); loai = int(S.len_cap.loai_the)
	LN = int(ceil(map.W / 64.0))
	dau.resize(LN * LN); dau.fill(-1); sau.resize(1024); sau.fill(-1)
	coi = CotLoi.new(self)
	them_bao(S.nhan_vat.phap_bao_dau)
	tinh_chi_so()
	mau = cs.mau
	for i in 6: ra_quai("du-hon")
	if loi: NhanVat.vao_xong(self)

# ---------- LƯU VÁN DỞ: đủ để vào lại đúng chỗ, bầy quái thì gọi lứa mới ----------
const GIU := ["x", "y", "mau", "t", "t_boss", "cap", "khi", "can_khi", "canh_gioi", "da", "da_tong", "giet", "ruong_mo", "cam", "doi", "loai", "cho_len", "hen_q", "mang_na", "mang_chau", "hen_cuoi", "thong_ke", "da_don", "hen_bay", "ho_the", "da_ghep", "tu_khi_sau", "mua_da_den", "da_than", "tb_tu", "luot_con", "luot_hoi", "ng_huong"]
const BAN_LUU := 2   # bản đồ hay cách ghi ván đổi thì tăng số này, ván dở của bản cũ sẽ được bỏ êm
func bot_hoi(giay: float) -> void: if luot_con < 1: luot_hoi += giay   # né sát, viên châu khép: chiêu hồi sớm hơn
func tra_luot() -> void:   # né sát trả lại lượt lướt, hoặc bớt hồi chiêu
	if chieu: chieu.ne_sat(self); return   # người có chiêu riêng: né sát thì chiêu ấy hồi sớm
	if VaoChau.bat(self): VaoChau.ne_sat(self); Nghich.thua_the(self); return
	if Nghich.so(self).bat: bot_hoi(Nghich.so(self).ne_sat); Nghich.thua_the(self); return
	var toi: int = int(S.canh_gioi[2].kha_nang.so_lan_luot) if canh_gioi >= 2 else 1
	luot_con = mini(toi, luot_con + 1)
	if luot_con >= toi: luot_hoi = 0.0
func dong_goi() -> Dictionary:
	var d := {"ban": BAN_LUU, "hat": hat, "cap_kiep": cap_kiep, "bao": [], "phap": phap.duplicate(true), "mo": [], "mv": mv.dong_goi()}
	for k in GIU: d[k] = get(k)
	for b in bao: d.bao.append({"ma": b.ma, "cap": b.cap, "sat": b.sat, "phu": b.phu.duplicate(), "tia": b.tia, "dang": b.dang, "quy": b.get("quy", 0), "tt": b.get("tt", false)}.merged({"ma2": b.ma2, "tt_ma": b.tt_ma, "cu": b.cu, "nap": b.get("nap", 0.0), "lan": b.get("lan", 0)} if b.has("ma2") else {}))
	if loi: d["nv"] = NhanVat.dong_goi(self)
	for i in map.do_vat.size(): if not map.do_vat[i].con: d.mo.append(i)
	d["coi"] = coi.dong_goi()
	if boss != null and not boss.chet: d["boss"] = [boss.ma, boss.mau / boss.mau_max, boss.mau_max, boss.dau.has("mang")]
	return d
func mo_goi(d: Dictionary) -> void:
	for k in GIU: if d.has(k): set(k, d[k])
	px = x; py = y
	bao.clear(); phap.clear()
	for b in d.bao: them_bao(b.ma); bao[-1].merge(b, true)
	for f in d.phap: phap.append(f)
	if d.has("coi"): coi.mo_goi(d.coi)
	for i in d.mo: if i < map.do_vat.size(): map.do_vat[i].con = false
	mv.mo_goi(self, d.get("mv", {}))
	if loi and d.has("nv"): NhanVat.mo_goi(self, d.nv)
	tinh_chi_so(); mau = minf(d.mau, cs.mau); bat_tu = 2.0   # ván dở của bản cũ có thể đang nhiều máu hơn mức bây giờ
	quai.clear()
	for i in 14: ra_quai("du-hon")
	if d.has("boss"): boss_giang(d.boss[0]); mv.boss_lai(boss, d.boss); boss.mau = boss.mau_max * d.boss[1]

func tinh_can(c: int) -> int:
	var l: Dictionary = S.len_cap
	return int(round((l.nen + l.doc * (c - 1) + l.cong * (c - 1) * (c - 1)) * (l.cuoi.he_so if l.has("cuoi") and c >= l.cuoi.tu_cap else 1.0)))
var rong_man := 960.0
var cao_man := 540.0
func dat_khung(rong: float, cao: float) -> void:
	rong_man = rong; cao_man = cao
	# quái hiện ra theo khung chuẩn của bảng số, để đổi mức nhìn không làm ván dễ hay khó đi; nhìn xa hơn khung chuẩn thì lùi ra ngoài mép màn
	var ch: Array = S.lich_quai.get("khung_chuan", {}).get("may_tinh" if rong > cao else "dien_thoai", [rong, cao])
	nua_rong = clampf(maxf(rong, ch[0]) / 2, 300, 1000)
	nua_cao = clampf(maxf(cao, ch[1]) / 2 / S.don_vi.he_so_doc, 320, 1600)
func ev(k: String, o := {}) -> void:
	o["k"] = k
	if coi and coi.dang_phan: o["phan"] = true
	su_kien.append(o)
var nl_cuoi := -9.0         # lúc nhịp lớn gần nhất nổ, xem nhip_lon.gd
func sau_do(tre: float, f: Callable) -> void: hen.append({"t": tre, "f": coi.boc(f) if coi and coi.dang_phan else f})
func theo_phut(ds: Array) -> float:
	var ph := t / 60.0
	var i := mini(int(ph), ds.size() - 1)
	var j := mini(i + 1, ds.size() - 1)
	return lerpf(ds[i], ds[j], clampf(ph - i, 0, 1))
static func huong_tu(dx: float, dy: float) -> int:
	return posmod(int(round(atan2(dx, dy) / (PI / 4))), 8)   # 0 xuống, 1 xuống phải, 2 phải ... 7 xuống trái

# ---------- CHỈ SỐ ----------
func tinh_chi_so() -> void:
	var n: Dictionary = S.nhan_vat.chi_so
	var c := {"xuyen": 0.0, "ty_le_hon": 0.0, "ty_le_giot_mau": 0.0, "ty_le_nhay": 0.0, "luc_he": 0.0, "hoi_luot": 0.0, "ty_le_troi": 0.0, "thoi_gian": 1.0, "sat_thuong_theo_mau_mat": 0.0, "luc_kiem_khi": 0.0}
	c.merge(n, true)
	for f in phap:
		var d: Dictionary = S.cong_phap[f.ma]
		for k in d.moi_cap: _cong(c, n, k, d.moi_cap[k] * f.tong)
		for m in d.moc:
			if f.cap >= int(m):
				for k in d.moc[m]: _cong(c, n, k, d.moc[m][k])
	var ngh: bool = Nghich.so(self).bat
	for f in phap: for k in f.get("them", {}): _cong(c, n, k, f.them[k])
	lc = {}
	for k in S.loi_choi:
		var lo: Dictionary = S.loi_choi[k]
		var so := 0
		for b in bao: so += int(b.ma in lo.mon) + int(b.get("ma2", "") in lo.mon)
		for f in phap: if f.ma in lo.mon: so += 1
		if so >= 2: lc[k] = so; for a in lo.hai: _cong(c, n, a, lo.hai[a])
		if so >= 3: for a in lo.ba: _cong(c, n, a, lo.ba[a])
	for i in canh_gioi + 1:
		var g: Dictionary = S.canh_gioi[i]
		c.mau += g.mau
		c["canh"] = g.sat_thuong
		if g.kha_nang.has("toc_do_chay"): _cong(c, n, "toc_do_chay", g.kha_nang.toc_do_chay)
	if loi: loi.chi_so(self, c, n)
	if coi: c.mau += coi.sao * float(coi.C.than.mau_moi_sao)
	for b in bao:
		if b.ma == "dap-anh-hai" and ngh: _cong(c, n, "toc_do_chay", S.phap_bao["dap-anh-hai"].chay_nhanh + b.phu.get("toc_do_chay", 0.0))   # giày: bớt hồi đổi thành chạy nhanh
		elif b.ma == "dap-anh-hai": c.hoi_luot += S.phap_bao["dap-anh-hai"].giam_hoi_luot + b.phu.get("hoi_luot", 0.0)
	var tr: Dictionary = S.nhan_vat.tran
	for k in tr: c[k] = minf(c[k], tr[k])
	mv.chi_so(c); c.hoi_luot = minf(c.hoi_luot, Nghich.so(self).chan_hoi if ngh else 0.65)
	var cu: float = cs.mau if cs.has("mau") else c.mau
	cs = c
	if c.mau > cu: mau += c.mau - cu
	mau = minf(mau, c.mau)
	cm_mon = {}; tt = {}
	if theo_nhip.is_empty(): for k in S.chi_mang.theo_nhip: theo_nhip[k] = true
	for w in bao:
		w["v"] = PhapBao.tinh(self, w)
		cm_mon[w.v.ma] = minf(tr.ty_le_chi_mang, c.ty_le_chi_mang + w.phu.get("chi_mang", 0.0))
		if w.get("tt", false): tt[w.v.ma] = S.than_thong[w.get("tt_ma", w.ma)]
	KhoiChieu.xep(self)

func _cong(c: Dictionary, n: Dictionary, k: String, v: float) -> void:
	if k == "toc_do_chay" or k == "tam_nhat": c[k] += n[k] * v
	else: c[k] = c.get(k, 0.0) + v
func them_bao(ma: String) -> void:
	bao.append({"ma": ma, "cap": 1, "sat": 0.0, "phu": {}, "tia": 0, "dang": "", "t": 0.2, "s": {}})
func o_bao() -> int: return int(S.canh_gioi[canh_gioi].o_phap_bao)
func o_phap() -> int: return int(S.canh_gioi[canh_gioi].o_cong_phap)
func co_bao(ma: String) -> Dictionary:
	for b in bao: if b.ma == ma or b.get("ma2", "") == ma: return b   # ma2: món thứ hai đã nhập vào thần binh
	return {}
func co_phap(ma: String) -> Dictionary:
	for f in phap: if f.ma == ma: return f
	return {}

# ---------- TRA QUÁI ----------
var luoi_n := -1
func xep_luoi() -> void:
	luoi_n = quai.size()
	dau.fill(-1)
	if sau.size() < quai.size() + 64: sau.resize(quai.size() * 2 + 64)
	for i in quai.size():
		var q := quai[i]
		var k := clampi(int(q.y) >> 6, 0, LN - 1) * LN + clampi(int(q.x) >> 6, 0, LN - 1)
		sau[i] = dau[k]; dau[k] = i
func quanh(cx: float, cy: float, r: float) -> Array[Quai]:
	var ra: Array[Quai] = []
	var m := r + 46
	var x0 := clampi(int(cx - m) >> 6, 0, LN - 1)
	var x1 := clampi(int(cx + m) >> 6, 0, LN - 1)
	var sl := quai.size()
	for j in range(clampi(int(cy - m) >> 6, 0, LN - 1), clampi(int(cy + m) >> 6, 0, LN - 1) + 1):
		for i in range(j * LN + x0, j * LN + x1 + 1):
			var k := dau[i]
			while k >= 0:
				if k < sl:
					var q := quai[k]
					var dx := q.x - cx
					var dy := q.y - cy
					var rr := r + q.r
					if dx * dx + dy * dy < rr * rr and not q.chet: ra.append(q)
				k = sau[k]
	return ra
func quanh_doan(x0: float, y0: float, x1: float, y1: float, nr: float) -> Array[Quai]:
	var dx := x1 - x0
	var dy := y1 - y0
	var l2 := maxf(dx * dx + dy * dy, 1.0)
	var ra: Array[Quai] = []
	for q in quanh((x0 + x1) / 2, (y0 + y1) / 2, sqrt(l2) / 2 + nr):
		var k := clampf(((q.x - x0) * dx + (q.y - y0) * dy) / l2, 0, 1)
		var ax := q.x - x0 - dx * k
		var ay := q.y - y0 - dy * k
		var r := nr + q.r
		if ax * ax + ay * ay < r * r: ra.append(q)
	return ra
# Con gần nhất trong tầm. Duyệt thẳng trên lưới, không lập danh sách: ngó chín ô giữa trước để biết con gần nhất cách chừng nào, rồi bỏ qua mọi ô xa hơn thế. Kết quả đúng như duyệt hết.
func gan_nhat(cx: float, cy: float, r: float, bo := []) -> Quai:
	var m := r + 46
	var x0 := clampi(int(cx - m) >> 6, 0, LN - 1); var x1 := clampi(int(cx + m) >> 6, 0, LN - 1)
	var y0 := clampi(int(cy - m) >> 6, 0, LN - 1); var y1 := clampi(int(cy + m) >> 6, 0, LN - 1)
	var g: Quai = null
	var b := 1e12
	var sl := quai.size(); var co_bo := not bo.is_empty()
	if x1 - x0 > 3 or y1 - y0 > 3:
		var u := int(cx) >> 6; var w := int(cy) >> 6
		for j in range(maxi(y0, w - 1), mini(y1, w + 1) + 1):
			for i in range(j * LN + maxi(x0, u - 1), j * LN + mini(x1, u + 1) + 1):
				var k := dau[i]
				while k >= 0:
					if k < sl:
						var q := quai[k]
						var dx := q.x - cx; var dy := q.y - cy; var d := dx * dx + dy * dy
						if d < b and not q.chet and d < (r + q.r) * (r + q.r) and not (co_bo and bo.has(q.id)): b = d
					k = sau[k]
		if b < 1e12:   # thu vùng tìm lại: con gần hơn chỉ có thể nằm trong tầm này (dôi 80 vì quái đã nhích từ lúc xếp lưới)
			var t_ := sqrt(b) + 80.0; b += 0.000001
			x0 = maxi(x0, int(cx - t_) >> 6); x1 = mini(x1, int(cx + t_) >> 6); y0 = maxi(y0, int(cy - t_) >> 6); y1 = mini(y1, int(cy + t_) >> 6)
	for j in range(y0, y1 + 1):
		for i in range(j * LN + x0, j * LN + x1 + 1):
			var k := dau[i]
			while k >= 0:
				if k < sl:
					var q := quai[k]
					var dx := q.x - cx; var dy := q.y - cy; var d := dx * dx + dy * dy
					if d < b and not q.chet and d < (r + q.r) * (r + q.r) and not (co_bo and bo.has(q.id)): b = d; g = q
				k = sau[k]
	return g
var nhin := Vector2(290, 560)   # nửa bề ngang, nửa bề dọc của phần đất đang thấy; the_gioi.gd ghi lại theo màn thật
var nhin_g := Vector2.INF       # giữa phần đất đang thấy (sát mép bản đồ thì không phải chỗ người đứng)
func kep(p: Vector2, le_: float) -> Vector2:   # kéo tâm cú lớn vào hẳn trong màn
	var c := Vector2(x, y) if nhin_g == Vector2.INF else nhin_g; var h := (nhin - Vector2(le_, le_)).max(Vector2(20, 20)); return p.clamp(c - h, c + h)
func dong_nhat(cx: float, cy: float, r: float) -> Quai:   # con đứng giữa chỗ đông nhất trong tầm, phải nằm trong tầm mắt: đánh ngoài mép màn thì người chơi không thấy gì
	var c := Vector2(x, y) if nhin_g == Vector2.INF else nhin_g
	var ds: Array[Quai] = []; var xs := PackedFloat64Array(); var ys := PackedFloat64Array()
	var lx := nhin.x - 45; var ly := nhin.y - 90; var m := r + 46; var sl := quai.size()
	var x0 := clampi(int(maxf(cx - m, c.x - lx - 46)) >> 6, 0, LN - 1); var x1 := clampi(int(minf(cx + m, c.x + lx + 46)) >> 6, 0, LN - 1)   # chỉ duyệt phần lưới vừa trong tầm vừa trong màn
	for j in range(clampi(int(maxf(cy - m, c.y - ly - 46)) >> 6, 0, LN - 1), clampi(int(minf(cy + m, c.y + ly + 46)) >> 6, 0, LN - 1) + 1):
		for i in range(j * LN + x0, j * LN + x1 + 1):
			var k := dau[i]
			while k >= 0:
				if k < sl:
					var q := quai[k]; var qx := q.x; var qy := q.y
					if absf(qx - c.x) < lx and absf(qy - c.y) < ly and not q.chet and (qx - cx) * (qx - cx) + (qy - cy) * (qy - cy) < (r + q.r) * (r + q.r): ds.append(q); xs.append(qx); ys.append(qy)
				k = sau[k]
	if ds.is_empty(): return null
	var g := ds[0]
	var b := -1
	for i in mini(8, ds.size()):
		var u := R.randi_range(0, ds.size() - 1)
		var q := ds[u]; var qx := xs[u]; var qy := ys[u]
		var n := 6 if q.bac != "" else 0
		for w in xs.size(): if absf(xs[w] - qx) + absf(ys[w] - qy) < 110: n += 1
		if n > b: b = n; g = q
	return g

# ---------- GÂY SÁT THƯƠNG ----------
# day: đẩy lùi bao xa, tu: đẩy từ đâu, phu: đòn phụ không kích thêm hiệu ứng khác
func gay(q: Quai, luong: float, nguon: String, day := 0.0, tu := Vector2.INF, phu := false) -> void:
	if q.chet: return
	if q.che_t > t: luong *= QuaiMoi.chiu(self, q, tu) if q.kieu == "moi" else QuaiMoi.che(self)
	var d: float = luong * cs.canh * cs.sat_thuong * (1 + cs.sat_thuong_theo_mau_mat * (1 - mau / cs.mau))
	if coi.la_phan(nguon): d *= coi.C.phan.suc   # phân thân đánh nhẹ hơn mình
	if cs.luc_he > 0 and not phu:
		var h: Dictionary = S.cong_phap["ngu-hanh-quyet"].he
		if he == 0: d *= 1 + h.kim.sat_thuong * cs.luc_he
		elif he == 2: cham(q, 1 - minf(0.6, h.thuy.lam_cham * cs.luc_he), 1.0)
		elif he == 3: d *= 1 + h.hoa.sat_thuong * cs.luc_he
	d *= R.randf_range(0.93, 1.07)
	if cs.get("thua_the", 0.0) > 0 and t < thua_t: d *= 1 + cs.thua_the
	var cm := false
	if not phu:
		if ep_cm < 0 and theo_nhip.has(nguon): d *= 1 + ty_le_cm(nguon) * (cs.nhan_chi_mang - 1)
		else:
			cm = ep_cm == 1 if ep_cm >= 0 else R.randf() < ty_le_cm(nguon)
			if cm: d *= cs.nhan_chi_mang; dem_cm += 1
		if tt.has(nguon): than_thong_trung(q, nguon, cm, luong)
	var chi := cm
	if VaoChau.dang_gay: d = VaoChau.chan(self, q, d)   # loạt đòn của viên châu: sát thương thật, chỉ chặn để trùm đầy máu không gục trong một lần bấm
	elif q.d.has("giu_nhip"):   # boss: mỗi giây chỉ mất tối đa một phần máu, đánh lâu thì yếu dần
		var gn: Dictionary = q.d.giu_nhip
		var tran_: float = gn.tran_moi_giay * q.mau_max
		if q.du < 0: q.du = tran_; q.du_t = t; q.ra_t = t
		q.du = minf(tran_, q.du + (t - q.du_t) * tran_); q.du_t = t
		d *= 1 + maxf(0, t - q.ra_t - gn.yeu_dan_sau) * gn.yeu_dan_moi_giay
		d = minf(d, q.du); q.du -= d
	q.mau -= d
	if q.bac != "": ThanBinh.nap_trung(self)
	if q.chop_hoi <= 0 and not dang_lon:
		q.chop_cm = cm; q.chop = CG.don_danh.chop_trang; q.chop_hoi = CG.don_danh.chop_cach_toi_thieu
	q.rung = CG.don_danh.rung_quai_keo_dai
	gay_tu = Vector2(x, y) if tu == Vector2.INF else tu
	if not dang_lon and q.bac != "boss":   # cộng dồn máu vừa mất, nguội dần: nhiều nhát nhỏ liền nhau cũng làm quái khựng, nảy như một nhát lớn
		q.mm = q.mm * maxf(0.0, 1.0 - (t - q.mm_t) / KHUNG_NGUOI) + d; q.mm_t = t; q.mm_v = q.mm
		if t > q.giat_t and q.mm > q.mau_max * 0.04: q.giat_t = t + 0.5; q.mm = 0.0; choang(q, 0.07)
	thong_ke[nguon] = thong_ke.get(nguon, 0.0) + d
	if dang_lon: dem_lon += d
	elif not tl.is_empty() and tl.has(nguon): KhoiChieu.dem(self, nguon, "trung")
	if day > 0 and q.day > 0:
		var g := Vector2(x, y) if tu == Vector2.INF else tu
		var a := atan2(q.y - g.y, q.x - g.x)
		var f: float = day * q.day * 9.0
		q.kx += cos(a) * f; q.ky += sin(a) * f
	if d >= 0.5 and not im_so: ev("trung", {"q": q, "so": d, "n": nguon, "chi": chi, "lon": dang_lon})
	if not phu:
		if cs.ty_le_troi > 0 and R.randf() < cs.ty_le_troi * float(S.cong_phap["cam-che"].get("net_he_so", 5.0)):
			var tr: Dictionary = S.cong_phap["cam-che"].troi
			CongPhapMoi.dan_net(self, q, float(tr.get("khoa_lau", 6.0)) * (tr.voi_boss if q.bac == "boss" else (tr.voi_tinh_anh if q.bac != "" else 1.0)))
		if cs.ty_le_giot_mau > 0 and t >= giot_t and R.randf() < cs.ty_le_giot_mau:
			var gm: Dictionary = S.cong_phap["hoi-xuan"].giot_mau
			giot_t = t + gm.cach_nhau; CongPhapMoi.them_mam(self, q.x, q.y, gm.hoi)
		if cs.ty_le_nhay > 0 and R.randf() < cs.ty_le_nhay:
			CongPhapMoi.tich_nhan(self, luong * S.cong_phap["loi-dao"].nhay.phan_sat_thuong)
	if q.bua and not phu: CongPhapMoi.lien_luy(self, q, luong)
	if q.mau <= 0 and not q.chet: CongPhapMoi.guc(self, q, cm); ha(q, nguon)
const KHUNG_NGUOI := 0.9
var dem_cm := 0
var im_so := false         # đòn sém phụ: mất máu mà không nhảy số
var den_keu := -9.0        # hoa đăng chạm con nào thì ngân một tiếng, không ngân dồn
var gay_tu := Vector2.ZERO  # đòn đang tính đánh từ đâu tới
var hx := 0.0               # Hồi Xuân: máu gom lại, năm giây trả một nhịp
var hx_t := 0.0
var cpm := {}               # trạng thái bộ công pháp vẽ lại (cong_phap_moi.gd)
var hon_dem := 0            # Luyện Hồn: đủ mười hồn thì cả đàn cùng lao
var dang_lon := false      # đang tính sát thương của cú lớn: quái không chớp trắng cả bầy
var dem_lon := 0.0
var co_kho: Array = []      # Kim nhật quỹ: cỏ mọc sau bóng kim, chỉ để nhìn (nhat_quy.gd)
var bong_dem := 0           # Bóng phản chủ: mấy cái bóng đang giật dậy vì đòn thường
var moc := {}               # mã dạng: những thứ mọc trên sân (mầm cây)
var pu: Array = []          # quái đang phản ứng với cú lớn
var tl := {}                # mã dạng: món đang tích lũy (khoi_chieu.gd)
var dau_ds := {}            # mã dạng: các con đang mang dấu
var lua_ds: Array = []      # các con đang cháy
var da_lon := {}            # phản ứng của cú lớn đang tính, tâm và hướng của nó
var da_g := Vector2.ZERO
var da_h := Vector2.ZERO
func gay_lon(q: Quai, luong: float, ma: String, day: float, tu: Vector2, cm := -1, huong := Vector2.ZERO, da := {}) -> void:   # mọi cú lớn đánh qua đây. da: phản ứng riêng của nhịp này
	if q.chet: return
	ep_cm = cm; dang_lon = true; da_lon = da if not da.is_empty() else PhanUng.cua(self, ma); da_g = tu; da_h = huong
	gay(q, luong, ma, day if da_lon.is_empty() else day * 0.4, tu)
	if not q.chet and not da_lon.is_empty(): PhanUng.dat(self, q, tu, huong, not da.is_empty())
	dang_lon = false; ep_cm = -1; da_lon = {}
var theo_nhip := {}        # món đánh theo nhịp: không quay từng cú, nhân sẵn mức trung bình
func ty_le_cm(nguon: String) -> float: return 1.0 if t < mv.ne.den else cm_mon.get(nguon, cs.ty_le_chi_mang)
func than_thong_trung(q: Quai, nguon: String, cm: bool, luong: float) -> void:
	var z: Dictionary = tt[nguon]
	if t < tt_t.get(nguon, 0.0): return
	match z.ma:
		"kiem-khi":
			if not cm: return
			tt_t[nguon] = t + z.cach_nhau; PhapBao.ban_kiem_khi(self, atan2(q.y - y, q.x - x))
		"hut-sinh": tt_t[nguon] = t + z.cach_nhau; hoi_mau(z.hoi)
		"loi-kiep":
			if R.randf() > z.ty_le: return
			if not co_phap("loi-dao").is_empty(): CongPhapMoi.tich_nhan(self, luong * S.cong_phap["loi-dao"].nhay.phan_sat_thuong); return
			var n: Dictionary = S.cong_phap["loi-dao"].nhay
			var b := gan_nhat(q.x, q.y, n.tam, [q.id])
			if b: ev("set-nhay", {"ds": [Vector2(q.x, q.y), Vector2(b.x, b.y)], "n": "loi-dao"}); gay(b, luong * n.phan_sat_thuong, "loi-dao", 0, Vector2.INF, true)
func gay_vung(cx: float, cy: float, r: float, luong: float, nguon: String, day := 0.0, phu := false) -> int:
	var ds := quanh(cx, cy, r)
	for q in ds: gay(q, luong, nguon, day, Vector2(cx, cy), phu)
	return ds.size()
func cham(q: Quai, f: float, lau: float) -> void:
	if q.bac == "boss": f = 1 - (1 - f) * S.cong_phap["cam-che"].lam_cham_boss
	if f < q.cham_f or q.cham_t <= 0: q.cham_f = f
	q.cham_t = maxf(q.cham_t, lau)
func choang(q: Quai, lau: float) -> void:
	q.troi_t = maxf(q.troi_t, lau * (0.15 if q.bac == "boss" else (0.5 if q.bac != "" else 1.0)))
func hoi_mau(m: float) -> void:
	if mau > 0: mau = minf(cs.mau, mau + m)

func ha(q: Quai, nguon: String) -> void:
	if mv.chua_chet(self, q): return   # trọng thứ tám: boss đứng dậy một lần
	var K: Dictionary = S.kinh_te
	q.chet = true; giet += 1; co_chet = true; ThanBinh.nap_ha(self, q)
	coi.khi_ha(q)
	if q.kieu == "moi": QuaiMoi.guc(self, q)
	ChieuB.guc(self, q, nguon)
	if not tl.is_empty():
		ChieuLon.co_con_guc(self, q, nguon)
		if not dang_lon and tl.has(nguon): KhoiChieu.dem(self, nguon, "giet")
	mv.giet(self, q, nguon)
	if loi: loi.giet(self, q, nguon)
	ev("giet", {"q": q, "n": nguon, "lon": dang_lon, "da": da_lon, "g": gay_tu if da_lon.is_empty() else da_g, "huong": da_h})
	var lk: float = mv.tron(self, q.d.linh_khi * theo_phut(S.lich_quai.he_so_linh_khi))
	if dang_quet:
		lk *= S.canh_lon.quet.linh_khi
		if lk < 1: lk = 1.0 if R.randf() < lk else 0.0
		if R.randf() < S.canh_lon.quet.ty_le_linh_thach: roi("linh-thach", q.x, q.y, 1)
	if q.kieu != "moi" or QuaiMoi.roi_theo_bac(self, q): roi_theo_bac(q, round(lk) if q.d.linh_khi > 0 and lk > 0 else 0.0)
	if q.bac == "":
		if R.randf() < K.dan_duoc.ty_le_roi: roi("dan-duoc", q.x, q.y, 1)
		if R.randf() < K.dan_ho_the.ty_le_roi: roi("dan-ho-the", q.x, q.y, 1)
		if R.randf() < K.dan_tu_khi.ty_le_roi: roi("dan-tu-khi", q.x, q.y, 1)
		if K.has("mua_linh_thach") and t > mua_da_den and R.randf() < K.mua_linh_thach.ty_le_roi: roi("mua-linh-thach", q.x, q.y, 1)
		if t < mua_da_den and mua_n > 0: mua_n -= 1; roi("linh-thach", q.x, q.y, int(K.mua_linh_thach.moi_con)); nhat[-1].goi = true
	if q.bac == "" and khi_dat > can_khi * K.dan_tu_khi.tu_roi.gap and t > tu_khi_sau and absf(q.x - x) + absf(q.y - y) < K.dan_tu_khi.tu_roi.trong_tam:   # linh khí bỏ lại sau lưng nhiều quá thì cho một viên tụ khí ngay gần
		tu_khi_sau = t + K.dan_tu_khi.tu_roi.cach_nhau; roi("dan-tu-khi", q.x, q.y, 1)
	if boss == q:
		boss = null; ev("boss-xong", {"ma": q.ma})
		bat_tu = maxf(bat_tu, S.canh_lon.boss_guc.bat_tu); ban_t = 3.5
		sau_do(0.75, func(): quet(q.x, q.y, 1500 if q.ma == "kiep-linh" else S.canh_lon.boss_guc.quet_ban_kinh, "boss-guc")); hut_ca_bai(); hut_ca_bai_sau(1.5 if q.ma == "kiep-linh" else 2.2)
	if dk.hon_day > 0 and q.bac == "" and q.ma != "du-hon" and R.randf() < dk.hon_day: ra_quai("du-hon", q.x, q.y)
	if cs.ty_le_hon > 0 and nguon != "luyen-hon" and dan.size() < 220 and R.randf() < cs.ty_le_hon:
		var h: Dictionary = S.cong_phap["luyen-hon"].hon
		var b := gan_nhat(q.x, q.y, h.tam, [q.id])
		if b: CongPhapMoi.them_hon(self, q, minf(q.mau_max, h.tran_mau_tinh * theo_phut(S.lich_quai.he_so_mau) * 3) * h.phan_mau_quai * float(h.get("hon_he_so", 1.25)) * (1 + cs.get("luc_hon", 0.0)) / (cs.canh * cs.sat_thuong))
	for w in bao: if w.dang == "hoa-dang-tien-hon": ClHoaDang.guc(self, w, q, nguon)
	var hk: Dictionary = S.dang_cuoi[nguon].get("hon_khi_giet", {}) if S.dang_cuoi.has(nguon) else {}
	if not hk.is_empty() and dan.size() < 220 and R.randf() < hk.ty_le:   # Đại Quỷ: quái ngã dưới vuốt hóa hồn đánh con ở xa
		var h2: Dictionary = S.cong_phap["luyen-hon"].hon
		var b2 := gan_nhat(q.x, q.y, h2.tam, [q.id])
		if b2: PhapBao.tha_hon(self, q.x, q.y, minf(q.mau_max, h2.tran_mau_tinh * theo_phut(S.lich_quai.he_so_mau) * 3) * h2.phan_mau_quai * (1 + cs.get("luc_hon", 0.0)) / (cs.canh * cs.sat_thuong), 270, 1.8, 1, 12, "luyen-hon", b2)
	if tt.has(nguon):
		var z: Dictionary = tt[nguon]
		if z.ma == "van-hon" and dan.size() < 220 and R.randf() < z.ty_le:
			var h: Dictionary = S.cong_phap["luyen-hon"].hon
			var b := gan_nhat(q.x, q.y, h.tam, [q.id])
			if b: PhapBao.tha_hon(self, q.x, q.y, minf(q.mau_max, h.tran_mau_tinh * theo_phut(S.lich_quai.he_so_mau) * 3) * h.phan_mau_quai * (1 + cs.get("luc_hon", 0.0)) / (cs.canh * cs.sat_thuong), 270, 1.8, 1, 12, "luyen-hon", b)
		elif z.ma == "no-tan" and t >= tt_t.get(nguon, 0.0):
			tt_t[nguon] = t + z.cach_nhau; ev("no-tan", {"x": q.x, "y": q.y, "r": z.ban_kinh})
			gay_vung(q.x, q.y, z.ban_kinh, minf(q.mau_max, 60 * theo_phut(S.lich_quai.he_so_mau)) * z.phan_mau / (cs.canh * cs.sat_thuong), "than-thong", 8, true)
	if q.ma == "kiep-linh": pha()

func _dan_hon(danh: float) -> void:   # mười hồn tụ đủ: cả đàn cùng tỏa ra từ người, mỗi hồn một con
	var ds := quanh(x, y, 340); if ds.is_empty(): return
	ev("dan-hon", {"x": x, "y": y})
	for i in 10:
		var q: Quai = ds[(i * 7) % ds.size()]; var a := i * TAU / 10
		PhapBao.tha_hon(self, x + cos(a) * 42, y + sin(a) * 42, danh * 1.6, 360, 2.0, 2, 14, "luyen-hon", q); dan[-1].vx = cos(a) * 360; dan[-1].vy = sin(a) * 360

func roi_theo_bac(q: Quai, khi_ := -1.0) -> void: RoiBac.roi(self, q, khi_ if khi_ >= 0 else float(q.d.get("linh_khi", 0)))   # con vừa chết rơi gì: bảng ở do_roi.bon_bac
var gop_so := 0
func roi(loai_: String, cx: float, cy: float, gt: float, tre := 0.0, giu := false) -> void:   # giu: món quý, bãi đầy cũng không nhập vào món khác
	if loai_ == "linh-khi" and not giu and nhat.size() > int(CG.do_roi.gop_khi_qua):
		for i in range(nhat.size() - 1, maxi(-1, nhat.size() - 60), -1):
			if nhat[i].loai == loai_ and nhat[i].tt < 3 and nhat[i].get("bac", 0) < 2:
				nhat[i].gt += gt; if nhat[i].gt >= RoiBac.gia_tri(loai_, 1): nhat[i]["bac"] = 1
				return
	var a := R.randf() * TAU
	var D: Dictionary = CG.do_roi
	var xa: float = R.randf_range(D.vang_xa[0], D.vang_xa[1]) * (1.8 if loai_ == "linh-thach" else 1.0)
	nhat.append({"loai": loai_, "x": cx, "y": cy, "px": cx, "py": cy, "x0": cx, "y0": cy, "dx": cos(a) * xa, "dy": sin(a) * xa, "gt": gt, "z": 0.0, "cao": R.randf_range(D.bay_len[0], D.bay_len[1]), "tt": 0, "t": -tre - D.tre_sau_khi_chet, "v": 0.0, "goi": false, "k": R.randf(), "quy": DO_QUY.has(loai_), "luc": -1.0, "hen": 0.0, "cong": 0.0})   # quy: đồ quý, vẽ ở do_quy.gd; luc: lúc chạm đất; hen, cong: bị gọi về thì chờ sóng tới rồi bay cong
	if RoiBac.LOAI.has(loai_): nhat[-1]["bac"] = 1 if gt >= RoiBac.gia_tri(loai_, 1) else 0
	if loai_ == "linh-thach" and DoHut.moi(loai_): nhat[-1].cao *= 1.6; nhat[-1]["nay"] = 0   # nặng hơn: bay cao, rơi nhanh, nảy

# ---------- QUÁI ----------
var quai_so := {}
var nt_ds: Array = []       # nguyên thần của Lão Tổ (quai_moi.gd)
var dac_t := 0.0            # còn bao lâu tới con quái đặc biệt kế
var dac_tui: Array = []
func so_quai(ma: String) -> Dictionary:
	if not quai_so.has(ma):
		var d: Dictionary = S.quai[ma].duplicate(true)
		for k in ["don", "chieu_lon"]: if d.has(k) and d[k].has("bao_truoc"): d[k].bao_truoc *= dk.bao_truoc
		quai_so[ma] = d
	return quai_so[ma]
func ra_quai(ma: String, cx := -1.0, cy := -1.0) -> Quai:
	var d: Dictionary = so_quai(ma)
	if cx < 0:
		var c := cho_ra(); cx = c.x; cy = c.y
	var q := Quai.new()
	q.id = ma_q; ma_q += 1
	q.ma = ma; q.d = d; q.don = d.get("don", {}); q.kieu = d.kieu; q.hinh = QuaiThem.dang(ma, q.id)
	q.bac = "" if d.hang == "thuong" else d.hang
	q.x = clampf(cx, 90, map.W - 90); q.y = clampf(cy, 90, map.H - 90)
	var m: float = d.mau * dk.mau * (ThanBinh.kho(self, "mau_boss") if q.bac == "boss" else theo_phut(S.lich_quai.he_so_mau) * ThanBinh.kho(self, "mau")) * mv.he_mau(self, q.bac)
	var h: float = theo_phut(S.lich_quai.he_so_sat_thuong) * dk.sat_thuong * ThanBinh.kho(self, "sat_thuong")
	if o_lai_tong > 0:
		m *= pow(S.sau_phut_10.moi_phut.mau, o_lai_tong / 60); h *= pow(S.sau_phut_10.moi_phut.sat_thuong, o_lai_tong / 60)
	q.mau = m; q.mau_max = m; q.r = d.ban_kinh; q.toc = d.toc_do * dk.toc_do * (theo_phut(S.lich_quai.he_so_toc_do) if q.bac != "boss" else 1.0) * R.randf_range(0.93, 1.07)
	q.he = h; q.danh = d.sat_thuong * h; q.ma_so = q.id % 7; q.day = 1.0 - d.get("khang_day", 0.0)
	q.bay = d.has("bay") or d.has("xuyen_quai") or ma == "kiep-linh"
	q.t = R.randf() * 5
	q.buoc = SL.hinh.get(q.hinh + "_di", {}).get("buoc", 0.0); q.huong = huong_tu(x - q.x, y - q.y)
	q.hoi_don = q.don.get("hoi", 2.0) * R.randf_range(0.3, 0.8)
	if d.has("chieu_lon"): q.hoi_lon = d.chieu_lon.hoi * 0.6
	if not q.bay:
		var v := map.day(q.x, q.y, q.r); q.x = v.x; q.y = v.y
	q.px = q.x; q.py = q.y
	quai.append(q)
	if q.kieu == "moi": QuaiMoi.khi_ra(self, q)
	return q
func mep_man(a: float) -> float: return minf((nua_rong + 60) / maxf(0.001, absf(cos(a))), (nua_cao + 70) / maxf(0.001, absf(sin(a))))   # từ người ra tới ngoài mép màn theo hướng a
func cho_ra() -> Vector2:   # ngay ngoài mép màn hình, hay ra phía trước mặt người chơi
	for k in 8:
		var a := R.randf() * TAU
		if chay and R.randf() < 0.35: a = atan2(vy, vx) + R.randf_range(-0.8, 0.8)
		var h := mep_man(a)
		var c := Vector2(x + cos(a) * h, y + sin(a) * h)
		if c.x > 100 and c.y > 100 and c.x < map.W - 100 and c.y < map.H - 100 and not map.bi_chan(c.x, c.y): return c
	var g := atan2(map.H / 2.0 - y, map.W / 2.0 - x)
	return Vector2(x, y) + Vector2.from_angle(g) * mep_man(g)
func nhip_ra(dt: float) -> void:
	var Lq: Dictionary = S.lich_quai
	var P: Dictionary = Lq.phut[mini(int(t / 60), Lq.phut.size() - 1)]
	var nhip: float = P.ra_moi_giay * dk.nhip_ra * ThanBinh.kho(self, "nhip_ra")
	var tran: float = P.tran * sqrt(dk.nhip_ra) * tran_he * ThanBinh.kho(self, "tran")
	while hen_q < Lq.su_kien.size() and t >= Lq.su_kien[hen_q].giay:
		var h: Dictionary = Lq.su_kien[hen_q]
		var lon: bool = h.has("la_cuoi") or S.quai[h.ma].hang == "boss"
		if lon and ban_t > 0: break   # cảnh lớn trước chưa dứt thì chờ
		if QuaiMoi.cho(self, h): break
		hen_q += 1
		if h.has("la_cuoi"): kiep_cuoi(); continue
		if lon: boss_giang(h.ma); mv.ra_lich(self, boss, h); continue
		var q := ra_quai(h.ma); mv.ra_lich(self, q, h)
		ev("tinh-anh", {"ma": q.ma})
		for i in (0 if QuaiMoi.hoa_than(q) else int(dk.them_tinh_anh)): mv.ra_lich(self, ra_quai(h.ma), h)
	QuaiMoi.nhip(self, dt)
	while hen_bay < Lq.bay.size() and t >= Lq.bay[hen_bay].giay:
		var b: Dictionary = Lq.bay[hen_bay]; hen_bay += 1
		if t - b.giay < 5 and not hen_cuoi: ra_bay(b)
	for d in Lq.don_quai:
		if t >= d.phut * 60 and t < d.phut * 60 + d.keo_dai:
			nhip *= d.nhan_nhip; tran *= d.nhan_tran
			if not da_don.has(d.phut) and not d.get("tho", false): da_don[d.phut] = true; ev("don-quai")
	if o_lai_tong > 0:
		P = Lq.phut[9]; nhip = P.ra_moi_giay * pow(S.sau_phut_10.moi_phut.nhip_ra, o_lai_tong / 60) * 1.3 * ThanBinh.kho(self, "nhip_ra"); tran = tran_so
	tran = minf(tran, tran_so)
	ra_t += nhip * dt
	while ra_t >= 1:
		ra_t -= 1
		if quai.size() >= tran: continue
		var s := 0.0
		for k in P.loai: s += P.loai[k]
		var r := R.randf() * s
		for k in P.loai:
			r -= P.loai[k]
			if r <= 0:
				var bx: Dictionary = Lq.tran_ban_xa
				if k in bx.ma and quai.reduce(func(n, q): return n + (1 if q.ma == k else 0), 0) >= (bx.dau + bx.moi_phut * t / 60) * dk.ban_xa: k = bx.thay_bang
				ra_quai(QuaiThem.xen(self, k)); break
	if nhip_chan % 20 == 0:
		var xa: float = maxf(700.0, nua_rong + 300)
		var xd: float = maxf(Lq.qua_xa_thi_doi_cho, nua_cao + 260)
		for q in quai:
			if absf(q.x - x) > xa or absf(q.y - y) > xd:
				var c := cho_ra()
				q.x = c.x; q.y = c.y; q.px = c.x; q.py = c.y; q.kx = 0; q.ky = 0; q.moi = 0.35; q.tt = 0; q.z = 0
				if not q.bay:
					var v := map.day(q.x, q.y, q.r); q.x = v.x; q.y = v.y
func ra_bay(b: Dictionary) -> void:
	var z: Dictionary = S.lich_quai.bay_kieu[b.kieu]
	var a0 := R.randf() * TAU
	var n := int(round(b.so * sqrt(dk.nhip_ra)))
	for i in n:
		if quai.size() >= tran_so: return
		var g := a0 + (i * TAU / n if b.kieu == "vong" else 0.0); var c: Vector2   # luôn ở ngoài mép màn: không con nào bật ra trước mặt người chơi
		if b.kieu == "vong": c = Vector2.from_angle(g) * maxf(z.ban_kinh, mep_man(g))
		else: c = Vector2.from_angle(g) * maxf(z.cach, mep_man(g) + z.rai) + Vector2(R.randf_range(-z.rai, z.rai), R.randf_range(-z.rai, z.rai))
		if absf(c.x) < nua_rong + 40 and absf(c.y) < nua_cao + 50: c = c.normalized() * mep_man(c.angle())
		if x + c.x < 100 or y + c.y < 100 or x + c.x > map.W - 100 or y + c.y > map.H - 100 or map.bi_chan(x + c.x, y + c.y): c = cho_ra() - Vector2(x, y)
		var q := ra_quai(b.ma, x + c.x, y + c.y)
		q.mau *= b.mau; q.mau_max = q.mau
	if b.ma == "kham-nguyen": ev("keu", {"m": "quai/kham-nguyen_bay"})
	elif b.kieu == "vong": ev("keu", {"m": "quai/%s_keu" % b.ma})
func ban_dich(q: Quai, a: float, o: Dictionary, kieu: String) -> void:
	dan_dich.append({"x": q.x, "y": q.y, "px": q.x, "py": q.y, "vx": cos(a) * o.toc_do, "vy": sin(a) * o.toc_do, "r": o.ban_kinh, "danh": o.sat_thuong * q.he, "t": o.song, "kieu": kieu, "be": o.get("be_lai", 0.0), "toc": o.toc_do, "tuoi": 0.0})
func vung_dich(cx: float, cy: float, o: Dictionary, h: float, kieu: String) -> void:
	vung.append({"x": cx, "y": cy, "r": o.ban_kinh, "t": o.song, "lau": o.song, "danh": o.sat_thuong * h, "kieu": kieu, "dich": true, "tuoi": 0.0})
func set_dich(cx: float, cy: float, r: float, cho: float, danh: float, kieu := "kiep", them := {}) -> void:
	var s := {"x": cx, "y": cy, "r": r, "t": cho, "cho": cho, "danh": danh, "kieu": kieu}
	s.merge(them)
	if kieu == "kiep": ev("bao-set")
	set_.append(s)

var dang_dam := 0           # mấy con đang giơ tay dậm hay chém xoay
func cap_nhat_quai(dt: float) -> void:
	var vach: float = S.kinh_te.dan_ho_the.get("doi", {}).get("vach", 0.0) if ho_the > t else 0.0   # vách Chuông Hộ Thân
	dang_dam = 0
	for s in set_: if s.has("theo"): dang_dam += 1
	var tat := exp(-9.0 * dt)
	var bk: float = S.nhan_vat.ban_kinh
	var bu2 := map.DOC * map.DOC / (DOC_NGUOI * DOC_NGUOI)
	var thua := 1 if quai.size() < 120 else 2   # bầy đông thì hai lần nghĩ mới xét chen nhau một lần
	for i in quai.size():
		var q := quai[i]
		if q.chet: continue
		q.px = q.x; q.py = q.y
		# quái thường chỉ đang đuổi: cứ hai nhịp mới nghĩ một lần, nhịp xen giữa trôi tiếp theo vận tốc cũ. Nhẹ máy một nửa mà mắt không thấy khác
		if q.no_dt < q.cho_dt and q.tt == 0 and q.moi <= 0:
			q.no_dt += dt
			if q.xa: continue   # ngoài màn không ai thấy: đứng yên giữa hai lần nghĩ, lúc nghĩ thì đi bù một quãng
			q.x += (q.vx + q.kx) * dt; q.y += (q.vy + q.ky) * dt
			q.di_d += q.di_v * dt
			q.kx *= tat; q.ky *= tat
			continue
		var dt1 := dt
		var dt_di := dt + q.no_dt if q.xa else dt
		dt = dt1 + q.no_dt; q.no_dt = 0
		if q.bac == "":   # càng xa càng nghĩ thưa: sát người hai nhịp một lần, trong màn ba nhịp, ngoài màn năm nhịp
			var ax := absf(x - q.x); var ay := absf(y - q.y)
			var trong_man := ax < nua_rong + 70 and ay < nua_cao + 70
			q.cho_dt = dt1 * (0.5 if ax < 150 and ay < 200 else (1.5 if trong_man else 3.5))
			q.xa = not trong_man
		q.t += dt
		if q.chop > 0: q.chop -= dt
		if q.chop_hoi > 0: q.chop_hoi -= dt
		if q.rung > 0: q.rung -= dt
		if q.bac_t > 0: q.bac_t -= dt
		if q.toi_t > 0: q.toi_t -= dt
		if q.moi > 0: q.moi -= dt
		if q.danh_t > 0: q.danh_t -= dt
		var dx := x - q.x
		var dy := y - q.y
		var kc := maxf(sqrt(dx * dx + dy * dy), 0.01)
		var ux := dx / kc
		var uy_ := dy / kc
		var v := q.toc
		if q.cham_t > 0: q.cham_t -= dt; v *= q.cham_f
		if q.troi_t > 0: q.troi_t -= dt; v = 0
		else:
			q.tt_t -= dt
			if q.tt == 0: q.hoi_don -= dt
			var D := q.don
			match q.kieu:
				"duoi": pass
				"bay-dan":
					var s := sin(q.t * 3.1) * 0.7
					var ox := ux
					ux = ux * 0.8 - uy_ * s; uy_ = uy_ * 0.8 + ox * s
				"huc", "vo", "bo-nhao-lua":
					if q.tt == 0:
						if kc < D.tam and q.hoi_don <= 0: q.tt = 1; ev("lay-da", {"ma": q.ma}); q.tt_t = D.bao_truoc
					elif q.tt == 1:
						v = 0
						if q.tt_t > D.bao_truoc * 0.3: q.gx = ux; q.gy = uy_
						if q.tt_t <= 0: q.tt = 2; q.tt_t = D.keo_dai; q.roi_lua = 0
					else:
						v = D.toc_do * (q.cham_f if q.cham_t > 0 else 1.0)
						ux = q.gx; uy_ = q.gy
						if q.kieu == "vo": q.z = sin(clampf((D.keo_dai - q.tt_t) / D.keo_dai, 0, 1) * PI) * 22
						if D.has("lua"):
							q.roi_lua -= v * dt
							if q.roi_lua <= 0: q.roi_lua = D.lua.cach; vung_dich(q.x, q.y, D.lua, q.he, "lua")
						if q.tt_t <= 0: q.tt = 0; q.z = 0; q.hoi_don = D.hoi * R.randf_range(0.85, 1.15)
				"ban", "ban-duoi":
					var giu: float = q.d.get("giu_khoang", D.tam * 0.55)
					if kc < giu * 0.85: v *= -0.5
					elif kc < giu * 1.1: v *= 0.15
					if q.tt == 0:
						if kc < D.tam and q.hoi_don <= 0: q.tt = 1; ev("lay-da", {"ma": q.ma}); q.tt_t = D.bao_truoc; q.danh_t = D.bao_truoc + 0.25
					else:
						v = 0
						if q.tt_t <= 0:
							q.tt = 0; q.hoi_don = D.hoi * R.randf_range(0.85, 1.15)
							var g := atan2(uy_, ux)
							var n := int(D.so_dan)
							for k in n: ban_dich(q, g + ((k / float(n - 1) - 0.5) * deg_to_rad(D.goc) if n > 1 else 0.0), D, "gai" if q.ma == "hao-tre" else "phu")
							ev("dich-ban", {"x": q.x, "y": q.y, "ma": q.ma})
				"chem-xoay", "dam-dat":
					if q.tt == 0:
						if kc < D.tam and q.hoi_don <= 0 and dang_dam >= 3 and q.bac == "": q.hoi_don = R.randf_range(0.15, 0.4)   # mỗi lúc tối đa ba con cùng dậm, con khác chờ lượt
						elif kc < D.tam and q.hoi_don <= 0:
							dang_dam += 1; q.tt = 1; ev("lay-da", {"ma": q.ma}); q.tt_t = D.bao_truoc; q.danh_t = D.bao_truoc + 0.3
							set_dich(q.x, q.y, D.ban_kinh, D.bao_truoc, D.sat_thuong * q.he, "giam" if q.kieu == "dam-dat" else "chem", {"theo": q, "ma": q.ma})
					else:
						v = 0
						if q.tt_t <= -D.get("keo_dai", 0.3): q.tt = 0; q.hoi_don = D.hoi
				"gieo-doc":
					if q.hoi_don <= 0:
						q.hoi_don = D.hoi; q.danh_t = 0.6; vung_dich(q.x, q.y, D.vung, q.he, "doc"); ev("keu", {"m": "quai/phi_gieo-doc"})
				"moi":
					var nm_ := QuaiMoi.nghi(self, q, dt, ux, uy_, kc, v); ux = nm_.x; uy_ = nm_.y; v = nm_.z
					if q.chet: dt = dt1; continue
				_:
					v = boss_danh(q, dt, ux, uy_, kc, v)
		# tách nhau ra cho khỏi chồng một chỗ
		var sx := 0.0
		var sy := 0.0
		var co_chen := q.bac != "boss" and (thua == 1 or (i + (nhip_chan >> 1)) % thua == 0)
		if co_chen:
			var k := dau[clampi(int(q.y) >> 6, 0, LN - 1) * LN + clampi(int(q.x) >> 6, 0, LN - 1)]
			var n := 0
			var qx := q.x; var qy := q.y; var qr := q.r; var sl := quai.size()
			while k >= 0 and n < 6:
				if k != i and k < sl:
					var o := quai[k]
					var ax := qx - o.x
					var ay := qy - o.y
					var r := (qr + o.r) * 0.86
					var d2 := ax * ax + ay * ay
					if d2 < r * r and not o.chet:
						var l := maxf(sqrt(d2), 0.5)
						var f := (r - l) / r / l
						sx += ax * f; sy += ay * f
					n += 1
				k = sau[k]
		if q.vong_t > 0:
			q.vong_t -= dt
			var o := map.o_con(q.x, q.y); var c := cha[o] if cha.size() > 0 else -1
			if q.tt == 0 and v > 0 and c >= 0 and kc > 60:   # đi theo đường loang từ chỗ người, nhìn trước ba ô cho đường mềm
				for b in 3: c = cha[c]
				var gx_ := (c % map.GX + 0.5) * map.CX - q.x; var gy_ := (int(c / map.GX) + 0.5) * map.CY - q.y; var gl := sqrt(gx_ * gx_ + gy_ * gy_)
				if gl > 8: ux = gx_ / gl; uy_ = gy_ / gl
			else: q.vong_t = 0.0
		elif q.lach_t > 0:
			q.lach_t -= dt
			var ox := ux
			ux = ux * 0.35 - uy_ * q.lach; uy_ = uy_ * 0.35 + ox * q.lach
		if q.tt == 0: v /= sqrt(ux * ux + uy_ * uy_ * bu2 + 0.0001)   # chạy dọc cũng được bù như người, để lên xuống không thành cách trốn dễ nhất
		if q.danh_t > 0 and q.tt == 0 and not q.bay: v = 0.0   # đang trong dáng ra đòn thì đứng lại, khỏi trôi cả người
		var ghi := q.buoc > 0 and not q.xa      # con có chân đang ở trong màn: chỉ đi về phía thân đang quay, chân không trượt (buoc_chan.gd)
		if ghi: BuocChan.di(q, ux, uy_, v, sx * 90, sy * 90, co_chen, dx, dy, kc, dt, q.vong_t > 0 or q.lach_t > 0, (q.r + bk) * 0.8)
		else: q.vx = ux * v + sx * 90 * thua; q.vy = uy_ * v + sy * 90 * thua
		dt = dt1   # từ đây là quãng đi của riêng nhịp này
		q.x += (q.vx + q.kx) * dt_di; q.y += (q.vy + q.ky) * dt_di
		if not ghi: q.di_v = (q.vx * ux + q.vy * uy_) / maxf(0.3, sqrt(ux * ux + uy_ * uy_))
		q.di_d += q.di_v * dt_di
		if q.buoc > 0 and absf(q.di_v) < 8:   # dừng lại thì bước nốt cho hai chân chạm đất, không đứng khựng giữa bước hay treo giữa cú nhảy
			BuocChan.dat_chan(q, dt1 + q.cho_dt)
		q.kx *= tat; q.ky *= tat
		if not q.bay and q.z <= 0 and not (q.x > 0 and q.y > 0 and q.x < map.W and q.y < map.H and map.thong(q.x, q.y)):
			var w := map.day(q.x, q.y, q.r)
			var ex := w.x - q.x; var ey := w.y - q.y
			q.x = w.x; q.y = w.y
			if ghi and dt_di == dt1: BuocChan.cham_vach(q, ex, ey)
			if map.so_xet > 0 and q.lach_t <= 0 and v > 0 and ex * ux + ey * uy_ < -0.3 * sqrt(ex * ex + ey * ey) - 0.02:   # bị đẩy ngược hướng đang đi: có thứ chắn trước mặt
				q.lach_t = 0.6; q.lach = 1.0 if R.randf() < 0.5 else -1.0
				loang_can = t + 2.0
				if cha.size() > 0 and cha[map.o_con(q.x, q.y)] >= 0: q.vong_t = 1.6
		if q.tt == 2: q.huong = huong_tu(q.gx, q.gy)
		elif not ghi and (i + (nhip_chan >> 1)) % 3 == 0: q.huong = huong_tu(dx, dy) if v <= 0 else huong_tu(ux, uy_)
		if vach > 0 and kc < 140 and q.z < 14 and q.bac != "boss":   # quái đứng ngoài vách chuông, không chui vào trong
			var bx := q.x - x; var by_ := q.y - y; var bd := sqrt(bx * bx + by_ * by_); var bn: float = vach + q.r * 0.6
			if bd < bn and bd > 0.5: q.x = x + bx / bd * bn; q.y = y + by_ / bd * bn
		if kc < q.r + (vach if vach > 0 and q.bac != "boss" else bk) and q.moi <= 0 and q.z < 14 and q.danh > 0: q_cham = q; trung_don(q.danh, q.ma, q.x, q.y); q_cham = null
		if trang_thai != "choi": return
	if not co_chet: return
	co_chet = false
	var n := 0
	for i in quai.size():
		if not quai[i].chet: quai[n] = quai[i]; n += 1
	if n < quai.size(): quai.resize(n); xep_luoi()
var co_chet := true

# ĐƯỜNG ĐI VÒNG: loang từ chỗ người ra các ô đi được, mỗi ô nhớ ô kế trên đường ngắn nhất về người. Chia nhỏ ra nhiều nhịp cho nhẹ. Chỉ con nào đang bị chặn mới hỏi tới.
var cha := PackedInt32Array()
var cha_moi := PackedInt32Array()
var loang_ds := PackedInt32Array()
var loang_i := -1
var loang_o := -1
var loang_t := 0.0
var loang_can := -1.0      # có con đang bị chặn thì mới loang, không thì khỏi tính
const LOANG_X := 40
const LOANG_Y := 24
func loang_duong(dt: float) -> void:
	loang_t -= dt
	var GX := map.GX
	if loang_i < 0:
		var o := map.o_con(x, y)
		if loang_t > 0 or t > loang_can or (o == loang_o and cha.size() > 0) or map.chan[o] != 0: return
		loang_o = o; loang_t = 0.7; loang_i = 0
		cha_moi.resize(map.chan.size()); cha_moi.fill(-1); cha_moi[o] = o; loang_ds.clear(); loang_ds.append(o); return
	var ox := loang_o % GX; var oy := int(loang_o / GX)
	var chan := map.chan
	for n in 160:
		if loang_i >= loang_ds.size(): loang_i = -1; var tam_ := cha; cha = cha_moi; cha_moi = tam_; return
		var k := loang_ds[loang_i]; loang_i += 1
		var kx := k % GX; var ky := int(k / GX)
		if absi(kx - ox) >= LOANG_X or absi(ky - oy) >= LOANG_Y: continue
		if kx > 0 and cha_moi[k - 1] < 0 and chan[k - 1] == 0: cha_moi[k - 1] = k; loang_ds.append(k - 1)
		if kx < GX - 1 and cha_moi[k + 1] < 0 and chan[k + 1] == 0: cha_moi[k + 1] = k; loang_ds.append(k + 1)
		if ky > 0 and cha_moi[k - GX] < 0 and chan[k - GX] == 0: cha_moi[k - GX] = k; loang_ds.append(k - GX)
		if ky < map.GY - 1 and cha_moi[k + GX] < 0 and chan[k + GX] == 0: cha_moi[k + GX] = k; loang_ds.append(k + GX)

func boss_danh(q: Quai, dt: float, ux: float, uy_: float, kc: float, v: float) -> float:
	var D := q.don
	var Lo: Dictionary = q.d.chieu_lon
	var yeu := q.mau / q.mau_max
	q.hoi_lon -= dt * (1.35 if yeu < 0.5 else 1.0)
	if q.danh_t <= 0: q.danh_ten = ""
	if q.kieu == "nhay-sam":
		var bao_: float = D.bao_truoc   # người mới có thêm nhịp để thoát
		if q.tt == 0:
			if q.hoi_lon <= 0:
				q.hoi_lon = Lo.hoi; q.danh_t = 0.7; q.danh_t0 = -1; q.danh_ten = "chieu"
				ev("chieu-lon", {"ma": q.ma, "x": q.x, "y": q.y})
				sau_do(0.45, func():
					if q.chet: return
					for i in int(Lo.dan): ban_dich(q, i / float(Lo.dan) * TAU, Lo, "sam")
					ev("dich-ban", {"x": q.x, "y": q.y, "to": true, "ma": q.ma}))
			elif q.hoi_don <= 0 and kc < D.tam and q.danh_t <= 0: q.tt = 1; ev("lay-da", {"ma": q.ma}); q.tt_t = 0.35; q.danh_t = D.bao_truoc + 0.4
		elif q.tt == 1:
			v = 0
			if q.tt_t <= 0:
				q.tt = 2; q.tt_t = bao_
				var nx := x + vx * 0.25
				var ny := y + vy * 0.25
				q.gx = (nx - q.x) / bao_; q.gy = (ny - q.y) / bao_
				set_dich(nx, ny, D.ban_kinh, bao_, D.sat_thuong * q.he, "giam", {"ma": "quy"})
		else:
			v = 0
			q.z = sin(clampf((bao_ - q.tt_t) / bao_, 0, 1) * PI) * 90
			q.x += q.gx * dt; q.y += q.gy * dt
			if q.tt_t <= 0: q.z = 0; q.tt = 0; q.danh_t = 0.32; q.hoi_don = D.hoi * (0.6 if yeu < 0.5 else 1.0)
	elif q.kieu == "chin-dau":
		if q.tt == 0:
			if q.hoi_lon <= 0:
				q.hoi_lon = Lo.hoi; q.danh_t = 0.95; q.danh_t0 = -1; q.danh_ten = "chieu"; ev("keu", {"m": "quai/tuong-lieu_chieu-lon"})
				for i in int(Lo.so_vung):
					var a := R.randf() * TAU
					var d: float = sqrt(R.randf()) * Lo.rai
					set_dich(x + cos(a) * d, y + sin(a) * d, Lo.vung.ban_kinh, Lo.bao_truoc, 0, "doc", {"vung_sau": Lo.vung, "he": q.he})
			elif q.hoi_don <= 0 and kc < D.tam: q.tt = 1; ev("lay-da", {"ma": q.ma}); q.tt_t = D.bao_truoc; q.danh_t = D.bao_truoc + 0.3
		else:
			v = 0
			if q.tt_t <= 0:
				q.tt = 0; q.hoi_don = D.hoi * (0.75 if yeu < 0.5 else 1.0)
				var n := int(D.so_dan) + (2 if yeu < 0.5 else 0)
				var g := atan2(uy_, ux)
				for i in n: ban_dich(q, g + (i / float(n - 1) - 0.5) * deg_to_rad(D.goc), D, "doc")
				ev("dich-ban", {"x": q.x, "y": q.y, "to": true, "ma": q.ma})
	else:   # Kiếp Linh: sét đuổi theo người, thỉnh thoảng cả một cơn, càng yếu càng dồn
		if kc < 150: v *= 0.3
		if q.hoi_lon <= 0:
			q.hoi_lon = Lo.hoi * (0.7 if yeu < 0.4 else 1.0); q.lan += 1; q.danh_t = 1.1; q.danh_t0 = -1; q.danh_ten = "chieu"
			var lg: float = Lo.sat_thuong * q.he
			ev("con-set")
			if q.lan % 3 == 1:
				var ho := R.randi_range(0, 9)
				for i in 10:
					if i == ho or i == (ho + 1) % 10: continue
					var a := i / 10.0 * TAU
					set_dich(x + cos(a) * 125, y + sin(a) * 125, Lo.ban_kinh + 6, Lo.bao_truoc, lg)
				set_dich(x, y, Lo.ban_kinh + 10, Lo.bao_truoc + 0.35, lg)
			elif q.lan % 3 == 2:
				var g := atan2(uy_, ux)
				for k in [-1, 0, 1]:
					for i in range(1, 8): set_dich(q.x + cos(g + k * 0.5) * i * 78, q.y + sin(g + k * 0.5) * i * 78, Lo.ban_kinh, 0.55 + i * 0.09, lg)
			else:
				for i in int(Lo.so_set):
					var a := R.randf() * TAU
					var d: float = sqrt(R.randf()) * Lo.rai
					set_dich(x + cos(a) * d, y + sin(a) * d, Lo.ban_kinh, Lo.bao_truoc + i * 0.05, lg)
		elif q.hoi_don <= 0:
			q.hoi_don = D.hoi * (0.75 if yeu < 0.4 else 1.0); q.danh_t = 0.78; ev("keu", {"m": "quai/kiep-linh_danh"})
			for i in int(D.so_set):
				var f: float = D.bao_truoc * 0.75 if i == 0 else 0.0
				var a := R.randf() * TAU
				var d: float = 0.0 if i == 0 else R.randf_range(40, D.rai)
				set_dich(x + vx * f + cos(a) * d, y + vy * f + sin(a) * d, D.ban_kinh, D.bao_truoc + i * 0.1, D.sat_thuong * q.he)
	return v

# ---------- NGƯỜI CHƠI ----------
func trung_don(luong: float, tu: String, nx := INF, ny := INF) -> bool:   # nx, ny: đòn tới từ đâu, để chuông biết phía nào bị đánh
	if VaoChau.dang(self): return false   # đang ở trong châu hay đang trút: không ai đánh trúng, cũng không tính né sát
	if bat_tu > 0 or not luot.is_empty(): mv.hut(self, tu)   # đòn sượt qua: né sát
	if bat_tu > 0 or not luot.is_empty() or trang_thai != "choi": return false
	if loi: luong = NhanVat.bi_danh(self, luong, tu, nx, ny); if luong <= 0: return true
	luong = coi.che(luong)
	if luong <= 0: return false
	if cs.luc_he > 0 and he == 4: luong *= 1 - minf(0.6, S.cong_phap["ngu-hanh-quyet"].he.tho.giam_sat_thuong_nhan * cs.luc_he)
	if ho_the > t: luong *= 1 - S.kinh_te.dan_ho_the.giam_sat_thuong_nhan; _chuong_do(nx, ny)
	var goc_don := luong
	luong *= 1 - cs.get("giam_sat_thuong_nhan", 0.0)
	luong = minf(luong, cs.mau * float(dk.get("tran_don", 9.0)))   # một đòn không bao giờ lấy quá chừng này máu: đang đầy máu mà gục trong một vòng báo đòn thì oan
	if tl.has("dai-quy-ho-than"): KhoiChieu.them(self, tl["dai-quy-ho-than"], S.dang_cuoi["dai-quy-ho-than"].nhip_lon.tich.bi_danh)   # bị đánh thì oán khí dồn vào quỷ
	mau -= luong; bat_tu = S.nhan_vat.bat_tu_sau_trung; CongPhapMoi.mat_mau(self, luong)
	if cs.get("phan_don", 0.0) > 0: ev("phan-don", {"x": x, "y": y, "r": S.loi_choi_luat.phan_don.ban_kinh}); gay_vung(x, y, S.loi_choi_luat.phan_don.ban_kinh, goc_don * cs.phan_don, "phan-don", 14)
	nhan_sat[tu] = nhan_sat.get(tu, 0.0) + luong
	dt_ten = "dau"; dt_t = 0.33
	ev("trung-don", {"so": luong, "tu": tu, "che": ho_the > t})
	if canh_gioi >= 2 and uy <= 0:
		var u: Dictionary = S.canh_gioi[2].kha_nang.dan_uy
		uy = u.hoi
		for q in quanh(x, y, u.ban_kinh):
			var a := atan2(q.y - y, q.x - x)
			q.kx += cos(a) * u.day_lui * q.day * 9; q.ky += sin(a) * u.day_lui * q.day * 9
			choang(q, u.choang)
		ev("dan-uy", {"r": u.ban_kinh})
	for w in bao: if w.dang == "van-nien-luan": w.s["mat"] = w.s.get("mat", 0.0) + luong
	if mau <= 0:
		var wc := co_bao("kho-moc-chau")
		var sl: Dictionary = S.phap_bao["kho-moc-chau"].song_lai
		var chau: bool = not wc.is_empty() and (wc.cap >= sl.cap or wc.dang != "") and mang_chau < sl.so_lan
		var kn: Dictionary = S.canh_gioi[3].kha_nang
		var na: bool = canh_gioi >= 3 and mang_na < kn.so_lan
		if na: coi.do_mang()   # luật thoát chết giữ nguyên, có phân thân thì nó ra đỡ thay
		if na or chau:
			if na: mang_na += 1
			else: mang_chau += 1
			mau = cs.mau * (kn.mau_phan_tram if na else sl.mau_phan_tram) / 100.0
			bat_tu = kn.bat_tu
			gay_vung(x, y, 240, 60, "hoi-sinh", 120, true)
			ev("hoi-sinh", {"kieu": "nguyen-anh" if na else "kho-moc-chau"})
		else:
			mau = 0; dt_ten = "guc"; dt_t = 0; trang_thai = "het"
			ket_qua = {"thang": thang, "tu": tu}
			ev("guc")
	return true
# Riêng người chơi: mặt đất nhìn nghiêng nên chạy dọc trên màn chậm bằng nửa chạy ngang. Bù lại cho đỡ ì, hướng chạy trên màn vẫn khớp hướng ngón tay.
const DOC_NGUOI := 0.8     # chạy dọc trên màn nhanh bằng mấy phần chạy ngang (không bù thì là 0,53)
const TOC_NGUOI := 1.0   # so với tốc độ gốc trong bảng số. 150 px mỗi giây ở màn 60 hình là đúng 2,5 px gốc mỗi khung, dọc 0,8 là đúng 2 px, nên màn trượt đều tuyệt đối
const TANG := 0.035        # lấy đủ tốc độ sau hai khung, quay ngược hẳn sau bốn khung
const HAM := 0.035         # thả tay là đứng lại, không trượt thêm
var ben_t := 0.0           # đang vòng qua vật cản bên nào, giữ một lúc cho khỏi lắc
var ben := 1.0
func bu_doc(nx: float, ny: float) -> Vector2:   # hướng trên mặt đất, dài 1 -> vận tốc tương đối trên mặt đất
	var s := Vector2(nx, ny * map.DOC)
	if s.length_squared() < 0.0001: return Vector2.ZERO
	s = s.normalized()
	s /= sqrt(s.x * s.x + s.y * s.y / (DOC_NGUOI * DOC_NGUOI))
	return Vector2(s.x, s.y / map.DOC) * minf(1.0, Vector2(nx, ny).length())
func truot_mep(muon: Vector2, dt: float) -> void:   # đụng thì lướt theo mép chứ không khựng lại
	ben_t -= dt
	var bk: float = S.nhan_vat.ban_kinh
	var w := map.day(x, y, bk)
	var L := muon.length()
	if map.so_xet > 0 and L > 0.2 and Vector2(w.x - px, w.y - py).length() < L * 0.95:
		var vc = map.cham_vat
		var n := w - Vector2(x, y)
		if n.length_squared() > 0.000001:
			n = n.normalized()
			var t := n.orthogonal()
			var c := t.dot(muon) / L
			if ben_t <= 0 or absf(c) > 0.6:
				ben = 1.0 if c >= 0 else -1.0
				if absf(c) < 0.6:   # đâm gần thẳng: chọn bên có lối thoát gần hơn
					if vc != null:
						var l := t.dot(Vector2(x - vc.x, y - vc.y))
						if absf(l) > 1: ben = signf(l)
					else:
						var h := muon / L
						for k in range(1, 9):
							var hay := Vector2(map.cach_mep(px + (t.x * k * 28.0) + h.x * 44, py + (t.y * k * 28.0) + h.y * 44), map.cach_mep(px - (t.x * k * 28.0) + h.x * 44, py - (t.y * k * 28.0) + h.y * 44))
							if maxf(hay.x, hay.y) > bk: ben = 1.0 if hay.x > hay.y else -1.0; break
				ben_t = 0.4
			t *= ben
			c = maxf(0.92, absf(c)) if vc != null else lerpf(maxf(absf(c), 0.55), 1.0, 0.85 * smoothstep(0.1, 0.5, absf(c)))
			w = map.day(px + t.x * L * c, py + t.y * L * c, bk)
	x = w.x; y = w.y
func luot_di(nx: float, ny: float) -> bool:
	if chieu: return chieu.bam(self, Vector2(nx, ny))   # người có chiêu riêng thì nút này ra chiêu của họ
	if not luot.is_empty() or luot_con <= 0: return false
	var g := Vector2(nx, ny)
	if g.length() < 0.05: g = Vector2(cos(goc), sin(goc))
	g = g.normalized()
	var Lu: Dictionary = S.nhan_vat.luot
	luot = {"t": 0.0, "gx": g.x, "gy": g.y, "x0": x, "y0": y}
	luot_con -= 1; dt_ten = "luot"; dt_t = 0.4; goc = g.angle(); huong = huong_tu(g.x, g.y)
	bat_tu = maxf(bat_tu, Lu.bat_tu)
	ev("luot")
	return true
func hoi_nut() -> float: return (float(Nghich.so(self).hoi) if Nghich.so(self).bat else float(S.nhan_vat.luot.hoi)) * (1 - cs.hoi_luot)
func cap_nhat_nguoi(dt: float, vao: Dictionary) -> void:
	var nx: float = vao.get("x", 0.0)
	var ny: float = vao.get("y", 0.0)
	var n := sqrt(nx * nx + ny * ny)
	if n > 1: nx /= n; ny /= n
	coi.tay_lai = Vector2(nx, ny)
	var M: Dictionary = CG.di_chuyen
	var Lu: Dictionary = S.nhan_vat.luot
	var bay := canh_gioi >= 4
	var vmax: float = cs.toc_do_chay * TOC_NGUOI * PhuVan.nhanh(self) * (0.0 if coi.dang_than() else 1.0) * VaoChau.toc(self)
	if loi: vmax *= NhanVat.he_chay(self)
	var bd := bu_doc(nx, ny)
	px = x; py = y; uy -= dt
	var vchau := VaoChau.bat(self)
	if vao.get("luot", false) and not coi.bam_nut(): nho = CG.luot.nho_phim if not vchau or not VaoChau.bam(self) else 0.0
	var ngh: bool = Nghich.so(self).bat and not vchau
	if ngh: Nghich.ghi(self)
	if nho > 0:
		nho -= dt
		if (Nghich.bam(self) if ngh else luot_di(nx, ny)): nho = 0
	var toi: int = int(S.canh_gioi[2].kha_nang.so_lan_luot) if canh_gioi >= 2 and not ngh and not vchau else 1
	if luot_con < toi:
		luot_hoi += dt
		if luot_hoi >= hoi_nut(): luot_hoi = 0; luot_con += 1; ev("luot-xong")
	else: luot_hoi = 0
	if (ngh or vchau) and chay and ng.is_empty() and not VaoChau.dang(self): Nghich.da_chay(self, Vector2(x - ng_px.x, y - ng_px.y).length())
	ng_px = Vector2(x, y)
	var bi_keo := Nghich.giu_nguoi(self)
	Nghich.buoc(self, dt)
	if bi_keo or DangNghich.cam_chan(self): pass
	elif not luot.is_empty():
		# vọt mạnh lúc đầu rồi giảm đều, tổng quãng đường vẫn đúng bảng số
		var a: float = CG.luot.he_so_toc_dau
		var b: float = CG.luot.he_so_toc_cuoi
		var k: float = clampf(luot.t / Lu.thoi_gian, 0, 1)
		var v: float = Lu.quang_duong / Lu.thoi_gian * lerpf(a, b, k)
		luot.t += dt
		var bl := bu_doc(luot.gx, luot.gy)
		vx = bl.x * v; vy = bl.y * v
		x += vx * dt; y += vy * dt
		if luot.t >= Lu.thoi_gian:
			var l := luot
			luot = {}
			vx = bl.x * vmax; vy = bl.y * vmax
			if canh_gioi >= 1:
				var kn: Dictionary = S.canh_gioi[1].kha_nang
				for q in quanh_doan(l.x0, l.y0, x, y, kn.nua_rong): gay(q, kn.sat_thuong + kn.sat_thuong_moi_cap_nguoi * cap, "luot-chem", 14)
				ev("luot-chem", {"x0": l.x0, "y0": l.y0, "x1": x, "y1": y})
			if cs.get("thua_the", 0.0) > 0: thua_t = t + S.loi_choi_luat.thua_the.keo_dai
			for w in bao: PhapBao.khi_luot(self, w, l)
	else:
		var mx := bd.x * vmax
		var my := bd.y * vmax
		if n > 0.05 and Vector2(vx, vy).length() < vmax * M.buoc_dau: vx = mx * M.buoc_dau; vy = my * M.buoc_dau
		var g: float = maxf(vmax, maxf(Vector2(mx, my).length(), Vector2(vx, vy).length())) / (TANG if n > 0.05 else HAM) * dt
		var e := Vector2(mx - vx, my - vy)
		if e.length() <= g: vx = mx; vy = my
		else:
			e = e.normalized() * g
			vx += e.x; vy += e.y
		x += vx * dt; y += vy * dt
		chay = vx * vx + vy * vy > 400
		if n > 0.1: goc = atan2(ny, nx); huong = huong_tu(nx, ny)
	if bi_keo: pass
	elif bay: x = clampf(x, 90, map.W - 90); y = clampf(y, 160, map.H - 90)
	else:
		truot_mep(Vector2(x - px, y - py), dt)
	var doan := Vector2(x - px, y - py)
	if not bi_keo: di_duoc += doan.length()   # dáng chạy lấy khung theo quãng mặt đất này: 7 px một khung, đúng cho cả tám hướng, nên chân không trượt
	if bat_tu > 0: bat_tu -= dt
	if dt_t > 0:
		dt_t -= dt
		if dt_t <= 0 and dt_ten != "guc": dt_ten = "dung"
	var nh: Dictionary = S.cong_phap["ngu-hanh-quyet"]
	if cs.luc_he > 0 and he == 1: hoi_mau(nh.he.moc.hoi_mau * cs.luc_he * dt)
	hoi_mau(CongPhapMoi.hoi_nen(self) * dt)   # phần của Sinh Tử chuyển vào mầm
	CongPhapMoi.theo_gio(self, dt, nh.doi_he_moi)

# ---------- ĐỒ NHẶT ----------
const DO_QUY := {"dan-tu-khi": true, "mua-linh-thach": true, "dan-ho-the": true, "dan-duoc": true}
var da_hoi_mau := false            # câu nhắc của Bình Cam Lộ chỉ hiện lần đầu mỗi ván
var dh: DoHut = _dh()               # đường bay và nhịp của linh khí, linh thạch lúc về người
func _dh() -> DoHut: var h := DoHut.new(); h.v = self; return h
func goi_ve(o: Dictionary) -> void:   # gọi một món về: sóng quét tới đâu thì món đó mới nhấc lên, rồi cuộn vòng về người
	if o.goi: return
	o.goi = true; o.hen = t + minf(0.65, Vector2(o.x - x, o.y - y).length() / DoQuy.TOC_SONG); o.cong = 0.7 + 0.5 * o.k
var dv_gan: Array = []
var dv_x := -9999.0
var dv_y := -9999.0
func cap_nhat_do(dt: float) -> void:
	var D: Dictionary = CG.do_roi
	var tam: float = cs.tam_nhat
	var tam_khi: float = tam * (S.canh_gioi[4].kha_nang.tam_nhat_he_so if canh_gioi >= 4 else 1.0)
	var i := nhat.size() - 1
	var luot_xet := nhip_chan & 3
	var tq_ := coi.tq()
	while i >= 0:
		var o := nhat[i]
		if o.tt == 2 and not o.goi and (i & 3) != luot_xet: i -= 1; continue   # đồ nằm yên: bốn nhịp mới xét một lần
		o.t += dt * (tq_ if o.tt < 2 else 1.0); o.px = o.x; o.py = o.y   # đồ vừa rơi cũng treo giữa chừng
		if o.tt == 5:   # đang trôi vào chỗ gộp
			if RoiBac.troi(self, o): nhat.remove_at(i)
			i -= 1; continue
		if o.tt >= 3 and o.has("ki"):
			if dh.bay(o, dt): nhat.remove_at(i); dh.vao(o); an(o)
			i -= 1; continue
		var dx: float = x - o.x
		var dy: float = y - o.y
		var d := maxf(sqrt(dx * dx + dy * dy), 0.01)
		match o.tt:
			0:   # bay ra theo vòng cung
				if o.t > 0:
					var k := minf(o.t / D.bay_trong, 1.0)
					o.x = o.x0 + o.dx * k; o.y = o.y0 + o.dy * k; o.z = 4 * o.cao * k * (1 - k) + 6 * (1 - k)
					if k >= 1: o.tt = 1; o.t = 0; o.luc = t; dh.cham_dat(o); ev("roi-dat", {"bac": o.get("bac", 0), "loai": o.loai, "x": o.x, "y": o.y, "quy": o.quy})
			1:   # nảy một cái
				var k := minf(o.t / D.nay_lai_trong, 1.0)
				o.z = 4 * o.cao * D.nay_lai_cao * k * (1 - k)
				if o.has("nay"):   # linh thạch kiểu mới: nảy hai nhịp, nhịp sau thấp và gấp hơn
					k = minf(o.t / [0.20, 0.12][o.nay], 1.0); o.z = 4 * o.cao * [0.38, 0.13][o.nay] * k * (1 - k)
					o.x += o.dx * [0.9, 0.4][o.nay] * dt * tq_; o.y += o.dy * [0.9, 0.4][o.nay] * dt * tq_
					if k >= 1 and o.nay == 0: o.nay = 1; o.t = 0; k = 0.0
				if k >= 1: o.tt = 2; o.z = 0.0; o.t = 0
			2:
				if o.loai == "ruong-bau":
					if d < 40: nhat.remove_at(i); cho_ruong.append({"toi": 1, "bau": true}); hoan_the = 0.7; bat_tu = maxf(bat_tu, 0.9); ev("mo-ruong", {"x": o.x, "y": o.y, "bau": true})
				elif (d < (tam_khi if o.loai == "linh-khi" else tam) or (o.goi and t >= o.hen)) and not (o.loai == "dan-duoc" and mau >= cs.mau):
					o.tt = 3; o.t = 0
					if (o.loai == "linh-khi" or o.loai == "linh-thach") and DoHut.moi(o.loai): dh.nhac(o); i -= 1; continue
					if not o.goi: o.cong = (1.1 + 0.5 * o.k) * (1.0 if o.k * 7.0 - floorf(o.k * 7.0) < 0.5 else -1.0); o.xa = d   # tự tới: vòng sang một bên rồi nhanh dần vào người
			3:   # giật lùi ra một chút
				var v: float = D.giat_lui_px / D.giat_lui_trong
				o.x -= dx / d * v * dt; o.y -= dy / d * v * dt
				if o.t >= D.giat_lui_trong: o.tt = 4; o.t = 0; o.v = D.hut_toc_dau
			4:   # lao về người
				var xa0: float = 0.0 if o.goi else o.get("xa", 0.0)   # món ở xa thì lấy đà mạnh hơn, vẫn vào người trong chừng nửa giây chứ không giật cục ở chặng cuối
				o.v = minf(maxf(D.hut_toc_toi_da, xa0 * 5.0), o.v + maxf(D.hut_gia_toc, xa0 * 11.0) * dt)
				if o.t > D.hut_cham_nhat_trong: o.v = maxf(o.v, d / dt * 0.5)
				var b: float = o.v * dt
				if d < b + 12: nhat.remove_at(i); an(o)
				else:
					var cg: float = o.cong * minf(1.0, d / (200.0 if o.goi else 90.0)) * maxf(0.0, 1.0 - o.t / float(D.hut_cham_nhat_trong))   # lệch ngang lúc đầu, càng gần càng thẳng
					o.x += (dx - dy * cg) / d * b; o.y += (dy + dx * cg) / d * b
		i -= 1
	dh.buoc(dt)
	if nhip_chan % 15 == 7: RoiBac.gop(self)
	if nhip_chan % 60 == 0:
		khi_dat = 0.0
		for o in nhat: if o.loai == "linh-khi": khi_dat += o.gt
	if nhip_chan % 3 != 0: return
	if absf(x - dv_x) > 60 or absf(y - dv_y) > 60:   # đồ trên bản đồ đứng yên: chỉ xét những món quanh người
		dv_x = x; dv_y = y; dv_gan.clear()
		for o in map.do_vat: if absf(x - o.x) < 300 and absf(y - o.y) < 300: dv_gan.append(o)
	for o in dv_gan:
		if not o.con: continue
		var dx: float = absf(x - o.x)
		var dy: float = absf(y - o.y)
		if dx > 230 or dy > 230: continue
		var d := sqrt(dx * dx + dy * dy)
		match o.loai:
			"hu": if d < o.r + 20: vo_hu(o)
			"linh-thach": if d < tam: o.con = false; for z in 3: roi("linh-thach", o.x, o.y, 1, z * D_CACH)
			"dan-duoc": if d < tam * 0.7 and mau < cs.mau: o.con = false; roi("dan-duoc", o.x, o.y, 1)
			"cong-phap": if d < 42: o.con = false; nhan_phap(o)
			"ruong":
				if d < 46:
					var g := gia()
					if da >= g: da -= g; ruong_mo += 1; o.con = false; cho_ruong.append({"toi": 1, "bau": false, "x": o.x, "y": o.y}); ev("mo-ruong", {"x": o.x, "y": o.y, "bau": false})
					elif o.bao < t: o.bao = t + 2.5; ev("thieu-da", {"x": o.x, "y": o.y, "thieu": g - da})
func gia() -> int: return int(round(S.kinh_te.ruong.gia_dau * pow(S.kinh_te.ruong.nhan_gia, ruong_mo)))
func vo_hu(o: Dictionary) -> void:
	var K: Dictionary = S.kinh_te
	o.con = false
	ev("vo-hu", {"x": o.x, "y": o.y})
	if R.randf() < K.dan_ho_the.tu_hu: roi("dan-ho-the", o.x, o.y, 1)
	if R.randf() < K.dan_tu_khi.tu_hu: roi("dan-tu-khi", o.x, o.y, 1)
	if K.has("mua_linh_thach") and R.randf() < K.mua_linh_thach.tu_hu: roi("mua-linh-thach", o.x, o.y, 1)
	if R.randf() < K.dan_duoc.tu_hu: roi("dan-duoc", o.x, o.y, 1)
	else: for i in R.randi_range(int(K.linh_thach.hu[0]), int(K.linh_thach.hu[1])): roi("linh-thach", o.x, o.y, 1, i * D_CACH)
const D_CACH := 0.03
func nhan_phap(o: Dictionary) -> void:
	var f := co_phap(o.ma)
	ev("nhan-phap", {"ma": o.ma})
	if not f.is_empty() and f.cap < S.cong_phap[o.ma].cap_toi_da: f.cap += 1; f.tong += S.do_hiem.linh.he_so
	elif f.is_empty() and phap.size() < o_phap(): phap.append({"ma": o.ma, "cap": 1, "tong": S.do_hiem.tien.he_so})
	else: for i in 6: roi("linh-thach", o.x, o.y, 5, i * D_CACH)
	tinh_chi_so(); xem_cap()
func an(o: Dictionary) -> void:
	ev("nhat", {"loai": o.loai, "gt": o.gt, "bac": o.get("bac", 0)})
	match o.loai:
		"linh-khi":
			khi += o.gt * cs.kinh_nghiem
			while khi >= can_khi:
				khi -= can_khi; cap += 1; can_khi = tinh_can(cap); cho_len += 1
				ev("len-cap", {"cap": cap})
				if cho_len == 1: hoan_the = 0.28; hoan_max = 0.7; bat_tu = maxf(bat_tu, 0.45)
				if canh_gioi < 4 and cap == int(S.canh_gioi[canh_gioi + 1].cap_can): ev("du-khi")
		"linh-thach": da += int(o.gt); da_tong += int(o.gt)
		"dan-duoc":
			hoi_mau(S.kinh_te.dan_duoc.hoi)
			if not da_hoi_mau: da_hoi_mau = true; ev("hoi-mau", {"so": S.kinh_te.dan_duoc.hoi})
		"dan-ho-the": ho_the = t + S.kinh_te.dan_ho_the.keo_dai; chuong_n = 0; ev("ho-the", {"lau": S.kinh_te.dan_ho_the.keo_dai})
		"mua-linh-thach":   # tiền cả bãi bay về, rồi một lúc quái chết đều nổ ra tiền
			var M: Dictionary = S.kinh_te.mua_linh_thach
			ev("hut", {"da": true}); ev("mua-linh-thach", {"lau": M.keo_dai}); mua_da_den = t + M.keo_dai; mua_n = int(M.toi_da)
			for l in nhat: if l.loai == "linh-thach": goi_ve(l)
		"dan-tu-khi":
			ev("hut"); ev("tu-khi")
			for l in nhat: if l.loai == "linh-khi" and Vector2(l.x - x, l.y - y).length() < S.kinh_te.dan_tu_khi.ban_kinh_hut: goi_ve(l)
		"giot-mau": hoi_mau(o.gt)

# ---------- THẺ LÊN CẤP VÀ RƯƠNG ----------
func quay_bac(toi: int) -> int:
	var w := []
	var s := 0.0
	for i in 4:
		var h: Dictionary = S.do_hiem[PHAM[i]]
		w.append(0.0 if i < toi else h.ty_le * (1 + cs.co_duyen * h.co_duyen)); s += w[i]
	var r := R.randf() * s
	for i in 4:
		r -= w[i]
		if w[i] > 0 and r <= 0: return i
	return toi
func hop_phap(c: String) -> bool:
	for b in bao: if b.dang == "" and dang[b.ma].has(c): return true
	return false
func hop_bao(b: String) -> bool:
	for f in phap: if dang.get(b, {}).has(f.ma): return true
	return false
func _dien(d: Dictionary, toi: int) -> void:
	d["bac"] = quay_bac(toi)
	if not da_than and cap >= S.do_hiem.bao_dam_than.tu_cap: d.bac = 3
	if d.bac == 3: da_than = true
	d["hs"] = S.do_hiem[PHAM[d.bac]].he_so * R.randf_range(S.do_hiem.dao_dong[0], S.do_hiem.dao_dong[1])
	chi_tiet(d)
func tao_the(toi: int, bu := false) -> Array:
	var ts: Dictionary = S.the.trong_so
	var ut: float = S.the.uu_tien_ghep_cap
	var ds := []
	for b in bao: if not b.has("phan") and b.cap < (S.tien_hoa.cap_phap_bao if b.dang == "" else S.tien_hoa.cap_toi_da_sau): ds.append({"loai": "bao", "ma": b.ma, "cap": b.cap + 1, "moi": false, "w": ts.phap_bao_nang * (1 + S.the.nang_theo_cap * b.cap)})
	for f in phap: if f.cap < S.cong_phap[f.ma].cap_toi_da: ds.append({"loai": "phap", "ma": f.ma, "cap": f.cap + 1, "moi": false, "w": ts.cong_phap_nang})
	if coi.con_o():
		for k in S.phap_bao: if not cam.has(k) and co_bao(k).is_empty(): ds.append({"loai": "bao", "ma": k, "cap": 1, "moi": true, "w": ts.phap_bao_moi * (ut if hop_bao(k) else 1.0) * ThanBinh.uu_tien(self, k)})
	if phap.size() < o_phap():
		for k in S.cong_phap: if not cam.has(k) and co_phap(k).is_empty(): ds.append({"loai": "phap", "ma": k, "cap": 1, "moi": true, "w": ts.cong_phap_moi * (ut if hop_phap(k) else 1.0)})
	var ra := []
	var so := int(S.len_cap.so_the)
	if (bu or t >= S.the.bao_dam_hop.tu_giay) and phap.size() < o_phap():   # rương tà bù cho người chưa có công pháp hợp với pháp bảo đang mang
		var thieu := true
		for b in bao: if b.dang != "" or hop_bao(b.ma): thieu = false
		if thieu:
			for d in ds: if d.loai == "phap" and not hop_phap(d.ma): d.w = 0.01
			var c := ds.filter(func(d): return d.loai == "phap" and d.moi and hop_phap(d.ma))
			if not c.is_empty():
				var d: Dictionary = c[R.randi_range(0, c.size() - 1)]
				ds.erase(d); _dien(d, toi); ra.append(d)
	while ra.size() < so and not ds.is_empty():
		var s := 0.0
		for d in ds: s += d.w
		var r := R.randf() * s
		var i := 0
		while i < ds.size() - 1:
			r -= ds[i].w
			if r <= 0: break
			i += 1
		var d: Dictionary = ds.pop_at(i)
		_dien(d, toi); ra.append(d)
	if ra.is_empty(): ra.append({"loai": "day", "ma": "hoi-mau", "bac": 0, "moi": false, "cap": 0, "dong": [], "t": S.len_cap.het_the})
	return ra
func chi_tiet(c: Dictionary) -> void:   # thẻ ghi rõ cộng gì để người chơi so được
	c["dong"] = []
	if c.loai == "bao" and c.cap > 1:
		var n: Dictionary = S.phap_bao[c.ma].nang_cap if co_bao(c.ma).dang == "" else S.tien_hoa.nang_sau
		for k in n.dong_chinh: c.dong.append([k, n.dong_chinh[k] * c.hs, false])
		var ks: Array = n.dong_phu.keys()
		var k2: String = ks[R.randi_range(0, ks.size() - 1)]
		c.dong.append([k2, n.dong_phu[k2] * c.hs, false])
		var m: Dictionary = n.get("moc", {}).get(str(c.cap), {})
		for k in m: c.dong.append([k, m[k], true])
	elif c.loai == "phap":
		var d: Dictionary = S.cong_phap[c.ma]
		for k in d.moi_cap: c.dong.append([k, d.moi_cap[k] * c.hs, false])
		var m: Dictionary = d.moc.get(str(c.cap), {})
		for k in m: c.dong.append([k, m[k], true])
	var pham: Dictionary = S.do_hiem[PHAM[c.bac]]
	if c.loai == "bao" and c.cap == 1 and c.hs > 1: c.dong.append(["sat_thuong", (c.hs - 1) * 0.3, false])
	for i in int(pham.get("them_dong", 0)):
		var kho: Dictionary = S.do_hiem.dong_them_cong_phap if c.loai == "phap" else (S.phap_bao[c.ma].nang_cap.dong_phu if co_bao(c.ma).is_empty() or co_bao(c.ma).dang == "" else S.tien_hoa.nang_sau.dong_phu)
		var con: Array = kho.keys().filter(func(k): return c.dong.all(func(l): return l[0] != k))
		if not con.is_empty(): var k3: String = con[R.randi_range(0, con.size() - 1)]; c.dong.append([k3, kho[k3] * c.hs, false, true])
	c["than_thong"] = ""
	if pham.get("than_thong", false):
		if c.loai == "bao" and not co_bao(c.ma).get("tt", false): c.than_thong = S.than_thong[c.ma].ma
		elif c.loai == "phap": var ds_: Array = S.than_thong.cong_phap.keys(); c.than_thong = ds_[R.randi_range(0, ds_.size() - 1)]
		else: for l in c.dong: if not l[2]: l[1] *= 1.2
	var gop := []   # hai dòng cùng một chỉ số thì cộng lại
	for l in c.dong:
		var cu := gop.filter(func(q): return q[0] == l[0])
		if cu.is_empty(): gop.append(l)
		else: cu[0][1] += l[1]
	c.dong = gop
func tien_hoa_duoc() -> Array:
	var ra := []
	for b in bao:
		if b.dang == "" and b.cap >= S.tien_hoa.cap_phap_bao and not b.has("phan"):
			for c in dang[b.ma]: if not co_phap(c).is_empty(): ra.append({"loai": "dang", "ma": dang[b.ma][c], "bao": b.ma, "phap": c, "bac": 3, "moi": false, "cap": 0, "dong": []})
	return ra
func mo_the() -> void:
	if trang_thai != "choi": return
	if coi.mo_chon() or Nghich.mo_chon(self): return
	var th := tien_hoa_duoc()
	if not th.is_empty():
		var b: String = th[0].bao
		th = th.filter(func(d): return d.bao == b)
		trang_thai = "the"
		the = {"kieu": "tien-hoa", "toi": 3, "ds": th.slice(0, 3)}
		ev("mo-the", {"kieu": "tien-hoa"})
	elif not ThanBinh.nhap_duoc(self).is_empty():   # hai món là một đôi, cả hai đã hóa dạng cuối: hỏi có nhập thành thần binh không
		trang_thai = "the"
		the = {"kieu": "than-binh", "toi": 3, "ds": ThanBinh.nhap_duoc(self).slice(0, 1)}
		ev("mo-the", {"kieu": "than-binh"})
	elif not cho_ruong.is_empty():
		var r: Dictionary = cho_ruong.pop_front()
		if not r.bau and thuong_thang(r): return   # rương thường: thưởng thẳng, không dừng trận
		trang_thai = "the"
		the = {"kieu": "ruong", "toi": r.toi, "ds": tao_the(r.toi, r.bau and S.kinh_te.ruong_roi.bu_cong_phap)}
		ev("mo-the", {"kieu": "ruong", "bau": r.bau})
	elif cho_len > 0:
		var lt: Dictionary = S.len_cap.the_lien_tiep
		if t - the_cuoi > lt.nghi: the_lien = 0
		if the_lien >= lt.toi_da: return
		the_lien += 1; the_cuoi = t
		cho_len -= 1; trang_thai = "the"
		the = {"kieu": "len-cap", "toi": 0, "ds": tao_the(0)}
		ev("mo-the", {"kieu": "len-cap"})
func chon_the(i: int) -> bool:
	if trang_thai != "the" or i < 0 or i >= the.ds.size(): return false
	var c: Dictionary = the.ds[i]
	ap_the(c)
	ev("chon-the", {"the": c})
	the = {}; trang_thai = "choi"; bat_tu = maxf(bat_tu, S.len_cap.an_toan_sau_the)
	if hoan_the <= 0: mo_the()   # vừa hóa dạng cuối thì để cảnh chạy trọn, lượt kế vòng lặp tự mở
	return true
func loi_cua(ma: String, them_mot := false) -> Array:   # món này thuộc lối nào, đang (hoặc sẽ) có mấy món cùng lối: [[mã lối, số món]]
	var ra := []
	for k in S.loi_choi:
		var mon: Array = S.loi_choi[k].mon
		if not ma in mon: continue
		var so := 1 if them_mot else 0
		for b in bao: so += int(b.ma in mon) + int(b.get("ma2", "") in mon)
		for f in phap: if f.ma in mon: so += 1
		ra.append([k, so])
	ra.sort_custom(func(a, b): return a[1] > b[1])
	return ra
func ap_the(c: Dictionary) -> void:
	if c.get("phan", false): coi.chon(c); return
	if c.has("huong"): Nghich.chon(self, c.huong); return
	var lc0 := lc.duplicate()
	match c.loai:
		"bao":
			var w := co_bao(c.ma)
			if w.is_empty(): them_bao(c.ma); w = bao[-1]; w.t = 0.0
			else: w.cap += 1; w.t = minf(w.t, 0.05)   # vừa lên là đánh ngay một đòn
			w["quy"] = maxi(w.get("quy", 0), c.bac)
			if c.get("than_thong", "") != "": w["tt"] = true
			for l in c.dong:
				if l[0] == "so_tia": w.tia += int(l[1])
				elif l[0] == "sat_thuong": w.sat += l[1]
				else: w.phu[l[0]] = w.phu.get(l[0], 0.0) + l[1]
		"phap":
			var f := co_phap(c.ma)
			if f.is_empty(): phap.append({"ma": c.ma, "cap": 1, "tong": c.hs, "quy": c.bac}); f = phap[-1]
			else: f.cap += 1; f.tong += c.hs; f["quy"] = maxi(f.get("quy", 0), c.bac)
			var th: Dictionary = f.get_or_add("them", {})
			for l in c.dong: if l.size() > 3: th[l[0]] = th.get(l[0], 0.0) + l[1]
			if c.get("than_thong", "") != "":
				var z: Dictionary = S.than_thong.cong_phap[c.than_thong]
				var dt_: Array = f.get_or_add("tt", []); dt_.append(c.than_thong)
				f.tong += z.get("them_luc", 0.0)
				for k in ["ty_le_chi_mang", "mau"]: if z.has(k): th[k] = th.get(k, 0.0) + z[k]
				if z.has("hoi_phan_tram"): hoi_mau(cs.mau * z.hoi_phan_tram / 100.0)
		"dang":
			var w := co_bao(c.bao)
			w.dang = c.ma; w.t = 0.3; w.s = {}; w["nl"] = S.dang_cuoi[c.ma].get("nhip_lon", {}).get("cho_dau", S.tien_hoa.nhip_lon.get("cho_dau", 3.2))
			ban_t = maxf(ban_t, 2.5); vay_moi(24, 300); sau_do(0.03, func(): quet(x, y, tam_quet_dang(), "tien-hoa", 0.6))   # nhát mở màn lan ra mọi hướng
			if S.tien_hoa.has("dot_khoe"): var dk_: Dictionary = S.tien_hoa.dot_khoe; sau_do(dk_.sau, func(): vay_moi(int(dk_.so), dk_.ban_kinh))   # quét xong thì trống trơn: gọi thêm một vòng du hồn cho món mới có chỗ thể hiện
			ev("tien-hoa", {"ma": c.ma, "bao": c.bao, "phap": c.phap}); hoan_the = 1.1   # cho cảnh hóa dạng chạy trọn rồi mới tới thẻ kế
		"nhap": ThanBinh.nhap(self, c)
		"day":
			hoi_mau(cs.mau * c.t.hoi_phan_tram / 100.0)
	tinh_chi_so(); xem_cap()
	for k in lc: if lc[k] > lc0.get(k, 0): ev("loi-choi", {"ma": k, "so": lc[k]})
func tam_quet_dang() -> float: return maxf(S.canh_lon.hoa_dang.quet_ban_kinh, minf(1200, Vector2(nua_rong, nua_cao).length()))   # sóng hóa dạng cuối phủ hết khung nhìn
func vay_moi(n: int, r: float) -> void:   # quanh người vắng quá thì gọi một vòng du hồn yếu vào cho nhát mở màn có chỗ chém
	var co := quanh(x, y, r).size()
	if co > n / 2: return
	var a0 := R.randf() * TAU
	for i in n - co:
		if quai.size() >= tran_so + 20: return
		var g := Vector2.from_angle(a0 + i * TAU / (n - co)) * r * R.randf_range(0.5, 0.92)
		if x + g.x < 100 or y + g.y < 100 or x + g.x > map.W - 100 or y + g.y > map.H - 100: continue
		var q := ra_quai("du-hon", x + g.x, y + g.y)
		q.mau *= 0.3; q.mau_max = q.mau; q.moi = 0.0; q.huong = huong_tu(-g.x, -g.y)

# ---------- GỢI Ý GHÉP ----------
# Thẻ này đang ghép được với món nào trên người, ra dạng cuối gì, còn thiếu mấy cấp pháp bảo. Rỗng là thẻ không giúp gì cho việc ghép.
var da_ghep := {}          # cặp nào đã báo trong ván
var tb_im := -1.0          # tới giây này các món khác và nhịp ra quái còn nín, nhường sân cho cú lớn của thần binh
var tb_he := 1.0           # quái và đạn quái chạy chậm chừng này trong lúc lặng
var tb_tu := -1.0          # giây nhập thần binh, chưa nhập thì âm
var tb_sau := -1.0         # người chơi bảo để sau thì tới giây này mới hỏi nhập thần binh lại
func ghep(c: Dictionary) -> Dictionary:
	var can: int = S.tien_hoa.cap_phap_bao
	var tot := {}
	if c.loai == "phap" and c.moi:
		for b in bao:
			if b.dang != "" or not dang[b.ma].has(c.ma): continue
			var con := maxi(0, can - int(b.cap))
			if tot.is_empty() or con < tot.con: tot = {"voi": b.ma, "loai": "bao", "ra": dang[b.ma][c.ma], "con": con, "co_san": hop_bao(b.ma)}
	elif c.loai == "bao":
		var w := co_bao(c.ma)
		if not w.is_empty() and w.dang != "": return tot
		for f in phap: if dang[c.ma].has(f.ma): return {"voi": f.ma, "loai": "phap", "ra": dang[c.ma][f.ma], "con": maxi(0, can - int(c.cap)), "co_san": false}
	return tot
func moi_ghep(c: Dictionary) -> Array:   # thẻ này ghép được với những món nào, ra dạng gì, món nào đang mang
	var ra := []
	if c.loai == "bao":
		var w := co_bao(c.ma)
		if not w.is_empty() and w.dang != "": return ra
		for k in dang[c.ma]: ra.append({"voi": k, "ra": dang[c.ma][k], "co": not co_phap(k).is_empty()})
	elif c.loai == "phap":
		for b in dang: if dang[b].has(c.ma): var w := co_bao(b); ra.append({"voi": b, "ra": dang[b][c.ma], "co": not w.is_empty() and w.dang == ""})
	return ra
# DÒNG CÔNG THỨC: mọi cách ghép của thẻ này, cách gần nhất đứng đầu. loai, voi: món cần; ra: món ghép được; cap, con: cấp pháp bảo và số cấp còn thiếu.
# tt: "co" đang mang thứ cần, "can" chưa có mà ván này còn lấy được, "het" không lấy được nữa, "xong" đã hóa đúng dạng này, "khac" pháp bảo đã hóa dạng khác
func cong_thuc(c: Dictionary) -> Array:
	var ra := []; var can: int = S.tien_hoa.cap_phap_bao
	if c.loai == "bao":
		var w := co_bao(c.ma)
		if not w.is_empty() and w.dang != "": return ra
		for k in dang.get(c.ma, {}): ra.append({"loai": "cong-phap", "voi": k, "ra": dang[c.ma][k], "tt": "co" if not co_phap(k).is_empty() else ("can" if _con_lay(k, phap.size(), "o_cong_phap") else "het"), "cap": int(c.cap), "con": maxi(0, can - int(c.cap))})
	elif c.loai == "phap":
		for b in dang:
			if not dang[b].has(c.ma): continue
			var w := co_bao(b); var k: String = dang[b][c.ma]; var cap_ := 0 if w.is_empty() else int(w.cap)
			var tt := "can" if _con_lay(b, bao.size(), "o_phap_bao") else "het"
			if not w.is_empty(): tt = "co" if w.dang == "" else ("xong" if w.dang == k else "khac")
			ra.append({"loai": "phap-bao", "voi": b, "ra": k, "tt": tt, "cap": cap_, "con": maxi(0, can - cap_)})
	for i in ra.size(): ra[i]["xep"] = {"co": 0, "can": 100}.get(ra[i].tt, 200) + ra[i].con * 4 + (_thu_mang(ra[i]) if ra[i].tt == "co" else i) * 0.1
	ra.sort_custom(func(a, b): return a.xep < b.xep)
	return ra
func _thu_mang(o: Dictionary) -> int:   # món lấy trước thì xếp trước, trùng với ô sáng và lý do nên chọn
	var ds: Array = bao if o.loai == "phap-bao" else phap
	for i in ds.size(): if ds[i].ma == o.voi: return i
	return 9
func _con_lay(ma: String, dang_co: int, o_: String) -> bool: return not cam.has(ma) and dang_co < int(S.canh_gioi[-1][o_])   # còn ô (kể cả ô mở ở hạng sau) và chưa bị bỏ
# Nên lấy thẻ nào, vì sao. Đi đúng một đường: gom đủ cặp trước, rồi dồn cấp cho món sắp hóa.
func goi_y(ds: Array) -> Dictionary:
	var tot := {"i": -1, "diem": -1.0, "ly_do": ""}
	var bk := ThanBinh.buoc(self, ds); var le := 0   # bao nhiêu pháp bảo còn chưa có công pháp hợp
	for b in bao: if b.dang == "" and not hop_bao(b.ma): le += 1
	for i in ds.size():
		var c: Dictionary = ds[i]
		var g := ghep(c)
		var d: float = c.bac * 3.0
		var ly := ""
		if not g.is_empty() and g.con == 0: d += 100; ly = "hoa-ngay"
		elif c.loai == "phap" and c.moi:
			if not g.is_empty() and not g.co_san: d += 60 + (6 - g.con) * 2; ly = "ten-con-cap"
			elif not g.is_empty(): d += 14; ly = "ten-con-cap"
			else: d += float(S.the.goi_y.phap_moi) if le == 0 or phap.size() + 1 < o_phap() else 2; ly = "o-trong"
		elif c.loai == "bao":
			var w := co_bao(c.ma)
			if w.is_empty(): d += 46 if not g.is_empty() else 32; ly = "con-cap" if not g.is_empty() else "o-trong"
			elif w.dang != "": d += 24; ly = "manh-hon"
			elif not g.is_empty(): d += 48 + (6 - g.con) * 3; ly = "con-cap"
			else: d += 26 + c.cap; ly = "don-cap"
		elif c.loai == "phap": d += float(S.the.goi_y.phap_nang) - 2.0 * c.cap; ly = "manh-hon"
		if c.loai == "bao" and c.moi and ThanBinh.hop_doi(self, c.ma) != "": d += 14; ly = "du-doi"
		elif ly != "hoa-ngay" and c.ma in bk.get("can", []) and (c.moi or c.loai == "bao"): d = 90 + d * 0.05; ly = "than-binh"   # đúng món mà dòng gợi ý thần binh đang nhắc: hai lời phải khớp nhau
		if d > tot.diem: tot = {"i": i, "diem": d, "ly_do": ly}
	return tot
func xem_cap() -> void:   # vừa đủ một cặp hợp nhau thì báo, mỗi cặp một lần
	ThanBinh.xem_doi(self)
	for b in bao:
		if b.dang != "" or b.cap >= S.tien_hoa.cap_phap_bao: continue
		for f in phap:
			var k: String = dang[b.ma].get(f.ma, "")
			if k == "" or da_ghep.has(k): continue
			da_ghep[k] = true
			ev("du-cap", {"bao": b.ma, "phap": f.ma, "ra": k, "con": int(S.tien_hoa.cap_phap_bao) - int(b.cap)})
func thuong_thang(r: Dictionary) -> bool:   # nâng ngay một món đang mang; không có gì để nâng thì mới bày thẻ
	for lan in 5:
		var ds := tao_the(r.toi).filter(func(c): return c.loai != "day" and not c.moi)
		if ds.is_empty(): continue
		var c: Dictionary = ds[0]
		for d in ds: if d.bac > c.bac: c = d
		ap_the(c); ev("thuong", {"the": c, "x": r.get("x", x), "y": r.get("y", y)})
		return true
	return false
func bo_the() -> void:   # không lấy thẻ nào
	if trang_thai != "the" or the.kieu in ["tien-hoa", "phan-than"]: return
	if the.kieu == "than-binh": tb_sau = t + float(S.than_binh.hoi_lai)   # để sau: một lúc nữa mới hỏi lại
	the = {}; trang_thai = "choi"; bat_tu = maxf(bat_tu, S.len_cap.an_toan_sau_the); mo_the()
func doi_the() -> bool:
	if trang_thai != "the" or the.kieu in ["tien-hoa", "than-binh", "phan-than"] or doi <= 0: return false
	doi -= 1; the.ds = tao_the(the.toi); ev("doi-the"); return true
func loai_the(i: int) -> bool:
	if trang_thai != "the" or loai <= 0 or i < 0 or i >= the.ds.size() or not the.ds[i].moi: return false
	loai -= 1; cam[the.ds[i].ma] = true; the.ds = tao_the(the.toi); ev("doi-the"); return true

# ---------- THIÊN KIẾP ----------
func kiep_san_sang() -> bool:
	if not kiep.is_empty() or hen_cuoi or thang: return false
	return cap >= S.canh_gioi[canh_gioi + 1].cap_can if canh_gioi < 4 else t >= 300
func goi_kiep() -> bool:
	if trang_thai != "choi" or not kiep_san_sang(): return false
	if canh_gioi >= 4: kiep_cuoi(); return true
	var k: Dictionary = S.thien_kiep_dot_pha.theo_canh_gioi[S.canh_gioi[canh_gioi + 1].ma]
	kiep = {"den": canh_gioi + 1, "t": 0.0, "lau": k.keo_dai, "nhip": 1.2, "moi": k.nhip, "danh": k.sat_thuong * dk.sat_thuong, "n": 0}
	ev("goi-kiep", {"den": canh_gioi + 1}); return true
func kiep_cuoi() -> void:
	if hen_cuoi: return
	hen_cuoi = true; hen_q = S.lich_quai.su_kien.size(); kiep = {}
	boss_giang("kiep-linh"); coi.vao_cuoi()
	mv.ra_lich(self, boss, {})   # Vay Nhân Quả chưa trả thì trả ở trận cuối
# Boss giáng ở chỗ cả thân nằm gọn trong màn, không vướng cây đá, quái thường dạt ra
func boss_giang(ma: String) -> void:
	var xa := clampf(rong_man * 0.3, 165, 250)
	var tot := Vector2(x + xa, y)
	var ben := 1.0 if x < map.W / 2.0 else -1.0
	for c in [Vector2(ben, 0), Vector2(-ben, 0), Vector2(ben, -0.5), Vector2(-ben, -0.5), Vector2(ben, 0.4), Vector2(-ben, 0.4), Vector2(ben * 0.4, -1)]:
		var p := Vector2(x + c.x * xa, y + c.y * xa)
		if p.x > 200 and p.y > 420 and p.x < map.W - 200 and p.y < map.H - 200 and not map.bi_chan(p.x, p.y): tot = p; break
	boss = ra_quai(ma, tot.x, tot.y)
	dat_quai(boss.x, boss.y, 260); boss.moi = 1.2; bat_tu = maxf(bat_tu, S.canh_lon.boss_ra.bat_tu)
	ban_t = 4.5
	ev("boss", {"ma": ma})
func cap_nhat_kiep(dt: float) -> void:
	if kiep.is_empty(): return
	var T: Dictionary = S.thien_kiep_dot_pha
	kiep.t += dt; kiep.nhip -= dt
	if kiep.nhip <= 0 and kiep.t < kiep.lau - T.bao_truoc:
		kiep.nhip += kiep.moi
		var le: int = kiep.n % 3
		kiep.n += 1
		var f: float = T.bao_truoc * 0.8 if le == 0 else 0.0
		var a := R.randf() * TAU
		var r := 0.0 if le == 0 else R.randf_range(40, 170)
		set_dich(x + vx * f + cos(a) * r, y + vy * f + sin(a) * r, T.ban_kinh_set, T.bao_truoc, kiep.danh)
		if kiep.den >= 3:
			a = R.randf() * TAU; r = R.randf_range(90, 280)
			set_dich(x + cos(a) * r, y + sin(a) * r, T.ban_kinh_set, T.bao_truoc, kiep.danh)
	if kiep.t >= kiep.lau and ban_t <= 0:
		ban_t = 3.0
		canh_gioi = kiep.den; kiep = {}
		doi += int(S.canh_gioi[canh_gioi].doi_the); loai += 1
		tinh_chi_so(); hoi_mau(T.hoi_mau_khi_qua); bat_tu = 1.5
		bat_tu = S.canh_lon.dot_pha.bat_tu
		dat_quai(x, y, 125)
		sau_do(0.55, func(): quet(x, y, S.canh_lon.dot_pha.quet_ban_kinh, "dot-pha"); hut_ca_bai())
		dt_ten = "dot-pha"; dt_t = 1.15
		ev("dot-pha", {"den": canh_gioi})
# ---------- PHẦN LUẬT CỦA CẢNH LỚN ----------
func dat_quai(cx: float, cy: float, r: float) -> void:   # quái dạt ra mép vòng, nhường chỗ cho cảnh
	for q in quanh(cx, cy, r):
		if q.bac == "boss": continue
		var g := Vector2(q.x - cx, q.y - cy)
		var d := maxf(g.length(), 1.0)
		var f := (r - d) * 7.5
		if f > 0: q.kx += g.x / d * f; q.ky += g.y / d * f
		choang(q, 0.5)
# CHUÔNG HỘ THÂN: đỡ đòn thì dội con đánh ra, vỡ thì hất cả vòng. Số ở kinh_te.dan_ho_the.doi và .vo; bảng số không có mục nào thì mục đó chỉ còn hình, không hất.
func _chuong_do(nx: float, ny: float) -> void:
	var g := R.randf() * TAU if nx == INF or absf(nx - x) + absf(ny - y) < 2 else atan2(ny - y, nx - x)
	chuong_n += 1
	ev("chuong-do", {"x": x, "y": y, "g": g, "n": chuong_n})
	var C: Dictionary = S.kinh_te.dan_ho_the.get("doi", {})
	if C.is_empty(): return
	for q in quanh(x, y, C.ban_kinh): if absf(angle_difference(g, atan2(q.y - y, q.x - x))) <= C.nua_goc: hat_ra(q, C.hat_toi, C.khung, C.khung_tinh_anh, C.cao)
func vo_chuong() -> void:
	var C: Dictionary = S.kinh_te.dan_ho_the.get("vo", {})
	var them_: float = C.get("moi_don", 0.0) * minf(chuong_n, C.get("toi_da_don", 0.0))   # đỡ càng nhiều đòn, vỡ càng mạnh
	ev("ho-the-vo", {"x": x, "y": y, "r": C.get("ban_kinh", 200.0) + them_, "n": chuong_n})
	chuong_n = 0
	if C.is_empty(): return
	for q in quanh(x, y, C.ban_kinh + them_):
		hat_ra(q, C.hat_toi + them_, C.khung, C.khung_tinh_anh, C.cao)
		if C.sat_thuong > 0: gay(q, C.sat_thuong, "ho-the")
func hat_ra(q: Quai, toi: float, khung_: float, khung_ta: float, cao_: float) -> void:   # văng ra tới đúng vòng toi: vọt mạnh rồi chậm dần; tinh anh chỉ khựng, boss không sao
	if q.bac == "boss" or q.chet: return
	if q.bac != "": choang(q, khung_ta * 2.0); return
	var g := Vector2(q.x - x, q.y - y)
	var d := maxf(g.length(), 1.0)
	var nhe := clampf(1.35 - (q.r - 12.0) * 0.045, 0.55, 1.3) * R.randf_range(0.6, 1.15)   # con nhẹ bay xa, con nặng văng ít, không con nào giống con nào
	var f := maxf(0.0, d + (toi - d) * nhe - d) * 9.0   # đà tắt e^(-9t), nên nhân 9 là văng đúng quãng còn thiếu
	g = g.rotated(R.randf_range(-0.22, 0.22))
	if R.randf() < 0.3: q.nga_t = t + khung_ + 0.25; khung_ += 0.35   # vài con ngã, lồm cồm mới dậy
	q.kx = g.x / d * f; q.ky = g.y / d * f
	choang(q, khung_); q.rung = 0.08
	if cao_ > 0 and q.z <= 0: q.nem_t = t; q.nem_cao = cao_ * nhe * R.randf_range(0.8, 1.2)
func quet(cx: float, cy: float, r: float, nguon: String, song := 0.0) -> void:   # sóng quét: quái thường ngã theo sóng, tinh anh trúng nặng
	var ds := quanh(cx, cy, r)
	var n := 0
	for q in ds:
		var d := Vector2(q.x - cx, q.y - cy).length()
		if q.bac != "": gay(q, 60, nguon, 130, Vector2(cx, cy), true); continue
		n += 1
		var o := q
		sau_do((song * (1 - pow(maxf(0, 1 - d / r), 0.3333)) + int(n / 24.0) * 0.017) if song > 0 else (d / CG.quet_sach.song_toc + int(n / CG.quet_sach.toi_da_moi_buoc) * 0.017), func():   # song: sóng lan hết tầm trong mấy giây, nhanh trước chậm sau như hình vẽ
			if not o.chet: o.kx += (o.x - cx) / maxf(d, 1) * 500; o.ky += (o.y - cy) / maxf(d, 1) * 500; o.chop_hoi = 0; o.chop = 0.06; dang_quet = true; ha(o, nguon); dang_quet = false)
	for b in dan_dich.duplicate(): if Vector2(b.x - cx, b.y - cy).length() < r + 60: dan_dich.erase(b)
	if n >= int(CG.quet_sach.hien_so_tu): ev("quet-dam", {"so": n})
func hut_ca_bai() -> void: hut_ca_bai_sau(CG.do_roi.hut_ca_bai.tre)
func hut_ca_bai_sau(tre: float) -> void: sau_do(tre, func():
	var n := 0
	for o in nhat: if o.loai in ["linh-khi", "linh-thach"]: goi_ve(o); n += 1
	if n > 6: ev("hut"))
var lc := {}               # lối chơi nào đang được thưởng: mã -> số món
var cm_mon := {}           # tỉ lệ chí mạng riêng của từng pháp bảo
var tt := {}               # pháp bảo nào có thần thông: mã nguồn sát thương -> số
var tt_t := {}
var ep_cm := -1            # nhịp lớn quay một lần cho cả đòn: 0 không, 1 có, -1 quay từng cú
var thua_t := -9.0
var da_than := false
var dang_quet := false
var giu_the := false        # đang có cảnh lớn thì chờ rồi mới hiện thẻ
func pha() -> void:
	if thang: return
	thang = true; ev("thang")
	dan_dich.clear(); set_.clear(); kiep = {}
	vung = vung.filter(func(v): return not v.get("dich", false))
	thang_cho = 2.7; bat_tu = 99   # còn chơi thêm mấy nhịp để thấy boss vỡ, bầy quái tan, linh thạch bay về
func ket_thang() -> void:
	co_chet = true
	for q in quai: if not q.chet: q.chet = true; ev("giet", {"q": q, "n": "thang"})
	thang_cho = 0; bat_tu = 0; trang_thai = "thang"; ev("het-canh-thang")
var thang_cho := 0.0
var hoan_the := 0.0        # lên cấp thì người lóe sáng một nhịp rồi thẻ mới hiện
var hoan_max := 0.0        # và chờ mớ linh khí đang bay về tới nơi
func luot_con_lai() -> int:   # số lượt thẻ còn hiện liền sau thẻ này
	return mini(cho_len, maxi(0, int(S.len_cap.the_lien_tiep.toi_da) - the_lien))
func the_duoc() -> bool:
	if giu_the or thang_cho > 0 or hoan_the > 0 or VaoChau.dang(self): return false   # đang ở trong châu hay đang trút thì thẻ chờ xong đã
	if hoan_max > 0 and cho_len > 0: for o in nhat: if o.tt >= 3 and o.tt < 5 and o.loai == "linh-khi": return false
	return true
# Chọn giúp cả chuỗi: ưu tiên món đang nuôi, món ghép được dạng cuối, rồi tới phẩm cao
func chon_giup() -> void:
	var n := 0
	while trang_thai == "the" and not the.kieu in ["tien-hoa", "than-binh", "phan-than", "nguoc-dong"] and n < 40:
		n += 1; chon_the(goi_y(the.ds).i)
var ban_t := 0.0           # cảnh lớn vừa diễn ra: cảnh lớn kế phải chờ
func o_lai() -> void:
	if trang_thai != "thang": return
	o_lai_t = S.sau_phut_10.toi_da; o_lai_tong = 0.01; trang_thai = "choi"; bat_tu = 2; boss = null; ev("o-lai")
func rut() -> void:
	trang_thai = "het"; ket_qua = {"thang": true, "tu": ""}; ev("rut")

# ---------- SÉT, ĐẠN, VÙNG ----------
func cap_nhat_dan(dt: float) -> void:
	var bk: float = S.nhan_vat.ban_kinh
	var tq_ := coi.tq()
	var i := hen.size() - 1
	while i >= 0:
		hen[i].t -= dt
		if hen[i].t <= 0:
			var f: Callable = hen[i].f
			hen.remove_at(i); f.call()
		i -= 1
	i = set_.size() - 1
	while i >= 0:
		if i >= set_.size(): i -= 1; continue   # đòn phản hạ boss giữa vòng này thì danh sách vừa bị dọn
		var s := set_[i]
		if s.has("theo"):
			if s.theo.chet: set_.remove_at(i); i -= 1; continue
			s.x = s.theo.x + s.get("lx", 0.0); s.y = s.theo.y + s.get("ly", 0.0)
		s.t -= dt * tq_
		if s.t <= 0:
			set_.remove_at(i)
			ev("set-giang" if s.kieu == "kiep" else "no-dich", {"x": s.x, "y": s.y, "r": s.r, "kieu": s.kieu, "ma": s.get("ma", "")})
			if s.has("vung_sau"): vung_dich(s.x, s.y, s.vung_sau, s.he, "doc")
			elif Vector2(x - s.x, y - s.y).length() < s.r + bk * 0.5: trung_don(s.danh, s.kieu, s.x, s.y)
			else: mv.set_hut(self, s)
			if s.has("lua"): vung_dich(s.x, s.y, s.lua, s.he, "lua")
		i -= 1
	i = dan_dich.size() - 1
	while i >= 0:
		if i >= dan_dich.size(): i -= 1; continue
		var b := dan_dich[i]
		b.t -= dt * tq_; b.tuoi += dt * tq_; b.px = b.x; b.py = b.y
		if b.be > 0:
			var a := atan2(b.vy, b.vx)
			var m: float = a + clampf(angle_difference(a, atan2(y - b.y, x - b.x)), -b.be * dt * tq_, b.be * dt * tq_)
			b.vx = cos(m) * b.toc; b.vy = sin(m) * b.toc
		b.x += b.vx * dt * tq_; b.y += b.vy * dt * tq_
		var cham_: bool = absf(b.x - x) < 40 and Vector2(b.x - x, b.y - y).length() < b.r + bk - 3
		dan_cham = cham_
		if b.t <= 0 or (cham_ and trung_don(b.danh, b.kieu, b.x - b.vx, b.y - b.vy)):
			ev("dan-tan", {"x": b.x, "y": b.y, "kieu": b.kieu}); if i < dan_dich.size() and is_same(dan_dich[i], b): dan_dich.remove_at(i)   # đòn phản hạ boss ngay lúc này thì danh sách đã đổi, đừng bỏ nhầm viên khác
		i -= 1
	dan_cham = false
	i = dan.size() - 1
	while i >= 0:
		dan[i].px = dan[i].x; dan[i].py = dan[i].y
		if not PhapBao.bay(self, dan[i], dt): dan.remove_at(i)
		i -= 1
	i = song.size() - 1
	while i >= 0:
		var s := song[i]
		s.t += dt
		if s.get("theo", false): s.x = x; s.y = y
		if s.t < 0: i -= 1; continue
		var k: float = minf(s.t / s.lau, 1.0)
		s.r = lerpf(s.r0, s.r1, 1 - (1 - k) * (1 - k))
		for q in quanh(s.x, s.y, s.r):
			if s.trung.has(q.id): continue
			s.trung[q.id] = true
			if s.has("lon"): gay_lon(q, s.danh, s.n, s.day, Vector2(s.x, s.y), s.get("cm", -1), Vector2.ZERO, s.get("da", {}))
			else: ep_cm = s.get("cm", -1); gay(q, s.danh, s.n, s.day, Vector2(s.x, s.y)); ep_cm = -1
			if s.has("giot") and R.randf() < s.giot.ty_le and s.nho < s.giot.get("toi_da_moi_lan", 99): s.nho += 1; roi("giot-mau", q.x, q.y, s.giot.hoi)
		if k >= 1: song.remove_at(i)
		i -= 1
	i = vung.size() - 1
	while i >= 0:
		var v := vung[i]
		v.t -= dt; v.tuoi += dt
		if v.t <= 0: vung.remove_at(i); i -= 1; continue
		if v.get("dich", false):
			if absf(x - v.x) < v.r + 4 and Vector2(x - v.x, y - v.y).length() < v.r + 2: trung_don(v.danh, v.kieu)
			i -= 1; continue
		if v.kieu == "nguc": _nguc(v, dt); i -= 1; continue
		if (nhip_chan + i) % 3 != 0 and not v.has("hut"): i -= 1; continue
		for q in (quanh_doan(v.x0, v.y0, v.x1, v.y1, v.r) if v.has("x1") else quanh(v.x, v.y, v.r)):
			if v.has("cham"): cham(q, 1 - v.cham, 0.3)
			if v.has("hut") and q.bac != "boss":
				var dx: float = v.x - q.x
				var dy: float = v.y - q.y
				var d := maxf(sqrt(dx * dx + dy * dy), 0.01)
				if d > 14:
					var f: float = v.hut * dt * (0.3 if q.bac != "" else 1.0)
					q.x += dx / d * f; q.y += dy / d * f
			if v.danh > 0 and q.dau.get(v.khoa, 0.0) <= t:
				q.dau[v.khoa] = t + v.nhip
				gay(q, v.danh, v.n, v.get("day", 0.0), Vector2(v.x, v.y))
		i -= 1

func _nguc(o: Dictionary, dt: float) -> void:   # Họa Hỏa Vi Lao: vòng lửa siết lại, kéo quái vào giữa, chạm vòng thì bỏng
	o.r = lerpf(o.r0, o.r1, pow(clampf(o.tuoi / o.lau, 0, 1), 1.4))
	for q in quanh(o.x, o.y, o.r + 14):
		var dx: float = o.x - q.x
		var dy: float = o.y - q.y
		var d := maxf(sqrt(dx * dx + dy * dy), 0.01)
		if d > 24 and q.bac != "boss":
			var f: float = o.hut * dt * (0.3 if q.bac != "" else 1.0)
			q.x += dx / d * f; q.y += dy / d * f
		if d > o.r - 26 - q.r and q.dau.get(o.khoa, 0.0) <= t: q.dau[o.khoa] = t + o.nhip_vet; gay(q, o.vet, o.n)

# ---------- MỘT BƯỚC ----------
func buoc(dt: float, vao := {}) -> void:
	if trang_thai != "choi": return
	nhip_chan += 1
	if boss != null and boss.ma == "kiep-linh":
		var cn: Dictionary = S.lich_quai.boss_cuoi_cuong_no
		t_boss += dt
		if t_boss > cn.sau: boss.he += cn.moi_giay * dt * dk.sat_thuong
	if t < 540 and t + dt >= 540: ev("mot-phut")
	t += dt
	if ho_the > 0 and t >= ho_the: ho_the = 0.0; vo_chuong()   # hết giờ thì vỡ một lần; ăn thêm chuông lúc còn giờ chỉ dời giờ vỡ
	if o_lai_t > 0:
		o_lai_t -= dt; o_lai_tong += dt
		if o_lai_t <= 0: rut(); return
	ban_t = maxf(0, ban_t - dt)
	if thang_cho > 0:
		thang_cho -= dt
		if vao.get("luot", false) and thang_cho < 2.0: thang_cho = 0
		if thang_cho <= 0: ket_thang(); return
	if vao.get("kiep", false): goi_kiep()
	loang_duong(dt)
	if quai.size() < 120 or nhip_chan & 1 == 0 or luoi_n != quai.size(): xep_luoi()   # đông thì hai nhịp xếp lại một lần, trong một nhịp chẳng con nào đi quá 2 px
	cap_nhat_nguoi(dt, vao)
	if loi: NhanVat.buoc(self, dt)
	cap_nhat_kiep(dt)
	coi.buoc(dt)
	var tq_ := coi.tq()
	for w in bao:
		if VaoChau.im(self): continue   # đang ở trong châu hay đang trút: đòn thường nghỉ
		if Nghich.dang(self) and not w.has("phan"): continue   # Ngược Dòng: pháp bảo lặng đi cho tới khi sợi đứt, phân thân vẫn đánh
		if w.has("phan"): w.t -= dt; coi.danh(w, dt); continue
		if coi.dang_than(): ThanBinh.cho_than(w, dt); continue   # thân Cự Thần đánh bằng chân, pháp bảo nghỉ
		if t < tb_im and not ThanBinh.la(w.dang): continue   # cú lớn của thần binh: các món khác nín lặng
		w.t -= dt
		PhapBao.danh(self, w, dt, Vector2(x, y), 1.0); NhipLon.chay(self, w, dt)
	if cs.luc_kiem_khi > 0: PhapBao.kiem_khi(self, dt)
	cap_nhat_dan(dt * tb_he)
	if trang_thai != "choi": return
	if Nghich.dung_bay(self): for q in quai: q.px = q.x; q.py = q.y
	else: cap_nhat_quai(dt * tb_he * tq_)
	KhoiChieu.buoc(self, dt)
	CongPhapMoi.buoc(self, dt)
	if trang_thai != "choi": return
	if thang_cho <= 0 and t >= tb_im: nhip_ra(dt * tq_)
	cap_nhat_do(dt); mv.buoc(self, dt)
	hoan_the -= dt; hoan_max -= dt
	if the_duoc(): mo_the()
