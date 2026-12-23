class_name BaNhip
extends RefCounted
## Khung ba nhịp cho mọi cú lớn: tụ, nổ, dư. Không dùng tấm hình nào, nên đặt được ngay lên hình đòn cũ và hình mới to hơn.
## tung(): gọi lúc đòn bắt đầu, cho biết bao lâu nữa thì rơi. Mỗi cú tối đa hai ô vẽ, sống chưa tới một giây.
const TOI_DA := 6
const HE_SO := ["kiem", "hon", "xuan", "loi", "muc", "cam", "nghich", "lua", "go", "troi", "bang", "trang"]
## đậm, giữa, sáng. Nhóm mực lấy lõi trắng bạc, viền tím sáng, để không cú nào tối hơn nền.
const BA_MAU := {"kiem": ["1f6f96", "4fd0e0", "d4fcff"], "hon": ["4a3f9c", "9c8cf0", "ece6ff"], "xuan": ["2c7a3a", "8ad04c", "ecffb0"], "loi": ["1f5fc4", "6cc4ff", "eefaff"],
	"muc": ["4a3a9a", "a493f4", "f4f2ff"], "cam": ["a85c1c", "f8b840", "fff2b8"], "nghich": ["7c1c34", "ec4c3c", "ffd0a0"], "lua": ["b02c2c", "ff7a34", "ffeca0"], "go": ["7a5a24", "b8cc50", "f6ffc0"],
	"troi": ["4c3a9c", "a058ec", "f8ecff"], "bang": ["2c6cb0", "84d8f8", "f2fdff"], "trang": ["5a6ab0", "b8ccf8", "fcfcff"]}
var tg: TheGioi
var cu: Array[Dictionary] = []
var lop_dat := Node2D.new()
var vl_dat := ShaderMaterial.new()
var giam := false
var cu_sang := {}                 # cú vừa nổ, để hắt sáng lên mép quái
var _ve_cu := false

func _init(tg_: TheGioi) -> void:
	tg = tg_
	var m := PackedColorArray()
	for h: String in HE_SO: for x: String in BA_MAU[h]: m.append(Color(x))
	var v3 := PackedVector3Array()
	for c in m: v3.append(Vector3(c.r, c.g, c.b))
	for x: Array in [[lop_dat, vl_dat, true]]:
		var vl: ShaderMaterial = x[1]
		vl.shader = load("res://do-bong/ba-nhip.gdshader")
		vl.set_shader_parameter("mau", v3)
		(x[0] as Node2D).material = vl; (x[0] as Node2D).draw.connect(_ve.bind(x[0], x[2]))
	tg.add_child(lop_dat); tg.move_child(lop_dat, tg.lop_dat.get_index() + 1)

## chín dạng cuối mới của đợt 0.5: khai ở TheGioi.HE_MON thì lấy ở đó, chưa khai thì lấy ở đây
const HE_MOI := {"truy-nguyet-cung": "trang", "huyen-bang-phien": "bang", "thon-van-ho": "hon", "van-tien-thanh-vu": "trang", "loi-long-tien": "loi", "nguyet-luan-truy-phong": "trang",
	"phong-tuyet-long-quyen": "bang", "thien-ly-bang-phong": "bang", "bang-phuong-giang-the": "bang", "thao-thiet-thon-thien": "hon", "hon-don-khai-thien": "muc", "cam-lo-hai-trieu": "xuan"}
static func he(ma: String) -> int: return maxi(0, HE_SO.find(TheGioi.HE_MON.get(ma, HE_MOI.get(ma, ThanBinh.HE.get(ma, "kiem")))))
static func ba_mau(ma: String) -> Array: return BA_MAU[HE_SO[he(ma)]]
func xoa() -> void: cu.clear(); cu_sang = {}

## x, y trong thế giới (chưa nhân độ dẹt). r bán kính đòn. tre: bao lâu nữa thì nổ. dai: kéo dài gấp mấy (1 là 0,85 giây), số âm thì chỉ lặng và tối đi, không nứt đất.
func tung(he_: int, x: float, y: float, r: float, tre := 0.0, dai := 1.0, theo := false, tu := true, vang := true) -> void:
	while cu.size() >= TOI_DA: cu.pop_front()
	cu.append({"he": he_, "x": x, "y": y, "r": r, "t": -tre, "L": dai, "theo": theo, "no": false, "tu": tu, "vang": vang})

func tinh(dt: float) -> void:
	for c: Dictionary in cu:
		c.t += dt
		if c.theo: c.x = tg.v.x; c.y = tg.v.y
		if c.t >= 0 and not c.no: c.no = true; cu_sang = c
	cu = cu.filter(func(c: Dictionary) -> bool: return c.t < 0.85 * absf(c.L))
	if cu.is_empty() and not _ve_cu: return
	_ve_cu = not cu.is_empty()
	for vl: ShaderMaterial in [vl_dat]:
		vl.set_shader_parameter("nhe", giam)
		vl.set_shader_parameter("dam", tg.vat_lieu.get_shader_parameter("dam"))
	lop_dat.queue_redraw()

func _ve(l: Node2D, _dat: bool) -> void:
	for c: Dictionary in cu:
		if c.t < 0 and (not c.tu or c.t < -0.22): continue
		var o := Vector2(tg.nmx(), tg.nmy()) if c.theo else Vector2(roundf(c.x), roundf(c.y * tg.D))
		var m := Color(c.t + 1.0, c.r, c.he + 1.0, c.L); var a := Vector2(c.r * 1.1, c.r * 0.583).round() + Vector2(4, 4)
		l.draw_primitive(PackedVector2Array([o - a, o + Vector2(a.x, -a.y), o + a, o + Vector2(-a.x, a.y)]), PackedColorArray([m, m, m, m]), PackedVector2Array([-a, Vector2(a.x, -a.y), a, Vector2(-a.x, a.y)]))
