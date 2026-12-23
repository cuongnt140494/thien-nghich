class_name TheGioi
extends Node2D
# VẼ TRẬN ĐÁNH ở cỡ gốc 1x, sau đó phóng lên theo số nguyên. Chỉ đọc trạng thái của Van, không đổi luật.
# Thứ tự lớp theo thong-so.json ro_rang.thu_tu_ve: nền, vết tro, hiệu ứng đất của mình, báo trước đòn quái, đồ rơi và người và quái,
# hiệu ứng bay của mình, đạn quái, số sát thương.
class Lop extends Node2D:
	var f: Callable
	func _draw() -> void: f.call(self)
class ManhNen extends Node2D:
	var f: Callable
	func _draw() -> void: f.call(self)
class Hat:
	var x := 0.0
	var y := 0.0
	var z := 0.0
	var vx := 0.0
	var vy := 0.0
	var vz := 0.0
	var g := 0.0
	var t := 0.0
	var lau := 0.5
	var mau: PackedColorArray
	var nm := 1            # số màu
	var c := 1.0
const O := 48
const MK := 8                      # một mảnh nền 8 x 8 ô
const MAU := {
	"kiem": ["1c4a6c", "3a8cac", "7cd0de", "c4f6f4", "e8fffc"], "hon": ["1a1740", "342d6c", "5a4f9c", "887cc6", "b8aee8", "e4defc"],
	"xuan": ["143022", "266034", "549a3c", "98cc52", "dcf48c"], "loi": ["1f5fc4", "7cc8f8", "f4fcff"], "muc": ["05040c", "110e1e", "211e38", "3a365c", "625e8c", "e8f0ff"],
	"cam": ["5c2e22", "c8842a", "ffd86c", "fff6c4"], "nghich": ["2c0a20", "641830", "a42c34", "dc5438", "f89a5c"], "lua": ["5a1028", "c23430", "f0603c", "ffa45c", "fff0ac"],
	"troi": ["342d6c", "a058ec", "f8ecff"], "dich": ["5a1028", "a63c5e", "e48c80", "f6d6cc"], "doc": ["26321c", "5c7434", "93a84e"], "go": ["2a1420", "5c2e22", "9a6028", "549a3c", "98cc52"]}
const HE := ["e2c884", "48a43c", "2f7cd8", "f0641e", "a4682c"]
const HE_MON := {"tan-suong-kiem": "kiem", "kiem-ha": "kiem", "dan-loi-kiem": "loi", "am-hon-kiem-tran": "hon", "dan-hon-phuon": "hon", "hon-trieu": "hon", "toa-hon-phuon": "hon", "dai-quy-ho-than": "nghich",
	"kho-moc-chau": "xuan", "kho-moc-phung-xuan": "go", "ho-phach-phong-than": "cam", "van-nien-luan": "go", "thiem-loi-an": "loi", "thien-loi-vong": "loi", "coc-kien-troi": "loi", "an-lac-dinh-son": "cam",
	"co-dang-hoa": "lua", "ngu-hoa-luan": "lua", "hoa-hoa-vi-lao": "lua", "hoa-dang-tien-hon": "lua", "dap-anh-hai": "muc", "that-bo-doan-anh": "muc", "luu-anh-dong-hanh": "muc", "mac-lien-bo": "muc",
	"luyen-hon": "hon", "loi-dao": "loi", "luot-chem": "kiem", "nghich": "kiem", "dot-pha": "kiem", "hoi-sinh": "kiem"}
var v: Van
var CG: Dictionary
var D := 0.53
var rong := 960
var cao := 540
var ngam := 1.0                    # máy quay nhích vào nhân vật (thần binh)
var muc_in := 0.0                  # còn mấy giây khung mực
var goc_v := Vector2.ZERO          # góc trên trái đã làm tròn
var goc_that := Vector2.ZERO        # góc chưa làm tròn
var le := Vector2.ZERO             # phần lẻ, 0 tới 1 px gốc
var lech := Vector2.ZERO           # nhìn trước theo hướng chạy
var lech_v := Vector2.ZERO
var tre := Vector2.ZERO            # màn tụt lại phía sau lúc vọt
var n_cu := Vector2.ZERO
var huong_nhin := Vector2.ZERO
var chan_cu := -1
const NHIN_TRUOC := 20.0
const NHIN_NHANH := 3.2
var run := 0.0                     # chấn động 0..1
var run_he := 1.0
var chop_he := 1.0
var giat := Vector2.ZERO
var tg := 0.0
var a := 1.0                       # phần nội suy giữa hai bước tính
var a_ng := 1.0                   # như a nhưng cho riêng người chơi, 1 là chỗ mới nhất, lớn hơn 1 là trôi thêm
var muc := {"hat": 1.0, "hat_toi_da": 900, "vet_tro": 90, "bong_luot": 2}
var hat_he := 1.0                  # chinh.gd bóp xuống ngay lúc máy đuối, xem _do_ban
var so_dam := SoDam.new()
var hu: Array[Dictionary] = []     # hiệu ứng đang chạy
var hat: Array[Hat] = []
var tro: Array[Dictionary] = []
var so: Array[Dictionary] = []
var dang := DangHang.new()         # tiểu nhân của Nguyên Anh, bóng nguyên thần và ý cảnh của Hóa Thần
var bong_l: Array[Dictionary] = []
var nen: Array[Node2D] = []
var manh := {}
var lop_dat: Lop
var lop_than: Lop
var lop_tren: Lop
var lop_so: Lop
var lop_suong: Lop
var suong_a := 0.0
var mv_h := {}                       # vật thử thách đang có mặt, xem mv_thu_ve.gd
var lop_dau: Lop                   # đánh dấu chỗ người đứng cho trai-man.gdshader
var nang_may := 0.0
var n_that := Vector2.ZERO         # chỗ người chơi đứng, chưa làm tròn
var nuoc_k := 0
var chet_giay := 0.0
var chop_nguoi := 0.0
var sang_vien := 0.0
var len_t := -1.0                  # đang lóe sáng vì lên cấp
var vung_t := -1.0                 # đang vung kiếm
var dp_t := -1.0                   # đang đột phá
var guc_t := -1.0
var xuong_t := 0.0
var tron := PackedVector2Array()
var tron_l := PackedVector2Array()
var ruong_ds: Array = []
var goi_ds: Array = []             # đồ quý trên đất: vẽ trên cả bầy quái (do_quy.gd)
var bay_ds: Array = []             # đồ cả bãi đang bị gọi về
var qs: Array[Quai] = []           # quái trong khung ở khung hình này và chỗ vẽ của từng con
var qv := PackedVector2Array()
var phu_nguoi := 0                 # đã có mấy hiệu ứng to phủ lên người trong khung này
const BONG_BAY := Color(0.03, 0.04, 2.086, 0.8)   # bóng của con đang bị hất lên: đậm hơn để thấy nó rời đất
const BONG_NHO := Color(0.03, 0.04, 2.086, 0.38)
var dem_ve := 0
var vat_lieu: ShaderMaterial
var du_manh := false
var canh: CanhDat                  # đêm hồn, trời chiều quanh một chiêu (canh_dat.gd)
var kim: Array = []                # bóng kim đang quét (nhat_quy.gd)
var toi_dat := 0.0                 # đất đang tối bao nhiêu: cây, đá tối theo, người và quái thì không
const CS := Color(1, 1, 1, 7)       # hiệu ứng của mình sau lưng người
const CV := Color(1, 1, 1, 9)       # cây, đá, cột đứng trước người: thưa quanh người, không theo thanh độ đậm pháp bảo
var ngve := NghichVe.new()          # chiêu Nghịch
var chuong := ChuongHo.new()       # Chuông Hộ Thân lúc che người
const CM := Color(1, 1, 1, 3)       # hiệu ứng của mình: thưa pixel trong vòng quanh người (xem pixel.gdshader)
var that := 1.0                  # Thủy Nguyệt Cung đổi thật giả: quái thật còn rõ bao nhiêu (1 là như thường), thần binh ghi lại ở mỗi khung
var that_ng := 1.0               # cũng vậy, cho thân người chơi (nét viền quanh người luôn vẽ đủ)
var sau_nguoi := false             # đang vẽ những thứ nằm trước mặt người
var ng_t: Hinh.Tam                 # tấm và khung người chơi đang dùng, để vẽ lại nét viền trên cùng
var ng_k := 0
var chi_ve := ""                   # chỉ để đo độ rõ: "nguoi" hoặc "bao"

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for i in 32: tron.append(Vector2.from_angle(i / 32.0 * TAU))
	tron_l = tron.duplicate(); tron_l.append(tron[0])
	for i in 5:
		var n := Node2D.new(); add_child(n); nen.append(n)
	var sh := ShaderMaterial.new(); sh.shader = load("res://do-bong/pixel.gdshader")
	sh.set_shader_parameter("bang_mau", load("res://hinh/bang-mau.png"))
	nen[4].material = sh; vat_lieu = sh
	lop_dat = Lop.new(); lop_dat.f = ve_dat; lop_dat.material = sh; add_child(lop_dat)
	canh = CanhDat.new(self)
	lop_than = Lop.new(); lop_than.f = ve_than; lop_than.material = sh; add_child(lop_than)
	MvVe.dat_suong(self)   # sương của trọng thứ tư: trên thân, dưới lớp bay
	lop_tren = Lop.new(); lop_tren.f = ve_tren; lop_tren.material = sh; add_child(lop_tren)
	lop_dau = Lop.new(); lop_dau.f = _dau_nguoi; add_child(lop_dau)
	var sd := ShaderMaterial.new(); sd.shader = load("res://do-bong/dau-nguoi.gdshader"); lop_dau.material = sd
	lop_so = Lop.new(); lop_so.f = ve_so; add_child(lop_so)

func vao_van(v_: Van) -> void:
	v = v_; CG = v.CG; D = v.S.don_vi.he_so_doc; chuong.xoa(); ngve.xoa()
	canh.ds.clear(); kim.clear(); dang.xoa(); quy_cho.clear(); hu.clear(); hat.clear(); tro.clear(); so_dam.xoa(); chi_t = -9.0; bong_l.clear(); mv_h = {}; suong_a = 0.0
	for m in manh.values(): for n in m: n.queue_free()
	nuong.clear()
	quang = 0.0; manh.clear(); du_manh = false; dv_moc = Vector2(-9999, -9999); dv_gan.clear()
	run = 0; vung_t = -1; dp_t = -1; guc_t = -1; lech = Vector2.ZERO; giat = Vector2.ZERO
	n_cu = Vector2(v.x, v.y * D); lech_v = Vector2.ZERO; tre = Vector2.ZERO; huong_nhin = Vector2.ZERO

func mx(o) -> float: return round(lerpf(o.px, o.x, a))
func my(o) -> float: return round(lerpf(o.py, o.y, a) * D)
# Người chơi vẽ ở đúng chỗ mới nhất, trôi thêm theo vận tốc nếu màn vẽ dày hơn nhịp tính, nên tay kéo là thấy ngay, không trễ một nhịp như quái
func nmx() -> float: return round(lerpf(v.px, v.x, a_ng))
func nmy() -> float: return round(lerpf(v.py, v.y, a_ng) * D)

# ---------- MỖI KHUNG HÌNH ----------
func cap_nhat(dt: float, dt_that: float) -> void:   # dt đã tính khựng và chậm lại
	tg += dt
	var C: Dictionary = CG.camera
	var n := Vector2(lerpf(v.px, v.x, a_ng), lerpf(v.py, v.y, a_ng) * D)
	# Màn khóa theo người, chỉ nhìn trước một chút rất êm nên đổi hướng không lắc. Lúc vọt thì màn theo chậm một nhịp cho có đà.
	var tr := Vector2(v.vx, v.vy * D)
	if tr.length() > 30: huong_nhin = tr.normalized() * NHIN_TRUOC   # dừng lại thì giữ nguyên chỗ nhìn, nền đứng ngay theo người chứ không trôi thêm
	tr = huong_nhin
	var b := minf(dt_that, 0.05)
	if v.chay or not v.luot.is_empty(): lech_v += ((tr - lech) * NHIN_NHANH * NHIN_NHANH - lech_v * 2.0 * NHIN_NHANH) * b
	else: lech_v *= exp(-22.0 * b)
	lech += lech_v * b
	var di := n - n_cu
	n_cu = n
	var toi: float = v.cs.toc_do_chay * Van.TOC_NGUOI * 1.3 * b + 0.01
	if not ngve.may.is_empty(): tre = Vector2.ZERO
	elif di.length() > toi: tre = (tre + di - di.limit_length(toi)).limit_length(80)
	tre *= exp(-9.0 * b)
	run = maxf(0, run - float(C.rung.giam_moi_giay) * dt_that)
	giat = giat.lerp(Vector2.ZERO, 1 - exp(-dt_that / float(C.giat_huong_trong) * 3))
	nang_may = lerpf(nang_may, clampf(478.0 - cao * 0.5, 0.0, cao * 0.31) if v.coi.dang_than() else 0.0, 1 - exp(-3.2 * b))   # màn thấp: máy quay ngước lên cho thấy trọn Cự Thần
	var g := n + lech - tre - Vector2(rong - 1, cao - 1) / 2 - Vector2(0, nang_may)
	g = ngve.may_quay(self, g, n, dt_that)
	if v.chieu: g += v.chieu.may_quay(self, v, g, dt_that)   # chiêu to của người khác: màn nhường chỗ
	var s: float = pow(run, C.rung.mu) * float(C.rung.toi_da_px) * run_he
	var ts := Time.get_ticks_msec() / 1000.0 * float(C.rung.tan_so)
	g += Vector2(sin(ts * 1.7) + sin(ts * 2.9 + 1), sin(ts * 2.1 + 2) + sin(ts * 3.3)) * 0.5 * s + giat * run_he
	n_that = n
	dat_goc(g)
	var nguoi := Vector2(round(n.x), round(n.y))
	_tai_nen()
	_chay_hieu_ung(dt); ngve.chay(self, dt); MvVe.suong(self, dt)
	vat_lieu.set_shader_parameter("nguoi", nguoi - Vector2(0, 38))
	_anh_gio(nguoi, dt)
	lop_dat.queue_redraw(); lop_than.queue_redraw(); lop_tren.queue_redraw(); lop_dau.queue_redraw(); lop_so.queue_redraw()

# ---------- ÁNH TRỜI THEO GIỜ ----------
# Đất nhiều màu và sáng đều khắp màn thì lúc đông không thấy ai. Gom đất về một tông, sáng quanh người, tối dần ra mép, và đổi tông dần theo phút để thấy trận đang tiến.
# Mỗi mốc: giây, màu đất, gom màu, gom sáng tối, sáng giữa, sáng mép, màu bụi bay
const GIO := [
	[0.0, Color(0.72, 1.08, 1.16), 0.52, 0.30, 1.10, 0.50, ["3d4060", "646c94", "aeb6d0", "646c94", "3d4060"]],
	[240.0, Color(0.84, 0.98, 1.44), 0.62, 0.34, 1.05, 0.47, ["342d6c", "5a4f9c", "887cc6", "5a4f9c", "342d6c"]],
	[450.0, Color(1.34, 0.85, 1.04), 0.58, 0.34, 1.03, 0.48, ["5c2e22", "9a6028", "c8842a", "9a6028", "5c2e22"]],
	[590.0, Color(1.22, 0.80, 1.52), 0.62, 0.36, 0.98, 0.44, ["5a4f9c", "887cc6", "b8aee8", "887cc6", "5a4f9c"]]]
var gio_bat := true                # chỉ để so trước sau
var gio_vat := Color.WHITE         # tông của cây, đá
var gio_tam := Vector2.ZERO
var gio_ban := Vector2.ONE
var gio_sg := Vector2.ONE          # cây, đá sáng giữa, sáng mép
var bui_t := 0.0
var quang := 0.0
var vl_trong: ShaderMaterial = null
var vl_nuoc: ShaderMaterial = null
func _vl_nen(trong_: bool) -> ShaderMaterial:
	if vl_dac == null:
		vl_nuoc = ShaderMaterial.new(); vl_nuoc.shader = load("res://do-bong/nen-nuoc.gdshader"); vl_nuoc.set_shader_parameter("bang", load("res://hinh/ga-nen_mau.png"))
		vl_dac = ShaderMaterial.new(); vl_dac.shader = load("res://do-bong/nen-dac.gdshader")
		vl_trong = ShaderMaterial.new(); vl_trong.shader = load("res://do-bong/nen-trong.gdshader")
	return vl_trong if trong_ else vl_dac
func _anh_gio(nguoi: Vector2, dt: float) -> void:
	var i := 0
	while i < GIO.size() - 2 and v.t >= GIO[i + 1][0]: i += 1
	var g: Array = GIO[i]; var h: Array = GIO[i + 1]
	var u := smoothstep(0.35, 1.0, clampf((v.t - g[0]) / (h[0] - g[0]), 0.0, 1.0))
	var c: Color = g[1].lerp(h[1], u)
	var p := Vector4(lerpf(g[2], h[2], u), lerpf(g[3], h[3], u), lerpf(g[4], h[4], u), lerpf(g[5], h[5], u))
	quang = move_toward(quang, 1.0 if v.thang and (v.thang_cho > 0 or v.trang_thai == "thang") else 0.0, dt / 1.6)
	p.w = lerpf(p.w, 0.72, clampf(toi_dat * 3.0, 0.0, 0.6))   # đang kiếp hay có boss thì cảnh lớn đã phủ tối rồi, mép khỏi tối thêm
	if quang > 0: var q := smoothstep(0.0, 1.0, quang); c = c.lerp(Color(1.06, 1.12, 0.98), q); p = p.lerp(Vector4(0.22, 0.2, 1.5, 1.15), q)   # hạ xong trời thì trời quang lại
	if ngve.toi > 0: p.x = lerpf(p.x, 0.92, ngve.toi); p.z *= 1 - 0.34 * ngve.toi; p.w *= 1 - 0.40 * ngve.toi   # nhịp lặng của chiêu Nghịch: đất bạc màu, trầm xuống
	if not gio_bat: c = Color.WHITE; p = Vector4(0, 0, 1, 1)
	gio_tam = nguoi - goc_v - Vector2(0, 20); gio_ban = Vector2(rong, cao) * 0.5
	gio_vat = Color.WHITE.lerp(c, p.x * 0.6); gio_sg = Vector2(p.z, lerpf(p.w, 1.0, 0.25))
	var phu := ThanBinh.phu(self); var phu4 := Vector4(phu.r, phu.g, phu.b, phu.a)
	for m: ShaderMaterial in [_vl_nen(false), vl_trong, vl_nuoc]:
		m.set_shader_parameter("phu", phu4)
		m.set_shader_parameter("tam", gio_tam); m.set_shader_parameter("ban", gio_ban)
		m.set_shader_parameter("mau", Vector3(c.r, c.g, c.b)); m.set_shader_parameter("gio", p if m != vl_nuoc else Vector4(p.x * 0.35, 0.0, p.z * 1.1, minf(1.0, p.w * 1.7)))   # nước giữ màu nước để biết là không đi qua được
	bui_t -= dt   # vài hạt bụi bay chậm, đổi theo giờ; máy yếu thì thôi
	if gio_bat and dt > 0 and bui_t <= 0 and muc.hat > 0.5 and hat.size() < 300:
		bui_t = 0.26
		var b := Hat.new()
		b.x = goc_v.x + randf() * rong; b.y = (goc_v.y + randf() * cao) / D; b.z = randf_range(10, 70)
		b.vx = randf_range(-14, -4); b.vy = randf_range(-3, 3); b.vz = randf_range(3, 9)
		b.lau = randf_range(2.6, 4.2); b.mau = mau_hat(h[6] if u > 0.5 else g[6]); b.nm = 5; b.c = 2.0 if randf() < 0.3 else 1.0
		hat.append(b)
func _sang_vat(x: float, y: float) -> float:   # cây, đá tối dần ra mép theo đất
	return lerpf(gio_sg.x, gio_sg.y, smoothstep(0.0, 1.25, ((Vector2(x, y) - goc_v - gio_tam) / gio_ban).length()))

# Màn trượt mượt: mọi thứ vẫn vẽ trên lưới pixel nguyên, còn phần lẻ thì dời cả tấm hình đã vẽ theo pixel thật của máy (chinh.gd đặt vị trí theo `le`)
func dat_goc(g: Vector2) -> void:
	goc_that = Vector2(clampf(g.x, 0, maxf(0, v.map.W - rong)), clampf(g.y, 0, maxf(0, v.map.H * D - cao)))
	v.nhin = Vector2(rong / 2.0, cao / 2.0 / D); v.nhin_g = (goc_that + Vector2(rong, cao) / 2) * Vector2(1, 1 / D)
	goc_v = goc_that.floor(); le = goc_that - goc_v
	position = -goc_v

func _dau_nguoi(ci: Lop) -> void:
	if v == null or ng_t == null or chi_ve != "" or v.coi.an_nguoi() or VaoChau.an(v): return
	Hinh.ve(ci, ng_t, ng_k, v.huong, nmx(), round(nmy() - dang.nang))
func bu_nguoi(s: float) -> Vector2:   # người lệch bao nhiêu so với chỗ đúng trên màn, theo px gốc, chẵn pixel thật
	return (((n_that - goc_that) * s).round() - ((n_that.round() - goc_v) * s - (le * s).round())) / s

func rung(k: String, he := 1.0) -> void:
	var m: float = CG.camera.chan_dong.get(k, 0.3)
	run = minf(1.0, maxf(run, m * he))

# ---------- NỀN ----------
func _tai_nen() -> void:
	var m := v.map
	var x0 := maxi(0, int(goc_v.x / (O * MK)))
	var x1 := mini(int(ceil(m.NX / float(MK))) - 1, int((goc_v.x + rong) / (O * MK)))
	var y0 := maxi(0, int(goc_v.y / (O * MK)))
	var y1 := mini(int(ceil(m.NY / float(MK))) - 1, int((goc_v.y + cao) / (O * MK)))
	var so_moi := 0
	var c := float(O * MK); var tx := int(ceil(m.NX / float(MK))) - 1; var ty := int(ceil(m.NY / float(MK))) - 1
	for vong in 2:   # mảnh đang thấy trước, rồi mới tới dải LE_NEN pixel quanh khung (hai tấm đang nướng cùng lúc là đủ kịp cả khi vọt)
		var lx0 := x0; var lx1 := x1; var ly0 := y0; var ly1 := y1
		if vong == 1: lx0 = maxi(0, int((goc_v.x - LE_NEN) / c)); lx1 = mini(tx, int((goc_v.x + rong + LE_NEN) / c)); ly0 = maxi(0, int((goc_v.y - LE_NEN) / c)); ly1 = mini(ty, int((goc_v.y + cao + LE_NEN) / c))
		for y in range(ly0, ly1 + 1):
			for x in range(lx0, lx1 + 1):
				var k := y * 100 + x
				if manh.has(k): continue
				if du_manh and so_moi >= 1: break   # mỗi khung chỉ thêm một mảnh cho khỏi khựng; lúc mở màn thì nạp đủ ngay
				if so_moi == 0: _bo_manh_xa(c)
				so_moi += 1
				manh[k] = _tao_manh(x, y)
	du_manh = true
	for e in nuong.duplicate():   # nướng xong hai khung hình thì bỏ các lệnh vẽ, chỉ giữ tấm hình
		e[1] -= 1
		if e[1] <= 0:
			nuong.erase(e)
			if is_instance_valid(e[0]): for n in e[0].get_children(): n.queue_free()
	var nk := int(tg * 3) % 4
	if nk != nuoc_k:
		nuoc_k = nk
		for y in range(y0, y1 + 1):
			for x in range(x0, x1 + 1):
				var ds: Array = manh.get(y * 100 + x, [])
				if ds.size() > 2: ds[2].queue_redraw()
const LE_NEN := 160.0      # nướng trước đất cách mép màn bấy nhiêu pixel. Mỗi mảnh giữ 1,2 MB bộ nhớ hình nên không nướng cả vành
var manh_ranh := {false: [], true: []}   # tấm nướng của mảnh đã đi xa, để dành dùng lại: khỏi xin và trả bộ nhớ hình giữa trận
func _bo_manh_xa(c: float) -> void:   # mảnh ra xa thêm nửa mảnh nữa mới bỏ, nên chạy qua chạy lại không nướng lại hoài
	var r := Rect2(goc_v, Vector2(rong, cao)).grow(LE_NEN + c * 0.5)
	for k in manh.keys():
		if r.intersects(Rect2(k % 100 * c, k / 100 * c, c, c)): continue
		for n in manh[k]:
			if n is SubViewport and manh_ranh[n.transparent_bg].size() < 4 and not nuong.any(func(e): return e[0] == n): manh_ranh[n.transparent_bg].append(n)
			else: n.queue_free()
		manh.erase(k)
# NỀN NƯỚNG SẴN: mỗi mảnh 384 x 384 vẽ một lần ra một tấm hình rồi dùng lại, thay vì mỗi khung hình vẽ lại hàng trăm ô chồng năm lớp.
# Mảnh có nước thì ba phần: dưới nước (nướng), nước (vẽ sống vì có sóng), trên nước (nướng, nền trong).
var nuong: Array = []
var vl_nen: ShaderMaterial = null
var vl_o: ShaderMaterial = null    # ô nền 1 byte mỗi pixel, tra màu lúc nướng
var vl_dac: ShaderMaterial = null
func _tao_manh(x: int, y: int) -> Array:
	var m := v.map
	var co_nuoc := false
	for b in range(y * MK, mini(m.NY, y * MK + MK)):
		for a_ in range(x * MK, mini(m.NX, x * MK + MK)): if m.cot(m.nuoc, a_, b) > 0: co_nuoc = true; break
		if co_nuoc: break
	var ds := []
	var a1 := _tam_nuong(x, y, [0] if co_nuoc else [0, 2, 3, 4], false); ds.append_array(a1); nen[0].add_child(a1[1])
	if co_nuoc:
		var n := ManhNen.new(); n.f = _ve_manh.bind(x, y, 1); _vl_nen(true); n.material = vl_nuoc; nen[1].add_child(n); ds.append(n)
		var a2 := _tam_nuong(x, y, [2, 3, 4], true); ds.append_array(a2); nen[3].add_child(a2[1])
	return ds
func _tam_nuong(x: int, y: int, lops: Array, trong_: bool) -> Array:
	var c := MK * O
	var vp: SubViewport = manh_ranh[trong_].pop_back() if not manh_ranh[trong_].is_empty() else null; var moi := vp == null
	if moi:
		vp = SubViewport.new(); vp.size = Vector2i(c, c); vp.disable_3d = true; vp.transparent_bg = trong_; vp.gui_disable_input = true
		vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	var g := Node2D.new(); g.position = Vector2(-x * c, -y * c); vp.add_child(g); vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	if vl_nen == null:
		vl_nen = vat_lieu.duplicate(); vl_nen.set_shader_parameter("vien", Vector4.ZERO)
		vl_o = ShaderMaterial.new(); vl_o.shader = load("res://do-bong/nen-o.gdshader"); vl_o.set_shader_parameter("bang", load("res://hinh/ga-nen_mau.png"))
	for l in lops:
		var n := ManhNen.new(); n.f = _ve_manh.bind(x, y, l); n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		n.material = vl_nen if l == 4 else vl_o
		g.add_child(n)
	if moi: add_child(vp)
	nuong.append([vp, 3])
	var sp := Sprite2D.new(); sp.texture = vp.get_texture(); sp.centered = false; sp.position = Vector2(x * c, y * c)
	sp.material = _vl_nen(trong_)   # tấm nền đặc: chép thẳng, không trộn
	return [vp, sp]
func _o(ci: CanvasItem, t: Hinh.Tam, m: PackedByteArray, x: int, y: int, c: int, mau := Color.WHITE) -> void:
	var k := v.map.cot(m, x, y)
	if k > 0: ci.draw_texture_rect_region(t.tex, Rect2(x * O, y * O, O, c), Rect2(k * O, ((y % 4) * 4 + x % 4) * c, O, c), mau)
func _ve_manh(ci: ManhNen, cx: int, cy: int, l: int) -> void:
	var m := v.map
	var co_ := Hinh.lay("nen_co-lanh_8x8-o")
	var X0 := cx * MK
	var Y0 := cy * MK
	var X1 := mini(m.NX, X0 + MK)
	var Y1 := mini(m.NY, Y0 + MK)
	match l:
		0:
			ci.draw_texture_rect_region(co_.tex, Rect2(X0 * O, Y0 * O, MK * O, MK * O), Rect2(0, 0, MK * O, MK * O))
			for c in [["nen_co-kho_16-goc_4x4", m.kho], ["nen_duong-dat_16-goc_4x4", m.duong_], ["nen_san-da-lat_16-goc_4x4", m.san_]]:
				var t := Hinh.lay(c[0])
				for y in range(Y0, Y1): for x in range(X0, X1): _o(ci, t, c[1], x, y, O)
		1:
			var t := Hinh.lay("nen_dam-nuoc_16-goc_4x4_khung-%d" % (nuoc_k + 1))
			for y in range(Y0, Y1): for x in range(X0, X1): _o(ci, t, m.nuoc, x, y, O)
		2:
			var t := Hinh.lay("dat-cao_vach-da_16-goc_4x4_48x144")
			for y in range(maxi(0, Y0 - 2), Y1): for x in range(X0, X1): _o(ci, t, m.cao, x, y, 144)   # vách cao ba ô: hai hàng phía trên cũng thò xuống mảnh này
		3:
			var t := Hinh.lay("dat-cao_mat-tren_16-goc_4x4")
			for y in range(Y0, Y1): for x in range(X0, X1): _o(ci, t, m.cao, x, y, O, Color(0.70, 0.76, 0.84))   # mặt đất cao tối hơn một bậc để biết là không lên được
		4:
			var r := Rect2(X0 * O, Y0 * O, MK * O, MK * O).grow(80)
			for n in m.nho:
				var p := Vector2(round(n.x), round(n.y * D))
				if r.has_point(p): Hinh.ve(ci, Hinh.lay(n.ma), 0, 0, p.x, p.y)

# ---------- HIỆU ỨNG ----------
# lop: 0 sát đất, 1 xếp theo điểm chân, 2 bay trên cùng. tre: chờ bao lâu mới hiện
var tu_phan := false             # đang vẽ đòn của phân thân: thứ gì đi theo người thì đi theo nó
func them(k: String, x: float, y: float, lau: float, o := {}) -> Dictionary:
	if tu_phan and o.get("theo", false) and v.coi.phan: o["theo"] = false; o["q"] = v.coi.phan
	o["k"] = k; o["x"] = x; o["y"] = y; o["t"] = -float(o.get("tre", 0.0)); o["lau"] = lau
	if not o.has("lop"): o["lop"] = 2
	hu.append(o)
	return o
# chạy một tấm hình một lượt. o: h hàng, k0 khung đầu, k1 khung cuối, theo người chơi, cao nâng lên bao nhiêu px, chia đôi trước sau
func tam(ma: String, x: float, y: float, lop := 2, h := 0, o := {}) -> void:
	var t := Hinh.lay(ma)
	if t == null: return
	o["tam"] = t; o["h"] = h; o["lop"] = lop
	var k0: int = o.get_or_add("k0", 0)
	var k1: int = o.get_or_add("k1", t.cot - 1)
	them("tam", x, y, o.get("lau_", (k1 - k0 + 1) / t.fps), o)
static var bo_mau := {}            # bộ màu hạt đã đổi sẵn, khỏi đọc mã màu mỗi khung
static func mau_hat(ds: Array) -> PackedColorArray:
	var k: String = ds[0] + ds[-1] + ds[ds.size() >> 1] + str(ds.size())
	if not bo_mau.has(k):
		var r := PackedColorArray()
		for m in ds: var c := Color(m); c.a = 3; r.append(c)
		bo_mau[k] = r
	return bo_mau[k]
func ban_hat(n: int, x: float, y: float, z: float, toc: Array, lau: Array, mau: Array, g: float, huong := INF, toe := PI, len_ := 40.0) -> void:
	n = mini(int(ceil(n * muc.hat * hat_he)), int(muc.hat_toi_da * hat_he) - hat.size())
	if n <= 0: return
	var bm := mau_hat(mau); var sm := bm.size()
	for i in n:
		var h := Hat.new()
		var b := randf() * TAU if huong == INF else huong + randf_range(-toe, toe)
		var s := randf_range(toc[0], toc[1])
		h.x = x; h.y = y; h.z = z
		h.vx = cos(b) * s; h.vy = sin(b) * s; h.vz = randf_range(0.3, 1.0) * len_
		h.lau = randf_range(lau[0], lau[1]); h.mau = bm; h.nm = sm; h.g = g; h.c = 2.0 if randf() < 0.35 else 1.0
		hat.append(h)
func he_cua(ma: String) -> Array: return PhapBaoMoi.MAU[ma] if PhapBaoMoi.la(ma) else (ThanBinh.MAU[ma] if ThanBinh.la(ma) else MAU[HE_MON.get(ma, "kiem")])
func mon_goc(ma: String) -> String:   # dạng cuối thuộc pháp bảo nào
	if v.S.dang_cuoi.has(ma): return v.S.dang_cuoi[ma].phap_bao
	return ma
static func h16(dx: float, dy: float) -> int: return posmod(int(round(atan2(dx, dy) / (PI / 8))), 16)

# Bụi tóe ở đúng lúc bàn chân chạm đất (khung 0 và 6), hất ngược hướng chạy, để thấy chân bám đất
func _bui_chan() -> void:
	if not v.chay or v.canh_gioi >= 4 or not v.luot.is_empty(): chan_cu = -1; return
	var c := int(v.di_duoc / NhanVat.nua_buoc(v))
	if c == chan_cu: return
	var dau := chan_cu < 0
	chan_cu = c
	ban_hat(6 if dau else 3, v.x + randf_range(-3, 3), v.y + 2, 0, [14, 46], [0.22, 0.42], ["aeb6d0", "646c94", "3d4060"], 150, atan2(-v.vy, -v.vx), 0.8, 34)

func _chay_hieu_ung(dt: float) -> void:
	tu_phan = false; chop_nguoi -= dt; sang_vien -= dt; dang.cap_nhat(self, dt); _nha_quy()
	if len_t >= 0: len_t = len_t + dt if len_t < 0.5 else -1.0
	chet_giay = maxf(0, chet_giay - dt * 20)
	so_trung = maxf(0, so_trung - dt * 40)
	if vung_t >= 0:
		vung_t += dt
		if vung_t > 0.57: vung_t = -1
	if dp_t >= 0:
		dp_t += dt
		if dp_t > 1.15: dp_t = -1
	if guc_t >= 0: guc_t += dt
	_bui_chan()
	var n := 0
	var dth := dt * maxf(0.3, v.coi.tq())   # hạt bay cũng chậm lại, nhưng không đứng hẳn
	for h in hat:
		h.t += dth
		if h.t >= h.lau: continue
		h.vz -= h.g * dth
		h.x += h.vx * dth; h.y += h.vy * dth; h.z += h.vz * dth
		if h.z < 0: h.z = 0; h.vz *= -0.3; h.vx *= 0.5; h.vy *= 0.5
		hat[n] = h; n += 1
	hat.resize(n)
	n = 0
	var tq_ := v.coi.tq()
	for o in hu:
		o.t += dt * tq_ if o.k == "xac" else dt   # quái gục lúc giờ ngưng thì treo giữa chừng
		if o.t < o.lau: hu[n] = o; n += 1
	hu.resize(n)
	canh.tinh(dt)
	so_dam.chay(dt)
	while not tro.is_empty() and tg - tro[0].t0 > CG.quai_chet.vet_tro_song: tro.pop_front()
	while not bong_l.is_empty() and tg - bong_l[0].t0 > CG.luot.bong_song: bong_l.pop_front()

func set_ngoan(p: Vector2, e: Vector2, meo: float) -> PackedVector2Array:   # đường sét gấp khúc
	var n := maxi(3, int(p.distance_to(e) / 13))
	var ra := PackedVector2Array([p])
	var h := (e - p).orthogonal().normalized()
	for i in range(1, n): ra.append((p.lerp(e, i / float(n)) + h * randf_range(-meo, meo)).round())
	ra.append(e)
	return ra
# nối sét bằng khúc hình 36 px, 16 hướng tính trên màn: [x, y, hàng, khung lệch]
func noi_set(p: Vector2, e: Vector2) -> Array:
	var ra := []
	var i := 0
	while p.distance_to(e) > 18 and i < 14:
		var d := e - p
		var h := h16(d.x, d.y)
		if i % 2 == 1 and p.distance_to(e) > 60: h = posmod(h + (1 if randf() < 0.5 else -1), 16)
		ra.append([round(p.x), round(p.y), h, randi() % 4])
		var g := PI / 2 - h * PI / 8
		p += Vector2(cos(g), sin(g)) * 36; i += 1
	return ra

# ---------- SỰ KIỆN TỪ LUẬT CHƠI ----------
var so_trung := 0.0
var chi_t := -9.0
var chi_h := -9.0
var no_t := -9.0
var quy_cho: Array[Dictionary] = []   # đồ quý rơi hay nhặt đúng lúc nguyên thần đang hiện: phần hình đợi cảnh xong mới bung, để không gì đè lên nguyên thần
func hoa_than() -> bool: return dang.canh.hang == 4 and dang.canh.t >= 0
func _nha_quy() -> void:
	if quy_cho.is_empty() or hoa_than(): return
	var ds := quy_cho; quy_cho = []
	for e in ds: nhan(e)
func nhan(e: Dictionary) -> void:
	if e.k in ["nhat", "roi-dat"] and hoa_than() and (DoQuy.TAM_SONG.has(e.loai) or e.get("quy", false)):
		if quy_cho.size() < 3: quy_cho.append(e)
		return
	var x: float = e.get("x", v.x)
	var y: float = e.get("y", v.y)
	if v.loi and NhanVat.nhan(self, e): return
	tu_phan = e.has("phan")
	if QuaiMoi.nhan(self, e, x, y): return
	match e.k:
		"trung":
			var q: Quai = e.q
			if e.n == "than" and q.bac == "": return   # chân giẫm cả bầy: không phủ số lên thân đá
			so_dam.them(q, e.so, HE_MON.get(e.n, PhapBaoMoi.HE_SO.get(e.n, ThanBinh.HE.get(e.n, "kiem"))), e.get("chi", false), e.get("lon", false))
			var luc := maxf(e.so, q.mm_v)   # nhiều nhát nhỏ dồn lại thì cũng nảy như một nhát lớn
			if tg > q.nay_t + 0.34 and q.bac != "boss" and luc > q.mau_max * 0.04: q.mm_v = 0.0; q.nay_t = tg; q.nay_c = clampf(5 + 26 * luc / q.mau_max, 6, 18) * (0.5 if q.bac != "" else 1.0)   # trúng đòn thì nảy lên, chỉ là hình
			if e.n == "ngu-hanh-quyet": q.nh = v.he; q.nh_t = v.t + 0.34
			if e.get("chi", false):
				if tg - chi_h > 0.07: chi_h = tg; ban_hat(5, q.x, q.y, q.r, [90, 190], [0.18, 0.34], ["fff6c4", "ffd86c", "c8842a"], 160, INF, PI, 90)
				if tg - chi_t > 0.35: chi_t = tg; rung("chi-mang", 1.25)
			if so_trung < 26 * muc.hat and q.bco > 0.5 and q.co > 0.5 and e.n != ClHoaDang.MA and not ChieuB.im(e.n, e.get("lon", false)):   # đông quá thì bớt chớp nhỏ, giữ cảnh lớn
				so_trung += 1
				var g := atan2(q.y - v.y, q.x - v.x)
				var m := he_cua(e.n)
				var goc := mon_goc(e.n)
				if ChieuB.co(e.n, "trung"): ChieuB.lop(e.n).trung(self, q, e)   # dạng có cách trúng riêng thì không dùng chớp của món gốc
				elif e.n != ClHonDon.MA and randf() < 0.55 and not ThanBinh.la(e.n) and e.n != "thiem-loi-an": VetTrung.ra(self, goc, q.x + randf_range(-5, 5), q.y, q.r * 1.1 + q.z + 6, q.x >= v.x)
				ban_hat(int(CG.don_danh.tia_so), q.x, q.y, q.r, [60, 150], [0.1, CG.don_danh.tia_song], [m[-1], m[mini(2, m.size() - 1)], m[1]], 60, g, 0.9, 50)
			if v.cs.sat_thuong_theo_mau_mat > 0 and v.mau < v.cs.mau * 0.5 and randf() < 0.1: CongPhapMoi.rut_mau(v, q)
		"chau-hanh", "chau-mo", "chau-dong", "sao", "than-hien", "than-dam", "than-the", "than-quet", "than-tan", "phan-tach", "phan-len", "phan-hoa", "phan-do", "phan-ve", "quy-nhat": CotLoiVe.nhan(self, e)
		"vc-vao", "vc-trong", "vc-ra", "vc-phong", "vc-giang", "vc-xong", "vc-hut": VaoChauVe.nhan(self, e)
		"tu-khi": tam("hut-linh-khi_quanh-nguoi_10-khung", x, y, 1, 0, {"theo": true, "chia": true})   # vòng khép vào chân đúng lúc linh khí bay về
		"xuyen": CongPhapMoi.trung_kiem(v, e.q, e.vx, e.vy, e.get("lon", false))
		"giet": quai_chet(e.q, e.n, e.get("lon", false) or e.n in ["thang", "dot-pha"], e)
		"trung-don":
			if e.get("che", false): rung("don_nang_cham_dat", 0.8); return   # chuông đỡ hộ: người không chớp đỏ, không văng máu
			rung("nguoi_choi_trung"); chop_nguoi = CG.nguoi_choi_trung_don.chop
			ban_hat(8, x, y, 34, [60, 140], [0.2, 0.4], ["f0603c", "c23430", "5a1028"], 300)
		"luot":
			var L: Dictionary = CG.luot
			ban_hat(int(L.bui_so), x, y, 2, [20, 90], [0.2, 0.4], ["a2a8bc", "646c94", "3d4060"], 40, atan2(-v.luot.gy, -v.luot.gx), 0.8, 30)
			for i in int(muc.bong_luot): v.sau_do(i * float(L.bong_cach) + 0.02, func(): bong_l.append({"x": v.x, "y": v.y, "h": v.huong, "t0": tg}))
			if not v.co_phap("phu-van-bo").is_empty(): tam("phu-van-bo_luot_8-hang_8-khung", x + v.luot.gx * 90, y + v.luot.gy * 90, 0, v.huong)
		"luot-xong": sang_vien = CG.luot.hoi_xong_sang_vien
		"luot-chem": tam("truc-co_luot-chem_8-hang_8-khung", (e.x0 + e.x1) / 2, (e.y0 + e.y1) / 2, 2, Van.huong_tu(e.x1 - e.x0, e.y1 - e.y0))
		"may-nga": ban_hat(5, e.x, e.y, 3, [30, 110], [0.2, 0.5], ["64709a", "414a72", "262c4a"], 170)
		"cuoi-may": ban_hat(12, e.x, e.y, 4, [50, 150], [0.25, 0.55], ["bcc8e2", "8f9cc0", "64709a"], 120); rung("nguoi_choi_trung", 0.6)
		"vung-kiem": vung_t = 0; CongPhapMoi.lay_da(v)
		"len-cap":
			them("vong", x, y, CG.len_cap.vong_sang + 0.12, {"r0": 14.0, "r1": float(CG.len_cap.vong_sang_ban_kinh) * 1.35, "mau": ["e8fffc", "8cf8ea", "34d4d0"], "lop": 0, "theo": true})
			sang_vien = maxf(sang_vien, 0.3); len_t = 0.0
			ban_hat(34, x, y, 4, [30, 120], [0.4, 0.9], ["e8fffc", "8cf8ea", "34d4d0"], -60, INF, PI, 130)
		"tien-hoa":
			pass   # cam_giac/canh_hoa.gd và canh_lon_noi.gd lo trọn cảnh này
		"dot-pha":
			dp_t = 0; rung("don_nang_cham_dat")
			if e.den == 4: hu.assign(hu.filter(func(o): return not str(o.k).begins_with("do-quy")))
			# cột sáng và vòng đẩy bung đúng lúc tấm đột phá lóe sáng (khung 8)
			dang.len(e.den, v)   # mỗi hạng một cảnh riêng, xem canh_len_hang.gd
		"set-giang":
			tam("set-thien-kiep", x, y, 2)
			them("set", x, y, 0.2, {"mau": MAU.troi, "ds": set_ngoan(Vector2(x + randf_range(-40, 40), y * D - 420), Vector2(x, y * D - 140), 13), "to": true})
			ban_hat(10, x, y, 2, [50, 170], [0.2, 0.5], ["f8ecff", "a058ec", "342d6c"], 320, INF, PI, 110); rung("set_kiep"); vet_dat(x, y, 18)
		"no-dich":
			var m: Array = MAU.doc if e.kieu == "doc" else MAU.dich
			if e.ma == "quy": tam("vong-sam_quy", x, y, 0)
			elif e.ma == "chu-yem": tam("vong-dat_chu-yem", x, y, 0)
			else: them("vong", x, y, 0.28, {"r0": e.r * 0.4, "r1": e.r, "mau": [m[-1], m[1]], "lop": 0})
			if e.kieu == "giam":
				rung("boss_dam_dat"); vet_dat(x, y, 34)
				ban_hat(22, x, y, 2, [60, 200], [0.3, 0.7], ["646c94", "3d4060", "27273f"], 380, INF, PI, 150)
		"set-nhay":
			for i in e.ds.size() - 1:
				var p := Vector2(e.ds[i].x, e.ds[i].y * D - 22)
				var q := Vector2(e.ds[i + 1].x, e.ds[i + 1].y * D - 22)
				them("tia-noi", x, y, 0.24, {"ds": noi_set(p, q), "tam": Hinh.lay("loi-dao_tia-noi_16-hang_4-khung" if e.n == "loi-dao" else "thiem-loi-an_don-goc_tia-noi"), "tre": i * 0.045})
				if e.n == "loi-dao": tam("loi-dao_tich-dien_1-hang_6-khung", e.ds[i + 1].x, e.ds[i + 1].y, 1)
		"an-coc":   # ấn cóc hiện trên đầu con sắp bị đánh
			if e.n == "thiem-loi-an": them("an-coc", x, y, 0.3, {"q": e.q, "lop": 2, "tre": e.tre})
		"hoi-xuan":
			tam("hoi-xuan_hoi-mau_1-hang_14-khung", x, y, 1, 0, {"theo": true, "chia": true}); so_dam.them_hoi(x, y, e.so)
			ban_hat(14, x, y, 6, [15, 60], [0.6, 1.2], ["ecf4b0", "98cc52", "549a3c"], -40, INF, PI, 60)
		"dan-hon": ban_hat(26, x, y, 26, [60, 200], [0.3, 0.7], ["f8ecff", "b8aee8", "5a4f9c"], 0, INF, PI, 40)
		"set-xuong":
			if e.n == "thiem-loi-an": tam("thiem-loi-an_don-goc", x, y, 2)
			else: them("set", x, y, 0.18, {"mau": MAU.loi, "ds": set_ngoan(Vector2(x + randf_range(-12, 12), y * D - 150), Vector2(x, y * D - 4), 6)})
			ban_hat(6, x, y, 2, [40, 140], [0.15, 0.35], ["f4fcff", "7cc8f8", "1f5fc4"], 260, INF, PI, 80)
		"no":
			var m := he_cua(e.n)
			if e.n == "hoa-dang-tien-hon": tam("co-dang-hoa_hoa-dang-tien-hon_no", x, y, 2)
			elif e.n in ["dan-loi-kiem", "ho-phach-phong-than", "an-lac-dinh-son"]: pass   # hình của món đã có nhịp nổ
			else: them("vong", x, y, 0.24, {"r0": e.r * 0.25, "r1": e.r, "mau": [m[-1], m[-2], m[1]], "lop": 0})
			ban_hat(20 if e.has("nang") else 8, x, y, 6, [60, 190], [0.2, 0.5], [m[-1], m[-2], m[1]], 300, INF, PI, 120)
			if e.has("nang"): rung("don_nang_cham_dat"); vet_dat(x, y, 40)
		"luoi":
			var t := Hinh.lay("thiem-loi-an_thien-loi-vong_tia-noi")
			for i in e.ds.size():
				if i > 0: them("tia-noi", x, y, e.lau, {"ds": noi_set(Vector2(e.ds[i - 1].x, e.ds[i - 1].y * D - 18), Vector2(e.ds[i].x, e.ds[i].y * D - 18)), "tam": t})
				tam("thiem-loi-an_thien-loi-vong_nut", e.ds[i].x, e.ds[i].y, 2, 0, {"cao": 12, "lau_": e.lau})
		"quang-nguc":   # vòng lửa quăng ra, siết lại rồi dựng cột lửa: một tấm chạy trọn, phần đất nằm dưới chân
			NetBut.dat(self, e.ma, x, y, e.trai)
		"khep":
			ban_hat(9, x, y, 8, [30, 120], [0.3, 0.7], ["ffb060", "c23430", "5c1626"], 120, INF, PI, 90)
		"no-lua", "bay-bo", "bay-bo-no", "pbm-q-gio": NetCo.nhan(self, e, x, y)   # ba đòn vẽ bằng nét cọ (net_co.gd)
		"bong-lao":
			them("bong-lao", e.x0, e.y0, e.bay + 0.14, {"x1": e.x1, "y1": e.y1, "bay": e.bay, "tre": e.tre, "h": Van.huong_tu(e.x1 - e.x0, e.y1 - e.y0), "lop": 1})
			tam("dap-anh-hai_don-goc", (e.x0 + e.x1) / 2, (e.y0 + e.y1) / 2, 2, Van.huong_tu(e.x1 - e.x0, e.y1 - e.y0), {"cao": 22, "tre": e.tre + e.bay * 0.5})
		"chem-bong":
			tam("dap-anh-hai_don-goc", (e.x0 + e.x1) / 2, (e.y0 + e.y1) / 2, 2, Van.huong_tu(e.x1 - e.x0, e.y1 - e.y0), {"cao": 22, "tre": e.tre})
		"vuot": NetBut.dat(self, e.ma, x, y, e.trai, 0.0, 0.0, not e.bong)
		"re": pass   # chỉ còn tiếng, hình là các nhánh mai
		"boc": tam("kho-moc-chau_ho-phach-phong-than", e.q.x, e.q.y, 1, 0, {"q": e.q})
		"an-roi":
			tam("thiem-loi-an_an-lac-dinh-son", x, y, 1, 0, {"k1": 8}); tam("thiem-loi-an_an-lac-dinh-son", x, y, 0, 0, {"k0": 9, "tre": 9 / 14.0})
		"canh": canh.them(e)
		"nhip-lon":
			if e.ma == BongPhan.MA or e.ma == NhatQuy.MA: return   # hai chiêu này tự vẽ
			var g: String = "%s_%s_nhip-lon" % [mon_goc(e.ma), e.ma]
			var t := Hinh.lay(g)
			if NetBut.co(e.ma): NetBut.dat(self, e.ma, x, y, e.get("trai", false), 0.0, 0.0, e.get("theo", false))
			elif t:
				if SL.hinh.has(g + "_dat"): tam(g + "_dat", x, y, 0, 0, {"theo": e.theo})
				if e.B.cho == "bay": them("nhip-bay", x, y, e.B.lau + 0.12, {"tam": t, "h": Van.huong_tu(cos(e.goc), sin(e.goc)), "vx": cos(e.goc), "vy": sin(e.goc), "dai": e.B.dai * e.r / e.B.r, "di": e.B.lau})
				else:
					var lop: String = SL.hinh[g].get("lop", "bay")
					var o := {"theo": e.theo}
					if lop == "chia-doi": o["chia"] = true
					elif lop == "sau-lung": o["sau"] = true
					tam(g, x, y, 2 if lop == "bay" else 1, 0, o)
		"net-but": NetBut.dat(self, e.ma, x, y, e.get("trai", false), e.get("tre", 0.0))   # đòn thường kiểu nét bút
		"dg-phuon", "dg-rut": DonGoc.nhan(self, e, x, y)
		"nhip-trung":   # đòn vừa rơi: đất rung, đá và lửa văng, tầm nới rộng thì vẽ thêm mép thật
			if e.has("kiem"): rung("don_nang_cham_dat", 0.4); return
			var m := he_cua(e.n)
			if NetBut.co(e.n): rung("don_nang_cham_dat", 0.6); return   # nét bút tự nói đủ: không vòng, không chùm hạt
			rung("don_nang_cham_dat", 0.75); ban_hat(16, x, y, 6, [90, 260], [0.25, 0.6], [m[-1], m[-2], m[1]], 320, INF, PI, 150)
			if e.r > e.get("goc_r", e.r) * 1.06: them("vong", x, y, 0.3, {"r0": e.r * 0.86, "r1": e.r, "mau": [m[-1], m[-2]], "lop": 0})
		"cam-kiem": tam("tan-suong-kiem_dan-loi-kiem", x, y, 1)
		"ra-don":
			if e.has("hinh"): NetBut.dat(self, e.hinh, x, y, e.trai); return
			match e.ma:
				"kho-moc-chau": NetBut.dat(self, "kho-moc-chau_don-goc", x, y, false, 0.0, 0.0, e.theo)
				"hon-trieu": pass   # hình do cb_hon_trieu.gd đặt, ở đây chỉ còn tiếng
		"sen-bao": tam("dap-anh-hai_mac-lien-bo_nu-sen", x, y, 1)
		"sen-no": tam("dap-anh-hai_mac-lien-bo_no-sen", x, y, 1)
		"roi-dat":   # đồ quý chạm đất: cột sáng vụt lên đúng lúc tiếng cất
			if e.get("bac", 0) == 3 and trong(x, y * D, 240): RoiBac.no(self, x, y)
			if e.get("quy", false) and trong(x, y * D, 240):
				them("do-quy-bat", x, y, 0.6, {"ma": e.loai}); var mq: Array = DoQuy.MAU[e.loai]
				ban_hat(12, x, y, 4, [30, 110], [0.3, 0.7], [mq[3], mq[2], mq[1]], 220, INF, PI, 130)
		"nhat":
			if DoQuy.TAM_SONG.has(e.loai):
				them("do-quy-nhat", v.x, v.y, 0.8, {"ma": e.loai, "theo": true}); var mq: Array = DoQuy.MAU[e.loai]
				ban_hat(20, v.x, v.y, 30, [50, 170], [0.3, 0.7], [mq[3], mq[2], mq[1]], 60, INF, PI, 120)
				if e.loai == "dan-ho-the": v.sau_do(0.10, func(): rung("don_nang_cham_dat", 0.6))
			var m: Array = {"linh-khi": ["e8fffc", "34d4d0"], "linh-thach": ["fff0ac", "f0b84c"]}.get(e.loai, ["dcf48c", "549a3c"])
			if e.get("bac", 0) >= 2: RoiBac.an(self, e)
			if hat.size() < 300 and not DoHut.moi(e.loai): ban_hat(int(CG.do_roi.tia_khi_nhat), v.x, v.y, 30, [30, 80], [0.12, 0.25], m, 0, INF, PI, 20)
			if e.loai == "dan-duoc" or e.loai == "giot-mau": tam("hoi-xuan_hoi-mau_1-hang_14-khung", v.x, v.y, 1, 0, {"theo": true, "chia": true})
		"thuong":   # rương mở ra món bậc nào thì cột sáng bậc đó dựng lên ngay chỗ rương
			them("cot-bac", x, y, 1.5 if e.the.bac < 2 else 2.4, {"tam": Hinh.lay("cot-sang_%s_6-khung" % ["pham", "linh", "tien", "than"][e.the.bac]), "lop": 1 if e.the.bac >= 2 else 0})
			if e.the.bac >= 2: rung("don_nang_cham_dat"); ban_hat(30, x, y, 16, [40, 150], [0.5, 1.0], ["f8ecff", "c084fc", "8a5ac8"] if e.the.bac == 2 else ["fff0ac", "f0b84c", "c8883c"], 60, INF, PI, 160)
			them("vong", x, y, 0.4, {"r0": 8.0, "r1": 120.0, "mau": ["fff0ac", "f0b84c", "9a6028"], "lop": 0})
		"mo-ruong":
			tam("ruong-tinh-anh_mo_6-khung" if e.bau else "ruong-go_mo_6-khung", x, y, 1, 0, {"lau_": 6.0})
			ban_hat(26, x, y, 14, [30, 140], [0.3, 0.8], ["fff0ac", "f0b84c", "9a6028"], 260, INF, PI, 150)
			them("vong", x, y, 0.35, {"r0": 10.0, "r1": 90.0, "mau": ["fff0ac", "f0b84c"], "lop": 0})
		"vo-hu": tam("hu-%d_vo_7-khung" % (1 + int(x) % 2), x, y, 1)
		"tl-day": ban_hat(14, v.x, v.y, 14, [20, 60], [0.4, 0.8], BaNhip.ba_mau(e.ma), -40, INF, PI, 90)   # tích đầy: tàn sáng bốc lên quanh chân, báo cú lớn sắp ra
		"lan": them("lan-noi", e.x0, e.y0, 0.16 + e.tre, {"x1": e.x, "y1": e.y, "mau": BaNhip.ba_mau(e.ma), "lop": 2})
		"nhan-phap":
			them("vong", x, y, 0.4, {"r0": 10.0, "r1": 150.0, "mau": ["e8fffc", "34d4d0"], "lop": 0}); ban_hat(30, x, y, 30, [40, 160], [0.4, 0.9], ["e8fffc", "8cf8ea", "34d4d0"], 80, INF, PI, 120)
		"hoi-sinh":
			rung("boss_dam_dat"); them("vong", x, y, 0.5, {"r0": 16.0, "r1": 240.0, "mau": ["e8fffc", "8cf8ea"] if e.kieu == "nguyen-anh" else ["dcf48c", "549a3c"], "lop": 0})
			tam("hoi-xuan_hoi-mau_1-hang_14-khung", v.x, v.y, 1, 0, {"theo": true, "chia": true})
		"ho-the", "chuong-do", "ho-the-vo": chuong.nhan(self, e)
		"guc": guc_t = 0; rung("nguoi_choi_trung", 1.3)
		"phan-don": tam("ket-dan_dan-uy_1-hang_10-khung", v.x, v.y, 0, 0, {"theo": true, "nhuom": Color(0.60, 0.68, 0.72)})   # lối Phản đòn: trúng đòn thì bung vòng
		"no-tan":   # thần thông của Cô Đăng Hỏa: quái cháy chết thì nổ lan
			if tg - no_t > 0.05: no_t = tg; tam("co-dang-hoa_hoa-dang-tien-hon_no", x, y, 2); ban_hat(6, x, y, 6, [60, 170], [0.2, 0.45], ["fff6c4", "f0b84c", "e0602c"], 300, INF, PI, 120)
		"dan-uy":
			tam("ket-dan_dan-uy_1-hang_10-khung", v.x, v.y, 0, 0, {"theo": true, "nhuom": Color(0.60, 0.68, 0.72)}); tam("ket-dan_dan-sang_1-hang_9-khung", v.x, v.y, 2, 0, {"theo": true, "cao": 26})
		"hon-tan":
			if e.get("n", "") == "luyen-hon": ban_hat(7, x, y, 24, [20, 90], [0.25, 0.5], ["e4defc", "887cc6", "342d6c"], -50, INF, PI, 40)
			else: VetTrung.ra(self, "dan-hon-phuon", x, y, 22, randf() < 0.5)
		"doi-he", "troi", "tran-khep", "hon-tu": pass   # hình do CongPhapMoi vẽ, ở đây chỉ còn tiếng
		"la-toi":
			ban_hat(3, v.x, v.y, 40, [20, 60], [0.15, 0.3], ["fbf8ea", "e6f4a4", "9ab49c"], 0, INF, PI, 30)
			if e.het: sang_vien = maxf(sang_vien, 0.12); so_dam.them_hoi(v.x, v.y, e.so)
		"hon-xuyen": ban_hat(5, x, y, 26, [20, 80], [0.2, 0.45], ["f4fcff", "b8aee8", "5a4f9c"], -60, INF, PI, 40)
		"bua-dut": ban_hat(9, x, y, e.cao * 0.6, [40, 150], [0.2, 0.45], ["fff6c4", "ffd86c", "a27c2e"], 260, INF, PI, 90)
		"nhat-kiem": rung("don_nang_cham_dat", 0.5)
		"hon-nhap": rung("don_nang_cham_dat", 0.45); ban_hat(18, x, y, 34, [50, 190], [0.25, 0.6], ["f4fcff", "b8aee8", "5a4f9c"], 40, INF, PI, 130)
		"hon-huc": rung("don_nang_cham_dat", 0.6); ban_hat(12, x, y, 6, [60, 210], [0.25, 0.55], ["b8aee8", "5a4f9c", "4c4436"], 300, INF, PI, 110)
		"he-cham":
			if e.he == 3: ban_hat(5, x, y, 24, [30, 120], [0.25, 0.55], ["ffe08a", "f4641e", "8c2636"], -70, INF, PI, 60)
			elif e.he == 4: rung("don_nang_cham_dat", 0.4); ban_hat(7, x, y, 6, [60, 190], [0.3, 0.6], ["c8a868", "8c7050", "4c3a38"], 420, INF, PI, 130)
			elif e.he == 2: ban_hat(6, x, y, 14, [50, 160], [0.2, 0.45], ["f4fcff", "7cc8f8", "2f6cc8"], 380, INF, PI, 110)
			elif e.he == 0: rung("don_nang_cham_dat", 0.4)
			else: ban_hat(5, x, y, 4, [40, 120], [0.25, 0.5], ["9cbc8c", "6c5a3c", "4a3d2c"], 320, INF, PI, 90)
		"nhan-mo": pass
		"mau-nguoc": rung("don_nang_cham_dat", 0.4)
		"mau-nguoc-rut": rung("don_nang_cham_dat", 0.3 + 0.12 * e.nac)
		"nhan-trung":
			ban_hat(9, x, y, e.z, [60, 210], [0.18, 0.4], ["f4fcff", "7cc8f8", "1f5fc4"], 260, INF, PI, 110)
			if e.dau: rung("don_nang_cham_dat", 0.6)
		"tran-sap": rung("don_nang_cham_dat", 0.95 if e.set else 0.6); ban_hat(16, x, y, 10, [60, 210], [0.25, 0.6], ["fff6c4", "ffd86c", "a27c2e"], 260, INF, PI, 120)
		"dan-tan": ban_hat(4, x, y, 14, [20, 70], [0.12, 0.25], ["f6d6cc", "a63c5e"], 60)
		"chieu-lon": rung("don_nang_cham_dat")
		"boss": rung("boss_dam_dat")
		"cb": ChieuB.nhan(self, e, x, y)
		"nghich", "nghich-dap", "nghich-dut": ngve.nhan(self, e)
		_: if not ChieuLonVe.nhan(self, e, x, y) and not BongPhan.nhan(self, e, x, y) and not NhatQuy.nhan(self, e, x, y): if not MvVe.nhan(self, e): PhapBaoMoi.nhan(self, e)

func vet_dat(x: float, y: float, r: float) -> void:
	tro.append({"x": x, "y": y, "r": r, "t0": tg})
	while tro.size() > muc.vet_tro: tro.pop_front()
const NO_HOA := {"kieu": "hoa", "lau": 0.3}   # gục trong nhánh mai: hóa thành chùm hoa
const NO_BUI := {"kieu": "bui", "lau": 0.42}   # gục vì bóng kim: hóa đá rồi thành bụi
const VANG := {"kieu": "hat", "lau": 0.2, "cao": 15, "xa": 34}
func quai_chet(q: Quai, nguon: String, lon := false, e := {}) -> void:   # lon: gục vì cú lớn thì tan dần, không chớp trắng cả bầy
	var C: Dictionary = CG.quai_chet
	chet_giay += 1
	if q.co < 0.9: ban_hat(4, q.x, q.y, q.z, [20, 70], [0.2, 0.4], ["57489a", "1c1836", "0d0b16"], 120, INF, PI, 40); return   # chết lúc đang nằm trong mắt tối: chỉ còn vài giọt mực
	var t := Hinh.lay(q.hinh + "_chet")
	var lau: float = C.giu_trang + minf(C.tam_chet_dai_nhat if q.bac == "" else 1.4, t.dai())
	var n := int(C.manh_so_khi_dong if chet_giay > C.dong_chet_moi_giay_thi_giam else C.manh_so)
	if randf() < C.tan_lon_ty_le: n *= int(C.tan_lon_nhan_manh)
	if q.bac != "":
		n = 40; rung("boss_chet" if q.bac == "boss" else "tinh_anh_chet")
		BuocChan.guc(self, q)
	if q.nuot: return
	them("xac", q.x, q.y, lau + C.tan_thanh_tro_trong, {"q": q, "tam": t, "lop": 1, "h": q.huong, "chet": lau, "z": q.z, "da_tro": false, "giu": 0.0 if lon or ThanBinh.la(nguon) or v.coi.dang_ngung() else float(C.giu_trang), "n": n, "g": atan2(q.y - v.y, q.x - v.x)})
	if not e.get("da", {}).is_empty() and q.bac != "boss":   # đi hết phản ứng với cú lớn rồi mới tan
		var o: Dictionary = hu[-1]; var pl := PhanUng.dai(e.da)
		o.merge({"pl": pl, "da": e.da, "x0": q.x, "y0": q.y, "z0": q.z, "gx": e.g.x, "gy": e.g.y, "huong": e.huong, "so": q.id, "ep": 0.0, "k0": khung_di(q, q.h_di) if q.h_di else 0}); o.lau += pl; o.tan0 = false; o.giu = 0.0
	elif not lon and q.bac != "boss" and e.has("g"):   # đòn thường: văng ra theo hướng đòn rồi mới đổ
		var o: Dictionary = hu[-1]; var da: Dictionary = NO_HOA if nguon == "kho-moc-phung-xuan" else (NO_BUI if nguon == NhatQuy.MA else VANG); var pl := PhanUng.dai(da)
		o.merge({"pl": pl, "da": da, "x0": q.x, "y0": q.y, "z0": q.z, "gx": e.g.x, "gy": e.g.y, "huong": Vector2.ZERO, "so": q.id, "ep": 0.0, "k0": khung_di(q, q.h_di) if q.h_di else 0, "trang": true}); o.lau += pl; o.tan0 = not da.kieu in ["hoa", "bui"]; o.giu = 0.0
	# Tụ Hồn: hồn nhỏ mang dáng con vừa gục do CongPhapMoi vẽ
	vet_dat(q.x, q.y, q.r * 0.8)

# ---------- VẼ LỚP ĐẤT ----------
func trong(x: float, y: float, le := 60.0) -> bool:
	return x > goc_v.x - le and x < goc_v.x + rong + le and y > goc_v.y - le and y < goc_v.y + cao + le + 40
func bau(ci: CanvasItem, x: float, y: float, r: float, mau: Color, tho := false) -> void:   # tho: lớp vẽ không mang do-bong/pixel.gdshader
	if r < 1: return
	if mau.b <= 1.5 and not tho: mau.b += 2.0      # mờ thật: thưa pixel ở đây chỉ hiện một góc tư
	ci.draw_set_transform(Vector2(x, y), 0, Vector2(r, r * D)); ci.draw_colored_polygon(tron, mau); ci.draw_set_transform(Vector2.ZERO)
func vanh(ci: CanvasItem, x: float, y: float, r: float, mau: Color, day := -1.0) -> void:
	if r < 1: return
	var ds := PackedVector2Array(); ds.resize(33)
	for i in 33: ds[i] = Vector2(x + tron_l[i].x * r, y + tron_l[i].y * r * D)
	ci.draw_polyline(ds, mau, day)
func bong_chan(ci: CanvasItem, x: float, y: float, r: float, z := 0.0) -> void:
	Hinh.bong(ci, r * (1 - minf(0.5, z / 160)), x, y, Color(0.03, 0.04, 2.086, 0.38))

func _nen_do(ci: CanvasItem) -> void: ci.draw_rect(Rect2(goc_v, Vector2(rong, cao)), Color(1, 0, 1))
const QUANG := {"den-da_6-khung": ["quang-den-da_4-khung", 0, 0.30], "cong-mon-phai": ["quang-cong_4-khung", 26, 0.26], "lu-huong": ["quang-den-da_4-khung", 4, 0.20], "dinh-hoang": ["quang-cong_4-khung", 14, 0.22]}   # vật có lửa: [hình quầng, lệch xuống, độ mờ]
func ve_dat(ci: Lop) -> void:
	if v == null or chi_ve != "": return
	for o in tro:
		var x: float = round(o.x)
		var y: float = round(o.y * D)
		if not trong(x, y): continue
		var m := clampf(1 - (tg - o.t0) / float(CG.quai_chet.vet_tro_song), 0, 1)
		Hinh.bong(ci, o.r, x, y, Color(0.043, 0.039, 2.094, 0.34 * m))   # tấm bóng sẵn trong tấm gom: khỏi dựng hình đa giác, khỏi thêm lượt vẽ
	var nx := nmx()
	var ny := nmy()
	CongPhapMoi.ve_dat(self, ci)
	for o in v.vung:
		if o.get("dich", false): continue
		if o.kieu == "phuon":
			var t := Hinh.lay("dan-hon-phuon_toa-hon-phuon_vong")
			Hinh.ve(ci, t, _k_giua(o, 10, 4, 11, 14), 0, round(o.x), round(o.y * D))
			if o.r > 116: vanh(ci, round(o.x), round(o.y * D), o.r, Color("887cc6", 0.6))
	for s in v.song:   # mép thật của đòn lan, vẽ nhạt để thấy tầm trúng khi phạm vi đã nâng
		if s.t < 0 or s.r1 < 100 or s.n == "ngu-hanh-quyet": continue
		var m := he_cua(s.n)
		vanh(ci, round(s.x), round(s.y * D), s.r, Color(m[-2], 0.6 * (1 - s.t / s.lau)))
	that = 1.0; that_ng = 1.0; ThanBinh.ve_dat(self, ci)
	ChieuB.mo_lop()   # lớp đất
	for o in hu:
		if o.lop == 0 and o.t >= 0: _ve_hu(ci, o)
	ChieuB.xa_lo(ci, true)   # đổ lô lớp đất
	# vùng và báo trước đòn của quái, luôn nằm trên hiệu ứng đất của mình
	for o in v.vung:
		if not o.get("dich", false): continue
		var x: float = round(o.x)
		var y: float = round(o.y * D)
		if not trong(x, y): continue
		var t := Hinh.lay("vung-doc" if o.kieu == "doc" else "lua-dat_tat-phuong")
		Hinh.ve(ci, t, t.khung(tg + o.x * 0.01), 0, x, y, Color(1, 1, 1, minf(minf(o.tuoi * 4, 1.0), o.t * 3)))
	for s in v.set_:
		var x: float = round(s.x)
		var y: float = round(s.y * D)
		if not trong(x, y, 140): continue
		var k: float = clampf(1 - s.t / s.cho, 0, 1)
		if s.kieu == "han": QuaiMoi.ve_han(self, ci, s, x, y); continue
		if s.kieu == "kiep": Hinh.ve(ci, Hinh.lay("moc-set-danh_6-khung"), mini(5, int(k * 6)), 0, x, y); continue
		var m: Array = MAU.doc if s.kieu == "doc" else MAU.dich
		bau(ci, x, y, s.r * k, Color(Color(m[1]), 0.34))
		vanh(ci, x, y, s.r + 1, Color("0b0a18")); vanh(ci, x, y, s.r, Color(m[-1])); vanh(ci, x, y, s.r - 1, Color(m[1])); vanh(ci, x, y, s.r * k, Color(m[-1]))
	for o in v.map.quanh_vat(goc_v.x - 100, goc_v.y / D - 60, goc_v.x + rong + 100, (goc_v.y + cao) / D + 60):   # bóng cây, đá, cột
		var x: float = round(o.x)
		var y: float = round(o.y * D)
		if not trong(x, y, 70): continue
		var t := Hinh.lay(o.ma)
		bong_chan(ci, x + 5, y - 1, minf(70, t.rong * (0.34 if t.cao > 90 else 0.5)))
		var q: Array = QUANG.get(o.ma, [])
		if q.size() > 0:   # quầng đèn trên đất, lửa lung linh theo nhịp hình
			var tq := Hinh.lay(q[0]); Hinh.ve(ci, tq, tq.khung(tg + o.k * 0.1), 0, x, y + q[1], Color(1, 1, 3, q[2]))
	var xa := goc_v.x - 60; var xb := goc_v.x + rong + 60
	var ya := (goc_v.y - 60) / D; var yb := (goc_v.y + cao + 100) / D
	var bg := Hinh.lay("bong")
	qs.clear(); qv.clear()
	var kx0 := goc_v.x - 120; var kx1 := goc_v.x + rong + 120
	var ky0 := (goc_v.y - 120) / D; var ky1 := (goc_v.y + cao + 160) / D
	var tb := Hinh.lay("bong")
	for q in v.quai:   # bóng dưới chân; con nào trong khung thì ghi lại chỗ vẽ cho lớp thân dùng luôn
		var qx := q.x
		if qx < kx0 or qx > kx1: continue
		var qy := q.y
		if qy < ky0 or qy > ky1: continue
		var p := Vector2(roundf(q.px + (qx - q.px) * a), roundf((q.py + (qy - q.py) * a) * D))
		qs.append(q); qv.append(p)
		if qx > xa and qx < xb and qy > ya and qy < yb and q.co > 0.3: Hinh.ve(ci, tb, clampi(int(q.r * q.co * (1.1 if q.z <= 0 else 1.1 * (1 - minf(0.5, q.z / 160))) / 3) - 2, 0, 22), 0, p.x, p.y, BONG_NHO if not q.pu else (BONG_BAY if q.pu_o.da.kieu != "tay" else Color(1, 1, 1, 0)))
	for o in hu:   # con đã chết còn đang bay
		if o.has("pl") and o.t < o.pl and trong(o.x, o.y * D): Hinh.ve(ci, tb, clampi(int(o.q.r * o.get("co", 1.0) * 1.1 / 3) - 2, 0, 22), 0, round(o.x), round(o.y * D), BONG_BAY)
	var do_: Array = []
	ruong_ds.clear(); goi_ds.clear(); bay_ds.clear(); RoiBac.than_ds.clear()
	for o in v.nhat:
		if o.quy:
			if trong(o.x, o.y * D, 160): goi_ds.append(o)   # cột sáng cao 150 px: món còn dưới mép màn vẫn thấy cột
			continue
		if o.tt < 3 and o.get("bac", 0) == 3:   # món Thần: vẽ trên bầy quái
			if trong(o.x, o.y * D, 160): RoiBac.than_ds.append(o); Hinh.ve(ci, bg, 0, 0, mx(o), my(o), BONG_NHO)
			continue
		var ox: float = o.x
		if ox < xa or ox > xb: continue
		var oy: float = o.y
		if oy < ya or oy > yb: continue
		if o.loai == "ruong-bau": ruong_ds.append(o); continue
		if o.tt == 4 or o.tt == 3 and (o.goi or o.has("ki")): bay_ds.append(o); continue
		var x := mx(o) if o.tt != 2 else round(ox)
		var y: float = my(o) if o.tt != 2 else round(oy * D)
		if o.t >= 0 or o.tt != 0: do_.append(o); do_.append(x); do_.append(y)
		Hinh.ve(ci, bg, 0, 0, x, y, BONG_NHO)
	for o in goi_ds: DoQuy.ve_vong(ci, self, o)
	RoiBac.ve_vong(ci, self)
	v.dh.ve_dat(ci, self)
	if not v.tl.is_empty(): ChieuLonVe.ve_dat(self, ci); if v.tl.has(ClHoaDang.MA): ClHoaDang.ve_roi(self, ci)
	ChieuB.ve_dat(self, ci)
	if not kim.is_empty() or not v.co_kho.is_empty(): NhatQuy.ve_dat(self, ci)
	ngve.ve_dat(self, ci)
	CotLoiVe.dat(self, ci, nx, ny); VaoChauVe.dat(self, ci, nx, ny)
	if v.coi.dang_than(): bong_chan(ci, nx, ny, 66)
	elif not VaoChau.an(v): dang.ve_dat(ci, self); bong_chan(ci, nx, ny, dang.bong(17.0))
	if v.loi: NhanVat.ve(self, ci, "ve_dat", nx, ny)
	for w in v.bao: if w.s.has("kiem") and (w.has("phan") or not v.coi.an_nguoi() and not VaoChau.dang(v)): for k in w.s.kiem: Hinh.ve(ci, tb, 3, 0, mx(k), my(k), BONG_NHO)
	var tan_: bool = v.mv.luat == "khi-tan"
	RoiBac.ve_dat(ci, self, do_, tan_)   # đồ nhỏ nằm dưới chân mọi người để không che ai
# tấm có đoạn hiện ra, đoạn lặp a..b, đoạn tan
func _k_giua(o: Dictionary, fps: float, a: int, b: int, cot: int) -> int:
	var cuoi: float = (cot - 1 - b) / fps
	if o.t < cuoi: return mini(cot - 1, b + 1 + int((cuoi - o.t) * fps))
	var k := int(o.tuoi * fps)
	return k if k < a else a + (k - a) % (b - a + 1)

# ---------- LỚP THÂN: đồ, quái, người, vật cản xếp theo điểm chân ----------
func ve_than(ci: Lop) -> void:
	if v == null: return
	if chi_ve != "":
		_nen_do(ci)
		if chi_ve == "nguoi" and ng_t: Hinh.ve(ci, ng_t, ng_k, v.huong, nmx(), nmy())
		return
	var ds: Array = []
	var kh := PackedInt64Array()
	var y0 := goc_v.y - 40
	for o in v.map.quanh_vat(goc_v.x - 160, goc_v.y / D - 110, goc_v.x + rong + 160, (goc_v.y + cao) / D + 500):
		var x: float = round(o.x)
		var y: float = round(o.y * D)
		if (x > goc_v.x - 110 and x < goc_v.x + rong + 110 and y > goc_v.y - 20 and y < goc_v.y + cao + 190) or (o.ma.begins_with("moc_") and x > goc_v.x - 160 and x < goc_v.x + rong + 160 and y > goc_v.y - 52 and y < goc_v.y + cao + 256): kh.append(int((y - y0) * 4) << 20 | ds.size()); ds.append([0, o, x, y])
	if absf(goc_v.x - dv_moc.x) > 60 or absf(goc_v.y - dv_moc.y) > 60:   # đồ trên bản đồ đứng yên: lập danh sách quanh khung, đi quá 60 px mới lập lại
		dv_moc = goc_v; dv_gan.clear()
		for o in v.map.do_vat: if trong(o.x, o.y * D, 130): dv_gan.append(o)
	for o in dv_gan:
		if not o.con: continue
		var x: float = round(o.x)
		var y: float = round(o.y * D)
		if trong(x, y): kh.append(int((y - y0) * 4) << 20 | ds.size()); ds.append([1, o, x, y])
	for o in ruong_ds:
		if (o.t < 0 and o.tt == 0): continue
		var x := mx(o)
		var y := my(o)
		if trong(x, y, 20): kh.append(int((y - y0) * 4) << 20 | ds.size()); ds.append([2, o, x, y])
	var nx := nmx()
	var ny := nmy()
	var to: Array = []   # boss và tinh anh: cây che cũng phải thưa ra
	var gan: Array = []   # quái thường ở sát người mà đứng sau cây thì cây cũng thưa ra
	for i in qs.size():
		var q := qs[i]
		var y := qv[i].y
		var x := qv[i].x
		kh.append(int((y - y0) * 4) << 20 | ds.size()); ds.append([3, q, x, y])
		if q.bac != "": to.append(Vector2(x, y))
		elif absf(x - nx) < 170 and absf(y - ny) < 130: gan.append(Vector2(x, y))
	for o in hu:
		if o.lop != 1 or o.t < 0: continue
		if o.has("pl"): PhanUng.xac(o)
		var x: float = round(o.x)
		var y: float = round(o.y * D)
		if o.get("theo", false): x = nx; y = ny
		elif o.has("q") and o.k != "xac": x = mx(o.q); y = my(o.q)
		if not trong(x, y, 260 if o.has("tam") and o.tam.rong > 300 else 210): continue
		if o.has("chia"):
			kh.append(int((y - y0) * 4 - 2) << 20 | ds.size()); ds.append([5, o, x, y]); kh.append(int((y - y0) * 4 + 2) << 20 | ds.size()); ds.append([6, o, x, y])
		else: kh.append(maxi(0, int((y + o.get("chan", 0) - y0) * 4 + (-1 if o.has("sau") else 1))) << 20 | ds.size()); ds.append([4, o, x, y])
	for o in v.vung:
		if o.get("dich", false): continue
		var x: float = round(o.x)
		var y: float = round(o.y * D)
		if not trong(x, y, 150): continue
		if o.kieu == "lua" or o.kieu == "phuon": kh.append(int((y - y0) * 4) << 20 | ds.size()); ds.append([7, o, x, y])
		elif o.kieu == "tran-kiem": kh.append(int((y - y0) * 4 - 2) << 20 | ds.size()); ds.append([8, o, x, y]); kh.append(int((y - y0) * 4 + 2) << 20 | ds.size()); ds.append([9, o, x, y])
	for b in v.dan:
		if b.kieu == "banh-xe" and trong(b.x, b.y * D): kh.append(int((my(b) - y0) * 4) << 20 | ds.size()); ds.append([10, b, mx(b), my(b)])
	for w in v.bao:
		if w.s.has("kiem"):
			if (v.coi.an_nguoi() or VaoChau.dang(v)) and not w.has("phan"): continue
			var ks: Array = w.s.kiem
			for i in ks.size(): if ks[i].tt == 0 or ks[i].get("tau", false): kh.append(int((my(ks[i]) - y0) * 4) << 20 | ds.size()); ds.append([14, ks[i], mx(ks[i]), my(ks[i]), i])
		elif ThanBinh.la(w.dang): ThanBinh.xep_than(self, w, func(o_: Dictionary, x_: float, y_: float): kh.append(maxi(0, int((y_ - y0) * 4)) << 20 | ds.size()); ds.append([15, o_, x_, y_, w]))
		elif w.dang == "luu-anh-dong-hanh":
			var bs: Array = w.s.get("bong", [])
			for b in bs: kh.append(int((round(b.y * D) - y0) * 4 - 1) << 20 | ds.size()); ds.append([12, b, round(b.x), round(b.y * D)])
			for k in w.s.get("ban", {}):
				var b: Dictionary = w.s.ban[k]
				if b.s.has("kiem"): for i in b.s.kiem.size(): var kk: Dictionary = b.s.kiem[i]; if kk.tt == 0: kh.append(int((my(kk) - y0) * 4) << 20 | ds.size()); ds.append([14, kk, mx(kk), my(kk), i])
	kh.append(int((ny + 46.0 * dang.tren_vat - y0) * 4) << 20 | ds.size()); ds.append([13, null, nx, ny])   # đang bay trên vật cản thì vẽ sau vật đó
	if v.coi.phan and v.coi.phan.tt != "vang": var pt := v.coi.phan; kh.append(int((my(pt) - y0) * 4) << 20 | ds.size()); ds.append([16, pt, mx(pt), my(pt)])
	CongPhapMoi.ve_nhan(self, kh, ds, y0)
	if not v.nt_ds.is_empty(): QuaiMoi.xep(self, kh, ds, y0)
	kh.sort(); kh = ChieuB.xep(self, kh, ds); ChieuB.mo_lop()
	ngve.ve_xac(self, ci); dem_ve = ds.size(); sau_nguoi = false; co_canh = not canh.ds.is_empty() or not kim.is_empty()
	var sg := 1.0 - toi_dat * 0.7
	an_cot = 1.0
	var gio := v.t
	for k in kh:
		var d: Array = ds[k & 0xFFFFF]
		var o = d[1]
		var x: float = d[2]
		var y: float = d[3]
		if cot_l.size() > 0 and d[0] < 4: an_cot = _che_cot(x, y)
		ChieuB.xa_truoc(ci, d)
		if not ClHonDon._d.is_empty() and not (d[0] == 3 and not o.cbv and (o.co < 1 or o.ngh != 0)) and not (d[0] == 4 and o.get("co", 1.0) < 1): ClHonDon.xa(ci)   # quái co nhỏ gom một lượt, tới món khác thì đổ ra
		match d[0]:
			24: QuaiMoi.ve_nt(self, ci, o, x, y)
			20, 21, 22, 23: CongPhapMoi.ve_mot(self, ci, d[0], o, x, y)
			0:
				var t := Hinh.lay(o.ma)
				var m := CV if sau_nguoi else Color.WHITE   # cây cao che người thì thưa pixel đi để vẫn thấy mình
				if t.cy > 80:
					if absf(x - nx) < t.rong * 0.42 and ny < y - 2 and ny > y - t.cy + 6 and dang.tren_vat < 0.3: m.a = 8.42
					else: for p: Vector2 in to: if absf(x - p.x) < t.rong * 0.42 + 40 and p.y < y - 2 and p.y > y - t.cy - 30: m.a = 0.45 if m.a < 2 else 8.42
					if m.a == 1.0 or m.a == CV.a: for p: Vector2 in gan: if absf(x - p.x) < t.rong * 0.3 and p.y < y - 2 and p.y > y - t.cy + 14: m.a = 0.5 if m.a < 2 else 8.5; break
				if o.ma.begins_with("moc_") and m.a != 1.0 and m.a != CV.a: m.a = 8.9 if m.a > 2 else 0.9   # mốc lớn chỉ khoét quanh người, cả hình không mờ hẳn đi
				var sv := sg * _sang_vat(x, y) * (1.25 if o.ma.begins_with("moc_") else 1.0)
				m.r = minf(1.45, sv * gio_vat.r); m.g = minf(1.45, sv * gio_vat.g); m.b = minf(1.45, sv * gio_vat.b)
				if an_cot < 1: m.a = an_cot
				Hinh.ve(ci, t, t.khung(tg + o.k * 0.1), 0, x, y, m)
				if o.ma == "moc_co-thu": _than_hong(ci, x, y)
				if o.ma == "den-da_6-khung": var tq := Hinh.lay("quang-lua-den_4-khung"); Hinh.ve(ci, tq, tq.khung(tg + o.k * 0.1), 0, x, y - 54, Color(1, 1, 3, 0.30))
			1: if an_cot == 1.0: _do_ban_do(ci, o, x, y)   # hũ, đồ rơi sau cột sáng thì ẩn trong lúc cột dựng
			2: if an_cot == 1.0: _do_roi(ci, o, x, y)
			3:
				# Con đang đi bình thường, chiếm chín phần mười đám đông: vẽ thẳng ở đây cho nhẹ, hình ra y hệt _quai. ĐIỀU KIỆN CHỈ CÓ Ở ĐÂY: thêm trạng thái làm quái đổi màu, đổi dáng thì thêm một vế vào dòng này
				var q: Quai = o
				if that >= 1.0 and q.che_t <= gio and not q.cbv and q.ng == 0.0 and q.nhm == Color.WHITE and q.ks != 0.0 and q.tt == 0 and q.bac == "" and q.xoay == 0.0 and q.danh_t <= 0 and q.chop <= 0 and q.cham_t <= 0 and q.nh_t <= gio and q.nga_t < gio and gio - q.chay_t > ClHoaDang.SEM and q.ep <= 0 and q.co >= 1 and q.ngh == 0 and q.bac_t <= 0 and q.toi_t <= 0 and q.gia_m <= 0 and tg > q.nay_t + 0.2 and q.moi <= 0 and q.rung <= 0 and an_cot >= 1 and not q.pu and not (q.nem_t <= gio and gio - q.nem_t < 0.42) and not (q.gan_danh and absf(q.x - v.x) + absf(q.y - v.y) < q.r + 40) and not q.h_di.cho:
					var t: Hinh.Tam = q.h_di; q.danh_t0 = -1
					var i: int = q.huong * t.cot + (posmod(int(floor(q.di_d / q.buoc * t.cot)), t.cot) if q.buoc > 0 else khung_di(q, t))
					var r: Rect2 = t.toi[i]; r.position.x += x; r.position.y += y - roundf(q.z)
					var ks := q.ks; var mq := Color(ks * q.kn.r, ks * q.kn.g, (1 + (ks - 1) * 0.85) * q.kn.b, 5.0 if sau_nguoi else 1.0)
					if co_canh: mq = nhuom_canh(q, mq)   # đêm hồn, trời chiều, bóng kim: chỉ đổi màu, vẫn vẽ đường tắt
					ci.draw_texture_rect_region(t.tex, r, t.tu[i], mq)
				else: _quai(ci, q, x, y)
			4:
				if o.k == "xac": _ve_xac(ci, o, x, y)
				else: _ve_hu(ci, o)
			5, 6:
				var f: int = mini(o.k0 + int(o.t * o.tam.fps), o.k1)
				if o.has("vien"): Hinh.ve_nua(ci, o.tam, f, o.h, x, y, d[0] == 5, Color(2, 2, 1, 2.8 if sau_nguoi else 6.8))
				Hinh.ve_nua(ci, o.tam, f, o.h, x, y, d[0] == 5, CM if sau_nguoi else CS)
			7:
				if o.kieu == "lua":
					if o.tuoi >= 0.2: Hinh.ve(ci, Hinh.lay("co-dang-hoa_cau-lua_chay"), int(tg * 12 + o.k) % 6 if o.t > 0.5 else clampi(int((0.5 - o.t) * 12), 0, 5), 0 if o.t > 0.5 else 1, x, y, CM if sau_nguoi else CS)
				else: Hinh.ve(ci, Hinh.lay("dan-hon-phuon_toa-hon-phuon"), _k_giua(o, 10, 4, 11, 14), 0, x, y, CM if sau_nguoi else CS)
			8, 9: Hinh.ve_nua(ci, Hinh.lay("tan-suong-kiem_am-hon-kiem-tran"), mini(14, int(o.tuoi * 14)), 0, x, y, d[0] == 8, CM if sau_nguoi else CS)
			10: Hinh.ve(ci, Hinh.lay("co-dang-hoa_ngu-hoa-luan_" + ["kim", "moc", "thuy", "hoa", "tho"][o.he]), int(o.tuoi * 14) % 6, Van.huong_tu(o.vx, o.vy), x, y, CM if sau_nguoi else CS)
			12:
				var vk: bool = o.vk >= 0
				_bong_muc(ci, "vung-kiem" if vk else "di-bo", (mini(7, int(o.vk * 14)) if vk else int(tg * 14) % 8) if vk or o.chay else 0, o.h, x, y, 1.0)
			13:
				if v.coi.dang_than(): CotLoiVe.than(self, ci, x, y)
				elif VaoChau.dang(v): VaoChauVe.nguoi(self, ci, x, y)
				elif v.coi.tan_t > 0.45:
					ngve.ve_bong(self, ci); chuong.ve_sau(ci, self, x, y)
					if v.tl.has(ClHonDon.MA): ClHonDon.ve_tich(self, ci, x, y)
					_nguoi(ci, x, y); CotLoiVe.chau(self, ci, x, y)
				sau_nguoi = true
			16: CotLoiVe.phan(self, ci, o, x, y)
			14: PhiKiem.ve_kiem(self, ci, o, d[4], CM if sau_nguoi else CS)
			15: ThanBinh.ve_mot(self, ci, d[4], o)
	ChieuB.xa_lo(ci, true); ClHonDon.xa(ci)
func _than_hong(ci: CanvasItem, x: float, y: float) -> void:   # lòng cổ thụ còn than: ánh thở chậm, vài tàn đỏ bay lên
	var t := Hinh.lay("quang-than-hong_4-khung"); Hinh.ve(ci, t, t.khung(tg), 0, x, y - 46, Color(1, 1, 3, 0.26 + 0.10 * sin(tg * 1.3)))
	for i in 5:
		var u := fposmod(tg * 0.23 + i * 0.37, 1.0); var c := Color("f8b050" if u < 0.35 else "b8441c"); var p := Vector2(round(x + (i - 2) * 4 + sin(u * 5.0 + i * 2.1) * (3 + 9 * u)), round(y - 40 - 96 * u))
		ci.draw_rect(Rect2(p, Vector2(2, 2) if u < 0.3 else Vector2.ONE), Color(c.r, c.g, c.b + 2.0, (1 - u) * 0.95))
func _bong_muc(ci: CanvasItem, dang: String, f: int, h: int, x: float, y: float, m: float) -> void:   # bóng mực: thân mờ, viền sáng để nổi trên nền tối
	var t := Hinh.lay("dap-anh-hai_luu-anh-dong-hanh_" + dang)
	Hinh.ve(ci, t, f, h, x, y, Color(2, 2, 1, (2.0 if sau_nguoi else 0.0) + 0.75 * m)); Hinh.ve(ci, t, f, h, x, y, Color(1, 1, 3, (2.0 if sau_nguoi else 0.0) + 0.8 * m))
var dv_gan: Array = []
var dv_moc := Vector2(-9999, -9999)
var cot_l: Array = []        # các cột sáng đang dựng (cam_giac/canh_lon_noi.gd giữ)
var an_cot := 1.0
func _che_cot(x: float, y: float) -> float:   # vật đứng xa hơn chân cột sáng thì chìm sau cột, chỉ còn lấm tấm
	for c in cot_l:
		var u: float = c.t / c.T
		if u < 0.05 or u > 0.87: continue
		var m := Vector2(nmx(), nmy()) if c.theo else Vector2(c.vt.x, c.vt.y * D)
		if y < m.y - 2 and absf(x - m.x) < 58: return 0.0 if absf(x - m.x) < 34 else 0.22   # trong lõi sáng thì ẩn hẳn
	return 1.0
func _do_ban_do(ci: CanvasItem, o: Dictionary, x: float, y: float) -> void:
	match o.loai:
		"ruong": Hinh.ve(ci, Hinh.lay("ruong-go_mo_6-khung"), 0, 0, x, y)
		"hu": Hinh.ve(ci, Hinh.lay("hu-%d" % (1 + int(o.x) % 2)), 0, 0, x, y)
		"linh-thach": for z in 3: Hinh.ve(ci, RoiBac.hinh(1, 0), int(tg * 5 + o.k + z * 3) % 8, 0, x + [-7, 8, 1][z], y + [-4, -2, 3][z])   # ba mảnh, nhặt được đúng ba
		"dan-duoc": DoQuy.ve_san(ci, self, "dan-duoc", x, y, 0, o.k)
		"cong-phap":
			Hinh.ve(ci, Hinh.lay("be-cong-phap"), 0, 0, x, y); DoQuy.ve_san(ci, self, "cong-phap", x, y, 25, 0.0)
func _do_roi(ci: CanvasItem, o: Dictionary, x: float, y: float, m := Color.WHITE) -> void:
	if DoHut.ve_roi(ci, self, o, x, y, m): return
	if RoiBac.LOAI.has(o.loai): RoiBac.ve(ci, self, o, x, y - round(o.z), m); return
	var ma: String
	match o.loai:
		"linh-khi":
			var b: Array = CG.do_roi.bac_linh_khi
			ma = "linh-khi-lon_6-khung" if o.gt >= b[2] else ("linh-khi-vua_6-khung" if o.gt >= b[1] else "linh-khi-nho_6-khung")
		"linh-thach": ma = "linh-thach-thuong_6-khung" if o.gt >= 10 else ("linh-thach-trung_6-khung" if o.gt >= 3 else "linh-thach-ha_6-khung")
		"ruong-bau":   # rương tà luôn từ bậc Linh trở lên: cột sáng Linh gọi người chơi tới
			ma = "ruong-tinh-anh_cho_6-khung"
			if o.tt == 2: var cr := Hinh.lay("cot-sang_linh_6-khung"); Hinh.ve(ci, cr, cr.khung(tg), 0, x, y, Color(1, 1, 3, 0.78))
		"giot-mau": Hinh.ve(ci, Hinh.lay("hoi-xuan_giot-sinh-co_2-hang_8-khung"), int(tg * 10 + o.k * 8) % 8, 1, x, y - round(o.z)); return
		_: ma = "dan-hoi-mau_6-khung"
	Hinh.ve(ci, Hinh.lay(ma), int(tg * 10 + o.k * 6) % 6, 0, x, y - round(o.z), m)

const SANG_QUAI := {"tuong-lieu": 1.45, "phi": 1.45, "quy": 1.45, "kiep-linh": 1.15, "hao-tre": 1.3, "chu-yem": 1.3, "du-hon": 1.2, "kham-nguyen": 1.1, "tho-lau": 1.1, "xac-luyen": 1.1, "co-dieu": 1.15}   # không quá 1,45: trên 1,5 là lệnh của shader
const NHUOM_QUAI := {"xac-luyen": Color(0.78, 0.96, 0.98)}   # quan tài đỏ là mảng chói nhất màn, kéo về đỏ sẫm cho khỏi át người chơi. Mỗi con đậm nhạt khác nhau một chút để bầy đông không như một con dấu đóng lại
static func khung_di(q: Quai, t: Hinh.Tam) -> int:   # con có chân: khung theo quãng đã bước, không theo giờ, nên bàn chân ghì đúng một chỗ trên đất
	if q.buoc > 0: return posmod(int(floor(q.di_d / q.buoc * t.cot)), t.cot)
	return int(q.t * t.fps * (q.cham_f if q.cham_t > 0 else 1.0)) % t.cot
var co_canh := false                # khung này có đêm hồn, trời chiều hay bóng kim đang phủ không
func nhuom_canh(q: Quai, m: Color) -> Color:
	if not canh.ds.is_empty(): var cn := canh.nhuom(q.x, q.y); m.r *= cn.r; m.g *= cn.g; m.b *= cn.b
	if not kim.is_empty():
		var ch := NhatQuy.che(self, q.x, q.y)
		if ch > 0: m.r *= 1 - 0.36 * ch; m.g *= 1 - 0.38 * ch; m.b *= 1 - 0.28 * ch
	return m
func _quai(ci: CanvasItem, q: Quai, x: float, y: float) -> void:
	if that < 1.0 and q.bac == "" and q.h_di and q.kieu != "moi": Hinh.ve(ci, q.h_di, int(q.t * q.h_di.fps) % q.h_di.cot, q.huong, x, y - roundf(q.z), Color(0.62, 0.78, 3.10, that + (4.0 if sau_nguoi else 0.0))); return   # thật giả đổi chỗ: quái thật chỉ còn là bóng chấm
	var un := (v.t - q.nem_t) / 0.42
	if un < 1 and un >= 0: y -= round(q.nem_cao * 4 * un * (1 - un))   # bị chuông hất tung
	var t: Hinh.Tam
	if q.ks == 0.0: q.ks = SANG_QUAI.get(q.ma, 1.0); q.kn = NHUOM_QUAI.get(q.ma, Color.WHITE) * (0.92 + 0.045 * (q.id * 7 % 5) if q.bac == "" else 1.0); q.h_di = Hinh.lay(q.hinh + "_di"); q.buoc = q.h_di.buoc if q.h_di else 0.0; q.di_nghi = 0.22 if q.kieu == "nhay-sam" else 0.0; q.di_d += q.buoc * (q.id * 0.382 if q.bac != "boss" else 0.22); q.gan_danh = q.kieu == "duoi" or q.kieu == "bay-dan"   # tra một lần lúc mới thấy
	if q.xoay != 0.0:   # đang bị hất: vẽ nghiêng quanh giữa người, mép người ánh lên theo luồng sáng của cú đánh
		var a_ := 5.0 if sau_nguoi else 1.0; var ks_ := minf(1.45, q.ks * 1.12)
		ci.draw_set_transform(Vector2(x, y - roundf(q.z + q.r)), q.xoay)
		if q.bac != "": Hinh.ve(ci, q.h_di, 0, q.huong, 0, q.r, Color(1, 2, 0, 1))
		Hinh.ve(ci, q.h_di, 0, q.huong, 0, q.r, Color(ks_, ks_, minf(1.45, ks_ * 1.15), a_)); ci.draw_set_transform(Vector2.ZERO); return
	var chay := v.t - q.chay_t; var noi: bool = q.pu and q.z > 5 and q.pu_o.da.has("xoay")
	if q.che_t <= v.t and q.tt == 0 and not q.pu and q.bng == 0.0 and q.bnh == Color.WHITE and not q.cbv and q.ng == 0.0 and q.nhm == Color.WHITE and not noi and chay > ClHoaDang.SEM and q.nh_t <= v.t and q.nga_t < v.t and q.danh_t <= 0 and q.chop <= 0 and q.ep <= 0 and q.co >= 1 and q.ngh == 0 and q.bac_t <= 0 and q.toi_t <= 0 and q.gia_m <= 0 and tg > q.nay_t + 0.2 and q.cham_t <= 0 and q.moi <= 0 and q.rung <= 0 and an_cot >= 1 and q.bac == "" and not (q.gan_danh and absf(q.x - v.x) + absf(q.y - v.y) < q.r + 40):   # con đang đi bình thường, chiếm chín phần mười đám đông
		q.danh_t0 = -1; t = q.h_di; var mq := Color(q.ks * q.kn.r, q.ks * q.kn.g, (1 + (q.ks - 1) * 0.85) * q.kn.b, 5.0 if sau_nguoi else 1.0)
		if co_canh: mq = nhuom_canh(q, mq)   # đêm hồn, trời chiều, bóng kim: chỉ đổi màu, vẫn vẽ đường tắt
		if t.cho: Hinh.ve(ci, t, khung_di(q, t), q.huong, x, y - roundf(q.z), mq); return
		var i_: int = q.huong * t.cot + khung_di(q, t); var r_: Rect2 = t.toi[i_]; r_.position += Vector2(x, y - roundf(q.z)); ci.draw_texture_rect_region(t.tex, r_, t.tu[i_], mq); return
	var k := 0
	var rg_ := QuaiMoi.dang(v, q) if q.kieu == "moi" else []
	if not rg_.is_empty(): t = rg_[0]; k = rg_[1]
	elif q.tt != 0 or q.danh_t > 0:   # đang ra đòn: khung tính đòn rơi đúng lúc hết thời gian báo trước
		if q.danh_t0 < 0: q.danh_t0 = q.t
		var ch := q.danh_ten == "chieu"
		if ch: t = Hinh.lay(q.ma + "_chieu")
		else:
			if q.h_danh == null: q.h_danh = Hinh.lay(q.hinh + "_danh")
			t = q.h_danh
		var cho := BuocChan.cho(q, ch)
		var f := t.don
		var u := q.t - q.danh_t0
		k = int(u / cho * f) if u < cho else f + int((u - cho) * maxf(t.fps, 10))
		k = mini(k, t.cot - 1)
		if q.tt == 2 and BuocChan.LAO.has(q.hinh) and t.don == 5: k = BuocChan.khung_lao(q)      # húc: chân phi theo quãng đường, không đứng im mà lướt
		if q.tt == 2 and QuaiMoi.LAO_.get(q.hinh, 0.0) > 0: k = 5 + int(fposmod(q.di_d / QuaiMoi.LAO_[q.hinh], 1.0) * 5.0)
	else:
		q.danh_t0 = -1
		if q.gan_danh and absf(q.x - v.x) + absf(q.y - v.y) < q.r + 40:
			if q.h_danh == null: q.h_danh = Hinh.lay(q.hinh + "_danh")
			t = q.h_danh; k = int(q.t * t.fps) % t.cot
		else:
			if q.h_di == null: q.h_di = Hinh.lay(q.hinh + "_di")
			t = q.h_di; k = khung_di(q, t)
	var nay := (tg - q.nay_t) / 0.2
	if nay < 1: y -= roundf(q.nay_c * 4 * nay * (1 - nay))
	var hg := q.huong
	if q.pu and q.z > 5 and (q.co < 1 or q.pu_o.da.has("quay")): hg = posmod(hg + int(tg * 13), 8)   # quay tít giữa không
	if noi: hg = ClHoaDang.huong(q, hg, q.z)
	if q.pu and q.z > 5: t = Hinh.lay(q.hinh + "_chet"); k = PhanUng.dang_bay(t)   # đang bị hất hay treo: dáng chới với
	elif q.nga_t > v.t and q.bac == "": t = Hinh.lay(q.hinh + "_chet"); k = clampi(int(t.cot * (0.22 if un < 0.8 else 0.42)), 1, t.cot - 1)   # chuông hất ngã
	if q.rung > 0: x += round(sin(q.rung * 160) * float(CG.don_danh.rung_quai_px) * q.rung / 0.08)
	var ks := q.ks   # con nào gần màu đất thì nhân sáng lên cho khỏi chìm
	var m := Color(ks * q.kn.r, ks * q.kn.g, (1 + (ks - 1) * 0.85) * q.kn.b)
	if q.moi > 0 and q.bac != "boss": m.a = clampf(1 - q.moi / 0.35, 0.1, 1)
	if q.chop > 0:
		if q.chop_cm: m = Color(2, 1, 1, 1)
		else: m.r = minf(1.45, m.r * 1.3); m.g = minf(1.45, m.g * 1.3); m.b = minf(1.45, m.b * 1.3)
	elif q.nh_t > v.t: var cn: Color = CongPhapMoi.NHUOM[q.nh]; m = Color(cn.r, cn.g, cn.b, m.a)
	elif q.cham_t > 0: m = Color(0.72 * ks, 0.8 * ks, minf(1.45, ks), m.a)
	if q.che_t > v.t:
		m = QuaiMoi.nhuom(q, m)
		if q.kieu == "moi":
			QuaiMoi.ve_sau_lung(self, ci, q, x, y)
			if q.bac == "" and q.nm.get("anh") == null and not q.pu: Hinh.ve(ci, t, k, q.huong, x, y - round(q.z), Color(2, 2, 0, 1))   # quái đặc biệt: nét trắng
	if q.bac != "" and not (q.pu and Giam.KIEU.has(q.pu_o.da.kieu)): Hinh.ve(ci, t, k, q.huong, x, y - round(q.z), Color(1, 2, 0, 1))   # nét tím để nhận ra ngay giữa đám đông
	if an_cot < 1 and q.bac != "boss": m.a *= an_cot
	if sau_nguoi: m.a += 2 if q.bac != "" else 4   # boss, tinh anh to thì phần đè lên người cũng thưa đi
	if q.toi_t > 0: m.r *= 0.58; m.g *= 0.5; m.b = minf(1.45, m.b * 0.66)   # bị khóa: ngả tối
	if q.bac_t > 0: m.r *= 0.62; m.g *= 0.68; m.b = minf(1.45, m.b * 0.92)   # sững lại, màu bạc đi
	if co_canh: m = nhuom_canh(q, m)
	var gia := NhatQuy.muc_gia(q, v.t)
	if gia > 0: m = Color(5 + gia, (m.r + m.g) * 0.5 / maxf(0.1, ks) if m.r < 1.5 else 1.0, 1, m.a)
	if q.pu and Giam.ve_song(ci, q, x, y, m): return
	if q.bnh != Color.WHITE and m.r < 1.5: m = Color(minf(1.45, m.r * q.bnh.r), minf(1.45, m.g * q.bnh.g), minf(1.45, m.b * q.bnh.b), m.a)
	if q.bco != 1.0 or q.bng != 0.0: ChieuB.nghieng(ci, t, k, hg, x, y - round(q.z), m, q.bco, q.bng); return
	if q.nhm != Color.WHITE and m.r < 1.5: m = Color(minf(1.45, m.r * q.nhm.r), minf(1.45, m.g * q.nhm.g), minf(1.45, m.b * q.nhm.b), m.a)
	if q.cbv or q.ng != 0.0: ChieuB.nghieng(ci, t, k, hg, x, y - round(q.z), m, q.co, q.ng); return
	if q.chop_hoi > 0.19 and q.bac == "" and q.ep <= 0 and not q.pu and BuocChan.giat(ci, q, x, y, m, hg, nmx()): return
	if q.ep > 0: Hinh.ve_bep(ci, t, k, hg, x, y - round(q.z), m, q.ep); return
	if q.co < 1 or q.ngh != 0: ClHonDon.ve_co(ci, t, k, hg, x, y - q.z, m, q.co, q.ngh); return
	if chay < ClHoaDang.SEM and chay >= 0 and gia <= 0: ClHoaDang.ve_song(ci, q, t, k, hg, x, y - round(q.z), m, chay); return
	Hinh.ve(ci, t, k, hg, x, y - round(q.z), m)

func _nguoi(ci: CanvasItem, x: float, y: float) -> void:
	CongPhapMoi.ve_sau(self, ci)   # vệt sát ý và hồn đang ở sau lưng
	var cg: String = v.S.canh_gioi[v.canh_gioi].ma
	if v.loi: NhanVat.ve(self, ci, "ve_sau", x, y)
	for b in bong_l:   # bóng mực khi lướt
		var k: float = (tg - b.t0) / CG.luot.bong_song
		var m := Color(CG.luot.bong_mau[mini(2, int(k * 3))])
		Hinh.ve(ci, NhanVat.tam(v, cg + "_luot"), 2, b.h, round(b.x), round(b.y * D), Color(m.r, m.g, m.b + 2, 0.55 * (1 - k)))
	var ten := "dung-tho"
	var k := int(tg * 7) % 6
	if guc_t >= 0: ten = "guc-nga"; k = mini(9, int(guc_t * 10))
	elif dp_t >= 0: ten = "dot-pha"; k = mini(15, int(dp_t * 14))
	elif v.dt_ten == "luot": ten = "luot"; k = clampi(int((0.4 - v.dt_t) * 15), 0, 5)
	elif vung_t >= 0 and not v.chay: ten = "vung-kiem"; k = mini(7, int(vung_t * 14))   # đang chạy thì chân phải chạy tiếp: dáng vung kiếm đứng yên mà người vẫn trôi thì nhìn như trượt băng
	elif v.dt_ten == "dau" and v.dt_t > 0.1 and not v.chay: ten = "trung-don"; k = clampi(int((0.33 - v.dt_t) * 12), 0, 3)
	elif v.chay:
		if v.canh_gioi >= 4: ten = "ngu-kiem"; k = int(tg * 9) % 8
		else:
			ten = "chay" if NhanVat.tam(v, cg + "_chay") else "di-bo"
			k = int(v.di_duoc / (7.0 if ten == "chay" else 6.8)) % (12 if ten == "chay" else 8)
	var kn_ := DangNghich.khung(v)   # Ngược Dòng: đang bị lôi về hay vừa đáp
	if kn_ >= 0 and guc_t < 0 and dp_t < 0 and SL.hinh.has(cg + "_nguoc") and Hinh.san_sang(cg + "_nguoc"): ten = "nguoc"; k = kn_
	if PhuVan.cuoi(v) and ten in ["chay", "di-bo", "ngu-kiem", "vung-kiem"]: ten = "dung-tho"; k = int(tg * 7) % 6   # đứng yên trên mây mà lướt đi
	if v.loi: var nd := NhanVat.dang(self, cg, ten, k); ten = nd[0]; k = nd[1]
	var t := NhanVat.tam(v, "%s_%s" % [cg, ten])
	if t == null: t = NhanVat.tam(v, cg + "_dung-tho"); k = k % t.cot
	ng_t = t; ng_k = k
	var aura := v.canh_gioi
	if dp_t >= 0 and dp_t * 14 < 11: aura = -1 if dp_t * 14 > 6 else v.canh_gioi - 1
	if guc_t > 0.3: aura = -1
	var hs := NhanVat.tam(v, v.S.canh_gioi[aura].ma + "_aura-sau") if aura >= 0 else null; var ht := NhanVat.tam(v, v.S.canh_gioi[aura].ma + "_aura-truoc") if aura >= 0 else null
	if hs == null or ht == null: aura = -1
	var ka := int(tg * 10) % hs.cot if hs else 0
	dang.ve_sau(ci, self, x, y); var y0_ := y; y = round(y - dang.nang - PhuVan.nang(v))
	var nh: Hinh.Tam = null   # vòng máu dưới chân đã bỏ, CongPhapMoi vẽ giọt máu bay ngược
	var hn := 0 if v.mau > v.cs.mau * 0.5 else (1 if v.mau > v.cs.mau * 0.25 else 2)
	if nh: Hinh.ve_nua(ci, nh, nh.khung(tg), hn, x, y, true)
	var m := Color.WHITE
	if v.bat_tu > 0 and v.t >= v.yen and v.ng.is_empty() and not VaoChau.dang(v) and v.dt_ten != "luot" and guc_t < 0 and dp_t < 0 and int(tg / float(CG.nguoi_choi_trung_don.nhap_nhay_khi_bat_tu) * 2) % 2 == 0: m = Color(1, 1, 3, 0.7)
	# thứ tự: aura sau lưng, nét sáng quanh người, người, aura trước
	if aura >= 0: Hinh.ve(ci, hs, ka, 0, x, y, Color(1, 1, 3, 0.8))
	var mua_con: float = float(v.mua_da_den) - v.t   # Mưa linh thạch: ánh vàng sau lưng, sắp hết thì chớp
	if mua_con > 1.5 or mua_con > 0 and int(tg * 8) % 2 == 0: var tv := Hinh.lay("mua-linh-thach_quanh-nguoi_8-khung"); Hinh.ve(ci, tv, tv.khung(tg), 0, x, y, Color(1, 1, 3, 0.85))
	v.dh.ve_nguoi(ci, t, k, v.huong, x, y)
	if CG.ro_rang.net_quanh_nguoi_choi.bat: Hinh.ve(ci, t, k, v.huong, x, y, Color(2 if sang_vien > 0 else 1, 2, 1, 1))
	if chop_nguoi > 0: m = Color(3, 1, 1, 1)
	elif len_t >= 0 and len_t < 0.09: m = Color(2, 1, 1, 1)
	elif m.a >= 1: m.a = 1.3   # không nhuốm ánh tím của trời
	if that_ng < 1.0 and m.a == 1.3: m = Color(0.80, 0.95, 1.10, that_ng)
	Hinh.ve(ci, t, k, v.huong, x, y, m)
	if aura >= 0: Hinh.ve(ci, ht, ka, 0, x, y, Color(1, 1, 3, 0.85))
	dang.ve_truoc(ci, x, y0_); PhuVan.ve_van(self, ci, true)
	if nh: Hinh.ve_nua(ci, nh, nh.khung(tg), hn, x, y, false)
	if v.loi: NhanVat.ve(self, ci, "ve_truoc", x, y)

# ---------- LỚP BAY ----------
func ve_tren(ci: Lop) -> void:
	if v == null or chi_ve == "nguoi": return
	if chi_ve == "bao": _canh_bao(ci); return
	phu_nguoi = 0
	if not v.coi.an_nguoi() and not VaoChau.an(v): dang.ve_tren(ci, self)
	for o in goi_ds: if not CotLoiVe.khuat(self, o): DoQuy.ve(ci, self, o)
	RoiBac.ve_than(ci, self); DoQuy.ve_bay(ci, self, bay_ds)
	if v.loi: NhanVat.ve(self, ci, "ve_tren", nmx(), nmy())
	for w in v.bao: if w.s.has("kiem") and not ThanBinh.la(w.dang) and (w.has("phan") or not v.coi.an_nguoi() and not VaoChau.dang(v)): PhiKiem.ve_tren(self, ci, w)
	for w in v.bao: if w.dang == "luu-anh-dong-hanh": for k in w.s.get("ban", {}): PhiKiem.ve_tren(self, ci, w.s.ban[k])
	if v.cs.luc_he > 0: CongPhapMoi.ve_dom_he(self, ci)   # đốm hệ bên vai, có viên châu thì thôi
	ThanBinh.ve_tren(self, ci)
	ChieuB.mo_lop()   # lớp trên
	for b in v.dan:
		if b.has("cb"): ChieuB.ve_dan(self, ci, b); continue
		if b.has("moi"): PhapBaoMoi.ve_dan(self, ci, b); continue
		var x := mx(b)
		var y := my(b)
		if not trong(x, y, 120): continue
		match b.kieu:
			"hon":
				var t := Hinh.lay("dan-hon-phuon_don-goc" if b.n != "luyen-hon" else "luyen-hon_hon-hoa_8-hang_6-khung")
				Hinh.ve(ci, t, int(b.tuoi * t.fps + b.x * 0.01) % 6, Van.huong_tu(b.vx, b.vy), x, y - 26, CM)
			"hon-luon": DonGoc.ve_hon(self, ci, b, x, y)
			"kiem-khi": CongPhapMoi.ve_kiem_khi(self, ci, b, x, y)
			"may":
				Hinh.ve(ci, Hinh.lay("thiem-loi-an_coc-kien-troi"), int(b.tuoi * 10) % 12, 0, x, y, Color(1, 1, 1, 2 + minf(1, minf(b.tuoi * 4, b.t * 4))))
				if b.r > 74: vanh(ci, x, y, b.r, Color("1f5fc4", 0.6))
			"cau-lua":
				if b.tuoi < b.cho: continue
				bau(ci, x, y, 11, Color("ba3c35", 0.24)); NetCo.ve_dom(self, ci, b, x, y)
			"dang": ClHoaDang.ve_bay(self, ci, b, x, y)
	if not kim.is_empty(): NhatQuy.ve_tren(self, ci)
	for o in hu:
		if o.lop == 2 and o.t >= 0: _ve_hu(ci, o)
	ChieuB.xa_lo(ci, true)   # đổ lô lớp trên
	CongPhapMoi.ve_tren(self, ci)
	if not v.dau_ds.is_empty(): KhoiChieu.ve_dau(self, ci)
	ngve.ve_tren(self, ci)
	for h in hat:
		ci.draw_rect(Rect2(roundf(h.x), roundf(h.y * D - h.z), h.c, h.c), h.mau[mini(h.nm - 1, int(h.t / h.lau * h.nm))])
	chuong.ve_truoc(ci, self, nmx(), nmy())
	# trên mọi hiệu ứng của mình: nét viền người chơi, rồi mép mọi vùng báo đòn của quái, rồi đạn quái
	CotLoiVe.tren(self, ci); VaoChauVe.tren(self, ci)
	if ng_t and guc_t < 0 and not v.coi.an_nguoi() and not VaoChau.an(v) and not VaoChauVe.moc_ra(v):
		if v.quanh(v.x, v.y, 95).size() >= 8: for d in [-1, 1]: Hinh.ve(ci, ng_t, ng_k, v.huong, nmx() + d, round(nmy() - dang.nang), Color(1, 2, 1, 1))   # quái vây kín thì nét quanh người dày thêm một pixel mỗi bên
		Hinh.ve(ci, ng_t, ng_k, v.huong, nmx(), round(nmy() - dang.nang), Color(2 if sang_vien > 0 else 1, 3, 1, 1))
		if v.coi.ngung_t < 0: CotLoiVe.chau(self, ci, nmx(), nmy())   # nét viền tóc, khăn không gạch ngang lên viên châu
	_canh_bao(ci)
	for b in v.dan_dich:   # đạn của quái luôn trên cùng
		var x := mx(b)
		var y := my(b)
		if not trong(x, y): continue
		var t := Hinh.lay({"gai": "dan-gai_hao-tre", "phu": "dan-hon-hoa_ta-tu", "sam": "dan-sam_quy", "doc": "dan-doc_tuong-lieu"}[b.kieu])
		var hb := Van.huong_tu(b.vx, b.vy) if t.hang > 1 else 0
		Hinh.ve(ci, t, t.khung(b.tuoi), hb, x, y, Color(0, 2, 1, 1)); Hinh.ve(ci, t, t.khung(b.tuoi), hb, x, y)   # viền tối quanh đòn quái, thong-so ro_rang
func _mep_bao(ci: CanvasItem, x: float, y: float, r: float, m: Color) -> void:   # nét sáng kẹp giữa hai nét tối
	vanh(ci, x, y, r + 2, Color(0.043, 0.039, 0.094, m.a)); vanh(ci, x, y, r - 1, Color(0.043, 0.039, 0.094, m.a)); vanh(ci, x, y, r, m, 2.0)
func _canh_bao(ci: CanvasItem) -> void:
	var am := 0.32 if v.coi.vc.get("pha", 2) != 2 else 1.0   # người đang ở trong châu, không bị thương: vòng báo mờ đi cho thấy cảnh trong châu
	for s in v.set_:
		var x: float = round(s.x)
		var y: float = round(s.y * D)
		if not trong(x, y, 140): continue
		var k: float = clampf(1 - s.t / s.cho, 0, 1)
		if s.kieu == "han": continue
		if s.kieu == "kiep": Hinh.ve(ci, Hinh.lay("moc-set-danh_6-khung"), mini(5, int(k * 6)), 0, x, y); continue
		var m: Array = MAU.doc if s.kieu == "doc" else MAU.dich
		_mep_bao(ci, x, y, s.r, Color(Color(m[-1]), am))
	for o in v.vung:
		if o.get("dich", false) and trong(o.x, o.y * D): _mep_bao(ci, round(o.x), round(o.y * D), o.r, Color("93a84e" if o.kieu == "doc" else "e48c80", am * minf(1, minf(o.tuoi * 4, o.t * 3))))
func ve_so(ci: Lop) -> void:
	if v == null or chi_ve != "": return
	var bao := []
	for q in v.set_: bao.append([q.x, q.y * D, q.get("r", 60.0), q.get("r", 60.0) * D])
	for o in v.vung: if o.get("dich", false): bao.append([o.x, o.y * D, o.r, o.r * D])
	if CongPhapMoi.tt(v).mo != null: bao.append([nmx(), nmy() - 120.0, 56.0, 30.0])   # con mắt đang mở thì số tránh ra
	so_dam.ve(ci, D, Vector2(nmx(), nmy()), bao, Rect2(goc_v, Vector2(rong, cao))); ThanBinh.ve_so(self, ci)

func _ve_xac(ci: CanvasItem, o: Dictionary, x: float, y: float) -> void:   # quái vừa chết: chớp trắng, ngã, tan
	if o.has("pl") and Giam.ve_xac(self, ci, o, x, y, ((4.0 if v.coi.dang_ngung() else 2.0) if sau_nguoi else 0.0)): return
	var t: Hinh.Tam = o.tam
	var ot: float = o.t - o.get("pl", 0.0); var chet: float = o.chet
	if ot >= 0 and o.has("pl") and o.da.has("nuot"): return   # bị nuốt mất: không ngã, không tan, không còn gì
	if ot >= 0 and o.has("pl") and o.da.has("vo"): o.t = o.lau; return   # tượng băng: vỡ thành mảnh, không còn xác ngã
	if o.has("pl") and o.da.kieu == "giay": ClHoaDang.ve_xac(self, ci, o, x, y); return
	if o.has("pl") and o.da.kieu == "bui": NhatQuy.ve_bui(self, ci, o, x, y - roundf(o.z)); return
	if o.has("pl") and o.da.kieu in ["doi", "hoa"]:
		var td := Hinh.lay(o.q.hinh + "_di"); var u: float = o.t / o.pl
		if o.da.kieu == "doi" and o.da.has("goc"): pass   # Ngược Dòng cắt cả đàn một lúc: nghich_ve.gd đã vẽ gộp
		elif o.da.kieu == "doi" and u < 1.5: ChieuLonVe.ve_doi(ci, td, o.k0 % td.cot, o.h, x, y - roundf(o.z), Color(1, 1, 1, (2.0 if sau_nguoi else 0.0) + clampf(2.4 - u * 1.8, 0, 1)), o.da.get("nghieng", [-0.5, 0.35, -0.25, 0.6, -0.75][o.so % 5]), 21 * (1 - pow(1 - minf(1.0, u * 1.5), 2)))
		elif o.da.kieu == "hoa" and not o.tan0:
			if ot < 0: Hinh.ve(ci, td, o.k0 % td.cot, o.h, x, y - roundf(o.z), Color(1, 1, 1, 3 if sau_nguoi else 1))
			else:
				o.tan0 = true; if NetBut.co("kho-moc-phung-xuan_bung-hoa"): NetBut.dat(self, "kho-moc-phung-xuan_bung-hoa", o.x, o.y, o.so % 2 == 0, 0.0, o.z0 + 26)
				ban_hat(5, o.x, o.y, o.z0 + 14, [10, 90], [0.7, 1.5], ["fff0f2", "f4b8c4", "e48c9c"], 60, INF, PI, 40)
		return
	if ot < 0:   # còn đang bị hất, kéo hay ép: giữ dáng đi, chưa ngã
		var bay: bool = o.z > 5; var td := Hinh.lay(o.q.hinh + ("_chet" if bay else "_di")); var rg: float = round(sin(o.t * 160)) if o.t < PhanUng.KHUNG else 0.0
		if o.get("co", 1.0) < 1: ClHonDon.ve_co(ci, td, PhanUng.dang_bay(td), posmod(o.h + int(o.t * 13), 8), x, y - o.z, Color(1, 1, 1, 3 if sau_nguoi else 1), o.co, 0.0); return
		if o.q.bco != 1.0 or o.q.bng != 0.0 or o.q.bnh != Color.WHITE: ChieuB.nghieng(ci, td, PhanUng.dang_bay(td) if bay else o.k0 % td.cot, posmod(o.h + int(o.t * 13), 8) if bay and o.da.has("quay") else o.h, x + rg, y - roundf(o.z), Color(minf(1.45, o.q.bnh.r), minf(1.45, o.q.bnh.g), minf(1.45, o.q.bnh.b), (5 if v.coi.dang_ngung() else 3) if sau_nguoi else 1), o.q.bco, o.q.bng); return
		Hinh.ve_bep(ci, td, PhanUng.dang_bay(td) if bay else o.k0 % td.cot, posmod(o.h + int(o.t * 13), 8) if bay and o.da.has("quay") else o.h, x + rg, y - roundf(o.z), Color(2 if o.has("trang") and o.t < PhanUng.KHUNG else 1, 1, 1, (5 if v.coi.dang_ngung() else 3) if sau_nguoi else 1), o.ep); return
	if o.has("pl") and not o.tan0:
		o.tan0 = true
		if o.da.kieu in ["hat", "nhac"] and hat.size() < 260: ban_hat(2, o.x, o.y, 2, [20, 70], [0.2, 0.4], ["aeb6d0", "646c94", "3d4060"], 90, INF, PI, 40)
	var giu: float = o.giu
	var ma := 1.0
	if ot > chet:
		ma = 1 - (ot - chet) / float(CG.quai_chet.tan_thanh_tro_trong)
		if not o.da_tro:
			o.da_tro = true
			var C: Dictionary = CG.quai_chet
			ban_hat(o.n, o.x, o.y, o.q.r * 0.6, C.manh_toc_do, C.manh_song, C.manh_mau, C.manh_trong_luc, o.g, PI * (1 - float(C.van_theo_huong_don)) + 0.5, 90)
	var f: int = mini(int(maxf(0, ot - giu) * maxf(t.fps, t.cot / maxf(0.05, chet - giu))), t.cot - 1)
	if sau_nguoi: ma += 4.0 if v.coi.dang_ngung() else 2.0
	Hinh.ve(ci, t, f, o.h, x, y - roundf(o.z), Color(2 if ot < giu else 1, 1, 1, ma))
func _ve_hu(ci: CanvasItem, o: Dictionary) -> void:
	var x: float = round(o.x)
	var y: float = round(o.y * D)
	if o.get("theo", false): x = nmx(); y = nmy()
	elif o.has("q") and o.k != "xac": x = mx(o.q); y = my(o.q)
	if o.lop != 1 and not trong(x, y, 260): return
	var k: float = o.t / o.lau
	var cm := 2.0 if o.lop == 2 or (o.lop == 1 and sau_nguoi) else 6.0
	if o.k == "xac" and cm == 6.0: cm = 0.0
	match o.k:
		"net-bay-bo", "net-gio": NetCo.ve(self, ci, o, x, y, cm)
		"net-but": var sg: float = o.get("sang", 1.0); ChieuB.net_but(ci, o, x, y, Color(sg, sg, sg, 1.0 + cm))
		"dg-phuon": DonGoc.ve_phuon(ci, o, x, y, cm)
		"bong-day", "bong-chem", "bong-luoi", "luoi-hon": BongPhan.ve(self, ci, o, x, y, cm)
		"cb": ChieuB.ve_hu(self, ci, o, x, y, k, cm)
		"hon-ve", "mam-goi", "lua-bun", "quy-nem": ChieuLonVe.ve_hu(ci, o, x, y, k, cm)
		"pt-tach", "pt-do", "pt-nhap", "cl-nut", "cl-nut-lon", "cl-troi-dat", "cl-quet", "cl-vo", "cl-sao", "cl-hanh": CotLoiVe.ve_hu(self, ci, o, x, y, k)
		"vc-loang", "vc-no": VaoChauVe.ve_hu(self, ci, o, x, y, k)
		"den-roi", "den-tu": ClHoaDang.ve_hu(self, ci, o, x, y, k, cm)
		"pt-tach", "pt-do", "pt-nhap", "cl-nut", "cl-nut-lon", "cl-troi-dat", "cl-quet", "cl-vo", "cl-sao", "cl-hanh": CotLoiVe.ve_hu(self, ci, o, x, y, k)
		"tam":
			var t: Hinh.Tam = o.tam
			var f: int = mini(o.k0 + int(o.t * t.fps), o.k1)
			if o.has("lau_") and t.lap: f = int(tg * t.fps) % t.cot
			var m := Color.WHITE
			if o.lau > 3 and o.lau - o.t < 0.4: m.a = (o.lau - o.t) / 0.4
			y -= o.get("cao", 0.0)
			if o.lop == 2 and t.rong > 90 and absf(x - nmx()) < t.rong * 0.42 and absf(y - nmy() + 34) < t.cao * 0.42:   # phủ lên người chơi thì mờ bớt, càng nhiều tấm chồng lên thì càng mờ
				m = Color(1, 1, 3, [0.7, 0.45, 0.3, 0.2][mini(3, phu_nguoi)]); phu_nguoi += 1
			if o.has("nhuom"): var nh: Color = o.nhuom; m.r *= nh.r; m.g *= nh.g; m.b = 2.0 + (m.b - 2.0) * nh.b if m.b > 1.5 else m.b * nh.b   # kéo tấm nhiều màu về một màu chính
			m.a += cm
			Hinh.ve(ci, t, f, o.h, x, round(y), m)
		"lan-noi":   # nét nối con này với con kia: cong, đầu đậm đuôi nhạt, tan nhanh
			var a := Vector2(x, y - 18); var b := Vector2(round(o.x1), round(o.y1 * D) - 18); var c := (a + b) / 2 + (b - a).orthogonal() * 0.18; var p := PackedVector2Array(); p.resize(9)
			for i in 9: var u := i / 8.0; p[i] = a.lerp(c, u).lerp(c.lerp(b, u), u)
			ci.draw_polyline(p, Color(o.mau[0], cm + 1 - k), 3.0); ci.draw_polyline(p.slice(int(k * 6)), Color(o.mau[2], cm + 1 - k), 1.0)
		"bong-lao":   # bóng lao từ chỗ này tới chỗ kia
			var u := clampf(o.t / o.bay, 0, 1); u = 1 - (1 - u) * (1 - u); var m := clampf((o.lau - o.t) / 0.1, 0, 1)
			Hinh.ve(ci, Hinh.lay("dap-anh-hai_bong-lao"), int(o.t * 16) % 4, o.h, round(lerpf(o.x, o.x1, u)), round(lerpf(o.y, o.y1, u) * D), Color(1, 1, 1, cm + m))
		"kiem-bay":
			var u := k * k if o.has("nhanh") else 1 - (1 - k) * (1 - k); var h := h16(o.x1 - o.x, (o.y1 - o.y) * D)
			for i in 3:
				var uu := maxf(0, u - i * 0.09); Hinh.ve(ci, Hinh.lay("tan-suong-kiem_don-goc"), int(tg * 14) % 4, h, round(lerpf(o.x, o.x1, uu)), round(lerpf(o.y, o.y1, uu) * D) - 24, Color(1, 1, 1, cm + 1.0 - i * 0.3))
		"nhip-bay":
			var t: Hinh.Tam = o.tam
			var p: float = minf(1.0, o.t / o.di) * o.dai
			Hinh.ve(ci, t, int(o.t * t.fps) % t.cot, o.h, round(o.x + o.vx * p), round((o.y + o.vy * p) * D - 22), Color(1, 1, 1, 2 + minf(1, minf(o.t * 10, (o.lau - o.t) * 8))))
		"vong":
			var r: float = lerpf(o.r0, o.r1, 1 - (1 - k) * (1 - k))
			var c := 1.0 if k < 0.5 else (1 - k) * 2
			for i in o.mau.size(): vanh(ci, x, y, r - i * 3, Color(o.mau[i], c), 3.0 if i == 0 else -1.0)
		"do-quy-bat": DoQuy.ve_bat(ci, self, o, x, y)
		"do-quy-nhat": DoQuy.ve_nhat(ci, self, o, x, y)
		"chuong-vo": ChuongHo.ve_vo(ci, o, x, y)
		"cot-sang":
			if o.has("no") and not o.has("da"):
				o["da"] = true; rung("boss_dam_dat", 1.35); ban_hat(70, v.x, v.y, 10, [80, 330], [0.5, 1.1], ["e8fffc", "8cf8ea", "34d4d0", "1c4a6c"], 160, INF, PI, 240)
			var w: float = round(30.0 * sin(minf(1, k * 1.3 + 0.15) * PI * 0.9))
			var g := goc_v.y - 20
			if w < 1: return
			ci.draw_rect(Rect2(x - w - 7, g, w * 2 + 14, y - g), Color(o.mau[0], 0.3)); ci.draw_rect(Rect2(x - w, g, w * 2, y - g), Color(o.mau[1], 0.5)); ci.draw_rect(Rect2(x - round(w * 0.45), g, round(w * 0.9), y - g), Color(o.mau[2], 0.9))
			vanh(ci, x, y, w + 14, Color(o.mau[2]), 2.0)
		"tia-toa":
			var d := Vector2(cos(o.goc), sin(o.goc) * D)
			var r1: float = lerpf(30, o.r1, 1 - (1 - k) * (1 - k))
			var r0: float = lerpf(30, o.r1, k * k)
			var p := Vector2(x, y - 14)
			for i in 3: ci.draw_line((p + d * r0).round(), (p + d * r1).round(), Color(o.mau[i], 1.0 if k < 0.6 else (1 - k) * 2.5), [7.0, 4.0, 2.0][i])
		"set":
			var c: Array = o.mau
			var m := 1.0 if k < 0.5 else (1 - k) * 2
			m += cm; ci.draw_polyline(o.ds, Color(c[0], m), 5 if o.has("to") else 3); ci.draw_polyline(o.ds, Color(c[1], m), 3 if o.has("to") else 2); ci.draw_polyline(o.ds, Color(c[-1], m), 1)
		"tia-noi":
			var t: Hinh.Tam = o.tam
			for d in o.ds: Hinh.ve(ci, t, (int(o.t * 16) + d[3]) % 4, d[2], d[0], d[1], Color(1, 1, 1, cm + (1.0 if k < 0.7 else (1 - k) * 3)))
		"an-coc":
			var h := minf(1.0, k * 4); Hinh.ve(ci, Hinh.lay("thiem-loi-an_vat-pham"), int(o.t * 26) % 8, 0, x, y - roundf(o.q.r + 34 + 26 * (1 - h) - 12 * maxf(0.0, k - 0.5)), Color(1, 1, 1, 1.0 + cm if k < 0.75 else cm + (1 - k) * 4))
		"troi":
			if o.q.chet: o.t = o.lau; return
			Hinh.ve(ci, Hinh.lay("cam-che_troi-truoc_1-hang_8-khung"), int(o.t * 10) % 8, 0, x, y, Color(1, 1, 1, 1 + cm))
		"cot-bac":   # dựng nhanh, tắt dần
			var tc: Hinh.Tam = o.tam; Hinh.ve(ci, tc, tc.khung(o.t), 0, x, y, Color(1, 1, 3, 0.78 * minf(1.0, minf(o.t * 8, (o.lau - o.t) * 2.5))))
		"xac": _ve_xac(ci, o, x, y)
		_: if not QuaiMoi.ve_hu(self, ci, o, x, y, k, cm) and not MvVe.ve_hu(self, ci, o, x, y, k, cm): PhapBaoMoi.ve_hu(self, ci, o, x, y, k, cm)
