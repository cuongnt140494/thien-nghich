class_name PhanUng
extends RefCounted
# QUÁI PHẢN ỨNG VỚI CÚ LỚN: trúng thì khựng một thoáng, rồi bị hất tung, cuốn đi, siết vào hay ép xuống, xong mới tan.
# Con sống: đứng hình trong lúc đó, chỗ đứng đổi thật. Con đã chết: chỉ còn là hình, đi hết phản ứng rồi mới chạy khung tan.
# Số của từng chiêu ở dang_cuoi.<mã>.nhip_lon.phan_ung:
# kieu: hat (hất tung), cuon (xoáy quanh tâm), loi (kéo theo hướng đòn), siet (kéo vào tâm), ep (đè bẹp), khung (đứng hình). lau: giây.
# neo: mắc vào điểm (x, y, cao) quanh tâm đòn. doi: tách đôi theo vết chém. hoa: vỡ thành chùm hoa.
# tay: bị tay quỷ bốc, theo điểm từng khung của hình rồi bay tới "dich".
# noi: nổi bẫng từ "thap" tới "cao" px rồi đáp êm. giay: cháy từ đầu xuống như giấy (cl_hoa_dang.gd).
# nhac: nhấc lên treo rồi quật xuống ở cuối.
# nuot: trượt vào tâm càng gần càng nhanh, người ngả về tâm, rồi co nhỏ xoay tít chui vào chấm. mat: chui vào con mắt tối đang bay (b). phun: từ chấm văng ra theo hướng đòn, to lại như cũ.
# tran: đè số con tối đa. cao: px lên cao. xa: px bị đẩy. goc: vòng xoay (radian). gan: kéo vào tâm mấy phần. nut: đất nứt.
const KHUNG := 0.06       # khựng trước khi bay
const TOI_DA := 90        # con sống được tính cùng lúc, quá thì chỉ khựng
static func cua(v: Van, ma: String) -> Dictionary: return v.S.dang_cuoi.get(ma, {}).get("nhip_lon", {}).get("phan_ung", {})
static func dai(da: Dictionary) -> float: return KHUNG + float(da.lau) if not da.is_empty() else 0.0
# lệch bao nhiêu so với chỗ trúng, ở giây t sau cú đánh. o: x0 y0 chỗ trúng, gx gy tâm đòn, so: số riêng của con
static func lech(da: Dictionary, o: Dictionary, t: float) -> Vector3:
	if Giam.KIEU.has(da.kieu): return Giam.lech(da, o, t)
	if da.kieu == "phun":   # trúng đòn giữa chừng (tre) thì bay tiếp đúng đường cũ
		var tre: float = da.get("tre", 0.0); var c := _phun(da, o, t + tre)
		if tre > 0: var c0 := _phun(da, o, tre); c.x -= c0.x; c.y -= c0.y
		return c
	if da.has("ngay"): return da.f.call(o, t)   # chạy ngay, không khựng: con đang ở trên cao không rớt xuống một nhịp
	var u := clampf((t - KHUNG) / float(da.lau), 0.0, 1.0)
	if u <= 0.0: return Vector3.ZERO
	var e := 1 - (1 - u) * (1 - u); var rieng := 0.72 + 0.56 * fposmod(o.so * 0.618, 1.0)
	var len_: float = float(da.get("cao", 0)) * rieng * 4 * u * (1 - u)
	var p := Vector2(o.x0 - o.gx, o.y0 - o.gy)
	match String(da.kieu):
		"ham": return da.f.call(o, t)   # đường bay tự viết: f(o, t) -> Vector3(lệch x, lệch y, cao)
		"hat": var d := (p.normalized() if p.length() > 6 else Vector2.from_angle(o.so * 2.4)) * float(da.get("xa", 20)) * rieng * e; return Vector3(d.x, d.y, len_)
		"loi": var d: Vector2 = o.get("huong", Vector2.ZERO) * float(da.get("xa", 40)) * rieng * e; return Vector3(d.x, d.y, len_)
		"cuon": var d := p.rotated(float(da.get("goc", 1.2)) * e) * (1 - float(da.get("gan", 0.1)) * e) - p; return Vector3(d.x, d.y, len_)
		"neo":   # mắc lên một điểm trên cành, đung đưa
			var n := Vector2(o.gx + da.x, o.gy + da.y) - Vector2(o.x0, o.y0); var k := smoothstep(0.0, 0.32, u); return Vector3(n.x * k + 5 * k * sin(t * 9 + o.so), n.y * k, float(da.cao) * k)
		"lua":   # lụa quấn kéo tới điểm neo, phướn giật thì bay lên theo (lệch nhau một chút), rồi quật xuống cùng lúc
			var n := Vector2(o.gx + da.x, o.gy + da.y) - Vector2(o.x0, o.y0); var k := smoothstep(0.0, 1.0, minf(1.0, (t - KHUNG) / 0.09)); var T: float = da.tu + t; var z := 0.0; var B: Array = da.bang
			T -= da.tre * clampf((0.9 - T) / 0.2, 0.0, 1.0)
			for i in B.size() - 1: if T >= B[i][0] and T <= B[i + 1][0]: z = lerpf(B[i][1], B[i + 1][1], (T - B[i][0]) / (B[i + 1][0] - B[i][0])); break
			return Vector3(n.x * k + (3 * sin(t * 16 + o.so) if z > 60 else 0.0), n.y * k, z)
		"nhac": var d := -p * float(da.get("gan", 0.0)) * e; return Vector3(d.x, d.y, float(da.get("cao", 60)) * rieng * smoothstep(0.0, 0.3, u) * (1 - smoothstep(0.88, 1.0, u)))   # nhấc lên, treo đó, cuối cùng quật xuống
		"noi":   # nhẹ bẫng: rời đất chậm, lơ lửng dập dềnh, cuối cùng đáp xuống êm
			var n := smoothstep(0.0, 0.34, u) * (1 - smoothstep(0.82, 1.0, u)); return Vector3(5 * n * sin(t * 1.3 + o.so), 4 * n * sin(t * 1.1 + o.so * 2.0), n * (lerpf(da.thap, da.cao, fposmod(o.so * 0.618, 1.0)) + 2.5 * sin(t * 2.6 + o.so)))
		"siet": var d := -p * float(da.get("gan", 0.45)) * e; return Vector3(d.x, d.y, len_)
	return Vector3.ZERO
static func bep(da: Dictionary, t: float) -> float:   # độ bẹp 0 tới 1, chỉ kiểu ép
	if Giam.KIEU.has(da.kieu): return Giam.ep(da, t)
	if da.kieu != "ep" or t < KHUNG: return 0.0
	return minf(1.0, (t - KHUNG) * 14.0)
static func _phun(da: Dictionary, o: Dictionary, t: float) -> Vector3:   # bật ra ngay, không khựng: nhanh lúc đầu, chậm dần, mỗi con lệch nét mực một chút
	var w := clampf(t / (dai(da) + float(da.get("tre", 0.0))), 0.0, 1.0); var f := 1 - pow(1 - w, 2.2); var h: Vector2 = o.huong; var l: float = f * float(da.xa) * lerpf(0.42, 1.15, fposmod(o.so * 0.618, 1.0)); var b: float = f * float(da.toe) * (2 * fposmod(o.so * 0.382, 1.0) - 1)
	return Vector3(h.x * l - h.y * b, h.y * l + h.x * b, float(da.tu_cao) * (1 - w) * (1 - w) + float(da.cao) * (0.7 + 0.6 * fposmod(o.so * 0.27, 1.0)) * 4 * w * (1 - w))
static func co(da: Dictionary, t: float) -> float: return lerpf(0.2, 1.0, smoothstep(0.0, 0.17, t + float(da.get("tre", 0.0)))) if da.kieu == "phun" else 1.0   # cỡ lúc vẽ
static func _dang(q, da: Dictionary, o: Dictionary, t: float) -> void:   # da có thể mang thêm: "co": Callable(o, t) -> cỡ, "ng": Callable(o, t) -> ngả, "nh": Color hay Callable(o, t) -> Color
	var a = da.get("co"); var b = da.get("ng"); var c = da.get("nh")
	q.bco = a.call(o, t) if a is Callable else 1.0; q.bng = b.call(o, t) if b is Callable else 0.0; q.bnh = c.call(o, t) if c is Callable else (c if c is Color else Color.WHITE)
static func dang_bay(t: Hinh.Tam) -> int: return clampi(int(t.cot * 0.22), 1, t.cot - 1)   # khung mất đà của tấm chết
static func dat(v: Van, q: Quai, g: Vector2, huong: Vector2, de := false) -> void:   # de: thay phản ứng đang dở
	var da: Dictionary = v.da_lon
	if da.kieu == "giay": q.chay_t = v.t; return   # cháy sém tại chỗ, phản ứng đang có (nổi, treo) giữ nguyên
	if (q.bac == "boss" and da.get("kieu", "") != "khuyu") or v.pu.size() >= (260 if da.has("dong") else int(da.get("tran", TOI_DA))) or q.tt != 0 or q.bi_boc > 0: v.choang(q, 0.12); return
	if q.pu:
		if not de: return
		q.pu_o.q = null; q.z = maxf(0.0, q.z * 0.2)
		if q.cbv: q.co = 1.0; q.ng = 0.0; q.nhm = Color.WHITE; q.cbv = false
	q.pu = true; v.choang(q, dai(da) * (2.0 if q.bac != "" else 1.0))
	q.bco = 1.0; q.bng = 0.0; q.bnh = Color.WHITE   # phản ứng mới đè phản ứng cũ
	v.pu.append({"z0": q.z, "q": q, "da": da, "t": 0.0, "x0": q.x, "y0": q.y, "gx": g.x, "gy": g.y, "so": q.id, "huong": huong, "hs": 0.5 if q.bac != "" else 1.0, "c": Vector3.ZERO}); q.pu_o = v.pu[-1]
static func goi(v: Van, ds: Array, g: Vector2, da: Dictionary, huong := Vector2.ZERO, de := false) -> void:   # chỉ phản ứng, chưa mất máu: nhấc cả bầy lên trước, lát nữa mới đánh
	v.da_lon = da
	for q in ds: dat(v, q, g, huong, de)
	v.da_lon = {}
static func tha(v: Van, ds: Array) -> void:   # bỏ phản ứng đang dở, con quái trở lại như thường ngay tại chỗ
	for q: Quai in ds:
		if q.pu: q.pu_o.q = null; q.pu = false; q.troi_t = 0.0
		q.z = 0.0; q.ep = 0.0; q.co = 1.0; q.ngh = 0.0; q.bco = 1.0; q.bng = 0.0; q.bnh = Color.WHITE
	v.pu = v.pu.filter(func(o: Dictionary) -> bool: return o.q != null)
static func chay(v: Van, dt: float) -> void:
	var n := 0
	for o in v.pu:
		if o.q == null: continue
		var q: Quai = o.q; o.t += dt
		if q.chet: q.pu = false; continue
		if o.da.kieu == "nuot" or o.da.kieu == "mat":
			if o.t >= dai(o.da) or (o.da.kieu == "mat" and o.da.b.het): q.z = 0.0; q.co = 1.0; q.ngh = 0.0; q.pu = false; continue
			if o.da.kieu == "nuot": _nuot(q, o)
			else: _mat(q, o)
			v.pu[n] = o; n += 1; continue
		if o.da.kieu == "tay":
			_tay(v, q, o)
			if o.t >= dai(o.da): q.z = 0.0; q.pu = false; continue
			v.pu[n] = o; n += 1; continue
		var c := lech(o.da, o, o.t) * float(o.hs)
		q.x += c.x - o.c.x; q.y += c.y - o.c.y; q.z = c.z; o.c = c; q.ep = bep(o.da, o.t); q.co = co(o.da, o.t); q.ngh = 0.0
		_dang(q, o.da, o, o.t)
		if o.t >= dai(o.da): q.bco = 1.0; q.bng = 0.0; q.bnh = Color.WHITE   # xong phản ứng
		if o.t >= dai(o.da): q.co = 1.0; q.ng = 0.0; q.nhm = Color.WHITE; q.cbv = false
		if o.t >= dai(o.da) and not Giam.tiep(v, q, o): q.z = 0.0; q.ep = 0.0; q.co = 1.0; q.pu = false; continue
		v.pu[n] = o; n += 1
	v.pu.resize(n)
static func _tay(v: Van, q: Quai, o: Dictionary) -> void:   # nằm trong tay quỷ: đi theo từng khung của bàn tay, rồi bay tới chỗ bị ném
	var da: Dictionary = o.da; var T: float = da.boc + o.t; var g: float = o.so * 2.4
	if T < da.nem or not da.has("dich"):
		var k: Array = da.diem[clampi(int(T * 25), 0, da.diem.size() - 1)]; var r := 10.0 + 7.0 * fposmod(o.so * 0.618, 1.0)
		if T > da.bop: r *= lerpf(1.0, 0.6, minf(1.0, (T - da.bop) / 0.12))
		var rung := 1.5 * sin(T * 90 + o.so) if T > da.bop else 0.0
		var x1: float = v.x + k[0] * da.ben + cos(g) * r + rung; var y1: float = v.y + 136 + sin(g) * 3; var z1: float = 50.0 - k[1] + sin(g) * r * 0.7
		var u := minf(1.0, o.t / 0.12); q.x = lerpf(o.x0, x1, u); q.y = lerpf(o.y0, y1, u); q.z = maxf(0.0, lerpf(o.z0, z1, u)); o["hx"] = q.x; o["hy"] = q.y; o["hz"] = q.z
	else:
		var u := clampf((T - da.nem) / (da.roi - da.nem), 0.0, 1.0); var d: Vector2 = da.dich + Vector2(cos(g) * 26, sin(g) * 20)
		q.x = lerpf(o.hx, d.x, u); q.y = lerpf(o.hy, d.y, u); q.z = lerpf(o.hz, 0.0, u * u) + 30 * 4 * u * (1 - u)
	q.px = q.x; q.py = q.y
static func _nuot(q: Quai, o: Dictionary) -> void:   # đặt thẳng chỗ đứng mỗi bước, bầy chen nhau không đẩy lệch được. Con ở phía trước vòng dần ra sau, để con mắt không bị bầy che
	if o.da.has("duong"): o.da.duong.call(q, o); return   # chiêu tự viết đường vào (Khai Lò)
	var da: Dictionary = o.da; var T: float = da.tu + o.t; var p := Vector2(o.x0 - o.gx, o.y0 - o.gy); var d := p.length(); var a := p.angle(); var so := fposmod(o.so * 0.618, 1.0)
	var vanh := minf(d, 34 + 44 * so); var u := clampf(o.t / ((da.co - da.tu) * lerpf(0.5, 1.0, minf(1.0, d / da.r))), 0.0, 1.0); var e := u * u * (1.5 - 0.5 * u)   # gần thì tới trước, càng tới gần càng lao nhanh
	var w := clampf((T - da.co - 0.05 * so) / (da.lang - da.co - 0.05), 0.0, 1.0); var l := lerpf(d, vanh, e) * (1 - w * w); a += 1.0 * e + 3.4 * w * w
	q.x = o.gx + cos(a) * l; q.y = o.gy + sin(a) * l * (lerpf(1.0, -0.2, e) if sin(a) > 0 else 1.0) - 5 * e; q.co = lerpf(1.0, 0.2, w) if w < 1 else 0.0; q.z = lerpf(0.0, 16.0, minf(1.0, u * 2.5)) + (da.cao - 16.0) * w
	q.ngh = -0.62 * clampf(cos(a) * l / 40.0, -1.0, 1.0) * minf(1.0, e * 2.2) * (1 - w) + (11.0 * w * w * (1 if o.so % 2 == 0 else -1))
static func _mat(q: Quai, o: Dictionary) -> void:   # chui vào con mắt tối đang bay
	var b: Dictionary = o.da.b; var u := clampf(o.t / 0.2, 0.0, 1.0); var a := Vector2(o.x0, o.y0); var c := Vector2(b.x, b.y); var p := a.lerp(c, u * u) + (c - a).orthogonal() * 0.5 * sin(PI * u)
	q.x = p.x; q.y = p.y; q.z = 22.0 * u; q.co = lerpf(1.0, 0.15, u) if u < 1 else 0.0; q.ngh = 7.0 * u * u * (1 if o.so % 2 == 0 else -1)
# hình của con đã chết: đặt chỗ mới trước khi xếp thứ tự vẽ
static func xac(o: Dictionary) -> void:
	var t: float = minf(o.t, o.pl); var c := lech(o.da, o, t)
	o.x = o.x0 + c.x; o.y = o.y0 + c.y; o.z = (0.0 if o.da.has("ngay") else o.z0 * maxf(0.0, 1 - t * 5)) + c.z; o.ep = bep(o.da, t); o["co"] = co(o.da, t)
	if o.q is Quai: _dang(o.q, o.da, o, t)
