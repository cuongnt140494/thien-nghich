extends Node
# KIỂM NÚT BƯỚC VÀO CHÂU: res://thu/vc_kiem.tscn, chạy không cần màn hình
const G := {"hat": 611, "cap_kiep": 1, "rong": 737.0, "cao": 1256.0, "dien_thoai": true}
var hong := 0
func kt(dk: bool, ten: String) -> void:
	if not dk: hong += 1
	print("  ", "dat  " if dk else "HONG ", ten)
func moi(cg := 2, kiep := 1) -> Van:
	var g := G.duplicate(); g.cap_kiep = kiep; var v := Van.new(g); v.canh_gioi = cg; v.t = 200.0; v.hen_q = 0.0; v.can_khi = 1e12; v.tinh_chi_so(); v.mau = v.cs.mau; return v
func chay(v: Van, giay: float, vao := {}) -> Dictionary:   # trả về các tin đã gặp
	var co := {}; var v1 := vao
	for i in int(giay * 60):
		if v.trang_thai == "the": co["the_luc"] = VaoChau.dang(v); return co
		v.buoc(1.0 / 60, v1); v1 = {}
		for e in v.su_kien: co[e.k] = int(co.get(e.k, 0)) + 1
		v.su_kien.clear()
	return co
func _ready() -> void:
	await get_tree().process_frame
	print("1. trum day mau, do manh nhat"); trum()
	print("2. nut")
	var v := moi(); v.coi.hanh = 3; var c := chay(v, 0.5, {"luot": true}); kt(c.has("vc-hut") and not c.has("vc-vao"), "chua day thi bam khong vao")
	v = moi(3); v.coi.hanh = 5; v.ng_huong = ""; v.cho_len = 0; c = chay(v, 70.0); kt(not c.has("chau-mo") and v.coi.hanh == 5, "day thi cho bam, chau khong tu mo"); kt(v.luot_con <= 1, "khong con so luot luot"); kt(not c.has("nghich"), "khong con Nguoc Dong")
	v.mo_the(); kt(v.trang_thai != "the" or v.the.kieu != "nguoc-dong", "Nguyen Anh khong con hoi re huong")
	v = moi(); v.coi.hanh = 5; var m0 := v.mau
	for i in 40: v.ra_quai("xac-luyen", v.x + 40 * cos(i), v.y + 40 * sin(i))
	c = chay(v, 0.9, {"luot": true}); kt(c.has("vc-vao") and v.mau >= m0 and not c.has("trung-don"), "o trong chau khong ai danh trung"); kt(not c.has("ra-don"), "phap bao khac lang di")
	c = chay(v, 3.0); kt(c.get("vc-phong", 0) == 10 and c.get("vc-giang", 0) == 1 and c.has("vc-xong") and v.coi.vc.is_empty(), "du muoi nhat roi ve binh thuong"); kt(v.coi.hanh <= 1, "dung xong thi chau can")
	v = moi(); v.coi.hanh = 5; v.cho_len = 1; v.hoan_the = 0.0
	chay(v, 0.05, {"luot": true}); v.trang_thai = "choi"; kt(VaoChau.dang(v) and not v.the_duoc(), "the len cap doi trut xong"); chay(v, 3.0); v.trang_thai = "choi"; v.the = {}; kt(v.the_duoc(), "trut xong thi the ra")
	v = moi(); v.coi.hanh = 1; v.coi.nap = 0.0; v.tra_luot(); kt(v.coi.nap > 0.3, "ne sat thi chau day them")
	v = moi(); var n1 := v.coi.nap; v.coi._nap(1.0); n1 = v.coi.nap - n1; v.coi.nap = 0.0; v.cs["hoi_luot"] = 0.4; v.coi._nap(1.0); kt(v.coi.nap > n1 * 1.35, "hoi chieu nhanh thi chau day som")
	print("3. van do")
	for luc: float in [0.1, 0.6, 1.3, 1.9]:
		v = moi(3); v.coi.hanh = 5; chay(v, luc, {"luot": true}); v.trang_thai = "choi"; var d = JSON.parse_string(JSON.stringify(v.dong_goi())); var w := Van.new(G.duplicate()); w.mo_goi(d); w.can_khi = 1e12; w.cho_len = 0
		c = chay(w, 4.0, {"luot": true}); kt(w.coi.hanh <= 1 and c.has("vc-vao") and c.has("vc-xong"), "luu giua chung %.1f giay, mo lai chau con day, bam duoc" % luc)
	v = moi(3); v.ng_huong = "sau"; v.coi.hanh = 2; v.luot_con = 0; v.luot_hoi = 5.0; var d2 = JSON.parse_string(JSON.stringify(v.dong_goi())); var w2 := Van.new(G.duplicate()); w2.mo_goi(d2); w2.can_khi = 1e12; w2.cho_len = 0; c = {}
	for i in 20: w2.mau = w2.cs.mau; w2.trang_thai = "choi"; c.merge(chay(w2, 1.0, {"luot": true}))
	kt(not c.has("nghich") and not c.has("nghich-huong") and w2.t > v.t + 19, "van do cu dang co huong re cua Nguoc Dong")
	print("VAO CHAU hong ", hong); get_tree().quit(1 if hong else 0)
func trum() -> void:
	var v0 := moi(); var ds := []
	for m in v0.S.quai: if v0.S.quai[m].hang == "boss": ds.append(m)
	for ca in [[1, 1.0], [6, 1.0], [1, 60.0]]:   # lượt cuối nhân sát thương sáu mươi lần để chắc mức chặn luôn giữ
		var kiep: int = ca[0]
		for b in ds:
			var v := moi(4, kiep); v.cap = 45; v.t = 580.0; v.bao.clear()
			for m in v.S.phap_bao.keys().slice(0, 4): v.them_bao(m); v.bao[-1].cap = 7; v.bao[-1].dang = v.dang[m].values()[0]; v.bao[-1]["tt"] = true; v.bao[-1]["quy"] = 3
			v.tinh_chi_so(); v.mau = v.cs.mau; v.coi.hanh = 5
			for q in v.quai: q.chet = true
			v.ra_quai(b, v.x + 150, v.y + 10); var q: Quai = v.quai[-1]
			if q.ma != b: print("  bo ", b); continue
			var bac := q.bac; var m1 := q.mau_max; q.mau = m1
			for i in 60 * 4:   # chỉ loạt đòn đánh, pháp bảo khác nghỉ hẳn
				for w in v.bao: w["t"] = 9.0
				v.mau = v.cs.mau; v.trang_thai = "choi"; v.cho_len = 0; v.cs["sat_thuong"] = v.cs.sat_thuong if i else v.cs.sat_thuong * float(ca[1]); v.buoc(1.0 / 60, {"luot": i == 0}); v.su_kien.clear()
				if not VaoChau.dang(v) and i > 5: break
			var mat := 1.0 - q.mau / m1; kt(not q.chet and mat <= 0.62, "kiep %d x%d %s (%s, %d mau): mat %d%%" % [kiep, int(ca[1]), b, bac, int(m1), int(mat * 100)])
