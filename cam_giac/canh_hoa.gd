class_name CanhHoa
extends Node2D
## CẢNH HÓA DẠNG CUỐI, khoảnh khắc đỉnh của ván. Trận đứng yên, pháp bảo và công pháp lao vào nhau, nổ ra dạng cuối thật to
## giữa màn, tên bật ra từng chữ, rồi món vụt về tay và sóng quét sạch quái nhỏ quanh mình.
## Vẽ trên lớp giao diện. Tổng 2,55 giây; bấm bất kỳ đâu thì nhảy tới nhịp sóng quét (sớm nhất là khi đã thấy món và tên).
const T_NO := 0.62        # hai món chạm nhau
const T_TEN := 0.74       # tên bắt đầu bật
const T_VE := 1.72        # món vụt về người
const T_BUNG := 1.88      # sóng quét, trận chạy lại
const T_HET := 2.55
const SOM_NHAT := 1.0     # bấm sớm hơn thì nhớ lại, đợi tới đây mới bỏ qua
signal no_ra              # hai món chạm nhau
signal bung               # sóng quét, trận chạy lại
var C: Node
var t := -1.0
var ma := ""
var bao := ""
var phap := ""
var bm: Array = []
var ten := ""
var xin_bo := false
var nen := Node2D.new()
var tren := Node2D.new()
var vl := ShaderMaterial.new()

func _init(chinh: Node) -> void:
	C = chinh; visible = false; texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vl.shader = load("res://do-bong/hoa-dang.gdshader"); nen.material = vl
	nen.draw.connect(func() -> void: nen.draw_rect(Rect2(0, 0, C.gd.W, C.gd.H), Color.WHITE))
	tren.draw.connect(_ve_mon); add_child(nen); add_child(tren)

var hai := false           # hai dạng cuối nhập thành thần binh: xoáy vào nhau thay vì lao thẳng
func chay(ma_: String, bao_: String, phap_: String, hai_ := false) -> void:
	hai = hai_; ma = ma_; bao = bao_; phap = phap_; t = 0.0; xin_bo = false; visible = true
	bm = BaNhip.ba_mau(ma); ten = SL.ten("dang-cuoi", ma)
	for i in 3: vl.set_shader_parameter("c%d" % i, Vector3(Color(bm[i]).r, Color(bm[i]).g, Color(bm[i]).b))
	vl.set_shader_parameter("t_no", T_NO)
func dang() -> bool: return t >= 0.0                       # cảnh còn trên màn
func giu() -> bool: return t >= 0.0 and t < T_BUNG          # trận phải đứng yên
func bam() -> void: if giu(): xin_bo = true
func bo() -> void:
	if giu(): _tran(true)
	t = -1.0; visible = false
func _tran(ve: bool) -> void: C.sv_tran.render_target_update_mode = SubViewport.UPDATE_ALWAYS if ve and C.song else SubViewport.UPDATE_DISABLED   # trận đứng yên thì khỏi vẽ lại, nhường máy cho cảnh

func tinh(dt: float) -> void:
	if t < 0.0: return
	var cu := t
	t += dt
	if xin_bo and t >= SOM_NHAT and t < T_VE: t = T_VE
	if cu < T_NO and t >= T_NO: no_ra.emit()
	if cu < T_TEN and t >= T_TEN and t < T_VE: Tieng.hoa_ten()
	if cu < T_VE and t >= T_VE: Tieng.hoa_vut()   # bấm bỏ qua cũng đi qua đây, nên tiếng ngân tắt gọn
	if cu < 0.1 and t >= 0.1: _tran(false)
	if cu < T_BUNG and t >= T_BUNG: _tran(true); bung.emit()
	if t >= T_HET: bo(); return
	var g := _tam()
	var ra := clampf((t - T_VE) / 0.2, 0.0, 1.0)
	vl.set_shader_parameter("t", t); vl.set_shader_parameter("tam", g); vl.set_shader_parameter("co", Vector2(C.gd.W, C.gd.H))
	vl.set_shader_parameter("vong", 124.0 if C.gd.H > 470 or C.gd.W < 560 else 104.0)
	vl.set_shader_parameter("man", 0.88 * clampf(t / 0.16, 0.0, 1.0) * (1.0 - ra)); vl.set_shader_parameter("mo_", 1.0 - ra)
	vl.set_shader_parameter("nhe", C.dat.giam); vl.set_shader_parameter("chop", C.tg.chop_he)
	position = _rung(); nen.visible = ra < 1.0
	nen.queue_redraw(); tren.queue_redraw()

func _tam() -> Vector2:
	var H: float = C.gd.H
	return Vector2(roundf(C.gd.W / 2.0), roundf(H * (0.41 if C.gd.W >= 560 else 0.39)))
func _rung() -> Vector2:   # rung cả lớp ngay sau cú chạm, theo thanh Rung trong cài đặt
	var x := t - T_NO
	if x < 0.0 or x > 0.28 or C.dat.giam: return Vector2.ZERO
	var k: float = 9.0 * pow(1.0 - x / 0.28, 2.0) * C.tg.run_he
	return Vector2(sin(x * 170.0) * k, cos(x * 131.0) * k * 0.7).round()
func _hinh(m: String, g: Vector2, k: int, mau := Color.WHITE) -> void:   # phóng số nguyên quanh tâm g
	var q := Hinh.lay(m)
	if q == null: return
	var c := Vector2(q.rong, q.cao) * k
	tren.draw_texture_rect_region(q.tex, Rect2((g - c / 2.0).round(), c), Rect2(0, 0, q.rong, q.cao), mau)

func _ve_mon() -> void:
	var W: float = C.gd.W
	var g := _tam()
	if t < T_NO:   # pháp bảo từ trái, công pháp từ phải: hiện ra, nhích lùi lấy đà rồi lao vào nhau
		if hai: _ve_xoay(g, minf(W / 2.0 - 92.0, 200.0)); return
		var xa := minf(W / 2.0 - 92.0, 240.0)
		var hien := clampf(t / 0.12, 0.0, 1.0)
		for ben: int in [-1, 1]:
			var hm := ("hinh-to_phap-bao_%s_96" % bao) if ben < 0 else ("hinh-to_cong-phap_%s_96" % phap)
			for i: int in ([3, 2, 1, 0] if not C.dat.giam else [0]):
				var u := clampf((t - 0.14 - i * 0.022) / (T_NO - 0.14), 0.0, 1.0)
				var x := xa * (1.0 + 0.16 * sin(minf(u * 2.6, 1.0) * PI) - pow(u, 3.6)) + (1.0 - hien) * 60.0
				var s := 1.0 + 2.2 * smoothstep(0.55, 1.0, u)
				if i > 0 and u < 0.3: continue
				_hinh(hm, g + Vector2(ben * x, 0), 2, Color(s, s, s, hien if i == 0 else 0.34 - i * 0.08))
		return
	var v := t - T_NO
	if t < T_VE:
		var k := 4 if v < 0.034 else (3 if v < 0.084 else 2)       # đập xuống theo nấc phóng nguyên
		if W < 330: k = mini(k, 3)
		var s := 1.0 + 3.0 * clampf(1.0 - v / 0.13, 0.0, 1.0)
		var y := 0.0 if v < 0.3 else roundf(sin((v - 0.3) * 4.2) * 3.0)
		if ma == "dai-quy-ho-than" and k == 2: y = 34.0   # hình bán thân: tựa hẳn lên dải tên
		_hinh("hinh-to_dang-cuoi_%s_96" % ma, g + Vector2(0, y), k, Color(s, s, s))
	elif t < T_BUNG:   # hóa thành vệt sáng vụt về người
		var u := (t - T_VE) / (T_BUNG - T_VE)
		var n: Vector2 = (Vector2(C.tg.nmx(), C.tg.nmy() - 38) - C.tg.goc_v) * C.s / C.u
		for i: int in 6:
			var uu := maxf(0.0, u - i * 0.07)
			var p := g.lerp(n, uu * uu)
			var c := maxf(7.0, 74.0 * (1.0 - uu)) * (1.0 - i * 0.13)
			for lop: Array in [[1.0, bm[1]], [0.55, bm[2]]]:   # ngôi sao bốn cánh kéo theo đuôi
				var r: float = c * lop[0]
				var ds := PackedVector2Array()
				for j: int in 8: ds.append(p + Vector2.from_angle(j * PI / 4.0) * (r if j % 2 == 0 else r * 0.26))
				tren.draw_colored_polygon(ds, Color(lop[1], 1.0 - i * 0.16))
	_ve_ten(W, g)

func _ve_xoay(g: Vector2, xa: float) -> void:   # hai món lượn quanh nhau, vòng nhỏ dần và nhanh dần, để lại hai vệt cong rồi nhập làm một
	var hien := clampf(t / 0.14, 0.0, 1.0); var dau := func(tt: float) -> Array: var u := clampf((tt - 0.10) / (T_NO - 0.10), 0.0, 1.0); return [xa * (1.0 - pow(u, 2.4)) + (1.0 - hien) * 50.0, 7.6 * pow(u, 2.0)]
	for ben: int in [0, 1]:
		var vet := PackedVector2Array()
		for i in 14: var o: Array = dau.call(t - i * 0.014); vet.append(g + Vector2(cos(o[1] + ben * PI) * o[0], sin(o[1] + ben * PI) * o[0] * 0.56))
		for lop: Array in [[9.0, bm[0], 0.5], [5.0, bm[1], 0.8], [2.0, bm[2], 1.0]]:
			var p := PackedVector2Array(); var q := PackedVector2Array()
			for i in 14: var h_: Vector2 = (vet[mini(i + 1, 13)] - vet[maxi(i - 1, 0)]).normalized().orthogonal() * float(lop[0]) * (1.0 - i / 13.0); p.append(vet[i] + h_); q.append(vet[i] - h_)
			q.reverse(); p.append_array(q)
			if vet[0].distance_to(vet[13]) > 14.0: for i in 13: tren.draw_colored_polygon(PackedVector2Array([p[i], p[i + 1], p[26 - i], p[27 - i]]), Color(lop[1], lop[2] * hien)) if absf((p[i + 1] - p[i]).cross(p[26 - i] - p[i])) > 0.5 else null
		var s := 1.0 + 2.2 * smoothstep(0.62, 1.0, t / T_NO)
		_hinh("hinh-to_dang-cuoi_%s_96" % (bao if ben == 0 else phap), vet[0], 2 if t < T_NO * 0.8 else 1, Color(s, s, s, hien))
func _ve_ten(W: float, g: Vector2) -> void:   # dải tối kẻ vàng mở từ giữa ra, tên rơi xuống từng chữ
	if t < T_TEN: return
	var v := t - T_TEN
	var mo := clampf(v / 0.13, 0.0, 1.0); mo = 1.0 - pow(1.0 - mo, 3.0)
	var tat := clampf((T_HET - t) / 0.25, 0.0, 1.0)
	var co := 44
	var f: Font = Hinh.chu_to
	while co > 24 and f.get_string_size(ten, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x > W - 36: co -= 4
	var y := g.y + (128.0 if W < 560 or C.gd.H > 470 else 112.0)
	var cao := 60.0
	var nr := roundf(minf(W / 2.0, 330.0) * mo)
	for i: int in 4:   # hai đầu dải nhạt dần theo nấc
		var x := roundf(nr * (1.0 - i * 0.07))
		tren.draw_rect(Rect2(g.x - x, y, x * 2, cao), Color("0b0a18", 0.34 * tat))
	for c: Array in [[0.0, "9a6028"], [1.0, "ffd86c"], [cao - 2, "ffd86c"], [cao - 1, "9a6028"]]: tren.draw_rect(Rect2(g.x - nr, y + c[0], nr * 2, 1), Color(c[1], tat))
	for ben: int in [-1, 1]:   # hạt thoi hai đầu
		for i: int in 4: tren.draw_rect(Rect2(g.x + ben * (nr - 4) - 3 + i, y - 3 + i, 7 - i * 2, 1), Color("fff0ac", tat)); tren.draw_rect(Rect2(g.x + ben * (nr - 4) - 3 + i, y + 3 - i, 7 - i * 2, 1), Color("fff0ac", tat))
	var nho := SL.chu("the.than-binh" if hai else "the.dang-cuoi")   # nhãn nhỏ nằm trên nẹp vàng phía dưới, không chạm dấu của tên
	var fn: Font = Hinh.chu_nho
	var rn := roundf(fn.get_string_size(nho, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x)
	if mo > 0.9:
		tren.draw_rect(Rect2(g.x - rn / 2 - 9, y + cao - 9, rn + 18, 18), Color("0b0a18", tat)); tren.draw_rect(Rect2(g.x - rn / 2 - 9, y + cao - 9, rn + 18, 18), Color("9a6028", tat), false, 1)
		tren.draw_string(fn, Vector2(roundf(g.x - rn / 2.0), y + cao + 5), nho, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("ffd86c", tat))
	var x0 := roundf(g.x - f.get_string_size(ten, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x / 2.0)
	for i: int in ten.length():
		var u := clampf((v - 0.05 - i * 0.016) / 0.1, 0.0, 1.0)
		if u <= 0.0: break
		var p := Vector2(x0 + roundf(f.get_string_size(ten.substr(0, i), HORIZONTAL_ALIGNMENT_LEFT, -1, co).x), y + 43 - roundf(26.0 * (1.0 - u) * (1.0 - u)))
		for q: Vector2 in [Vector2(2, 0), Vector2(-2, 0), Vector2(0, 2), Vector2(0, -2), Vector2(2, 2)]: tren.draw_string(f, p + q, ten[i], HORIZONTAL_ALIGNMENT_LEFT, -1, co, Color("0b0a18", tat))
		tren.draw_string(f, p, ten[i], HORIZONTAL_ALIGNMENT_LEFT, -1, co, Color(Color.WHITE.lerp(Color("ffe9a0"), clampf((v - i * 0.016 - 0.2) / 0.2, 0.0, 1.0)), tat))
