class_name AnhSang
extends Node2D
## Tối nền và đèn cho cảnh lớn. Một lượt vẽ phủ màn, không dùng đèn 2D của Godot nên nhẹ trên web.
## Đặt nút này trong thế giới: trên quái và hiệu ứng của mình, dưới đạn quái và số, để đòn quái không bao giờ bị tối che.

const TOI_DA := 8
var toi := 0.0
## Số đèn tối đa đang được dùng. 0 thì chỉ phủ tối đều, không có đèn.
var gioi_han := 8
var muc := 1.0
var _den: Array = []
var _giu: Dictionary = {}
var _vl: ShaderMaterial
var _khung := Rect2()

func _init() -> void:
	_vl = ShaderMaterial.new()
	_vl.shader = load("res://cam_giac/anh_sang.gdshader")
	material = _vl

## Đèn lóe rồi tắt dần. cho là vị trí trong thế giới (đã nhân độ dẹt).
func loe(cho: Vector2, mau: Color, ban_kinh: float, sang: float, song: float) -> void:
	if _den.size() >= 24:
		_den.pop_front()
	_den.append([cho, mau, ban_kinh, sang, song, 0.0])

## Đèn đi theo một vật, gọi lại mỗi khung. sang = 0 thì tắt.
func giu(ten: StringName, cho: Vector2, mau: Color, ban_kinh: float, sang: float) -> void:
	if sang <= 0.0:
		_giu.erase(ten)
	else:
		_giu[ten] = [cho, mau, ban_kinh, sang]

## khung: vùng thế giới đang thấy trên màn.
func tinh(dt: float, khung: Rect2) -> void:
	_khung = khung
	var i := 0
	while i < _den.size():
		_den[i][5] += dt
		if _den[i][5] >= _den[i][4]:
			_den.remove_at(i)
		else:
			i += 1
	visible = toi > 0.01 or not _den.is_empty()
	if not visible:
		return
	var ds: Array = []
	for d: Array in _den:
		var u: float = d[5] / d[4]
		ds.append([d[3] * (1.0 - u) * (1.0 - u) * muc, d[0], d[2] * (0.75 + 0.25 * minf(u * 5.0, 1.0)), d[1]])
	ds.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	if toi > 0.01:
		# Đèn đi theo người chơi luôn có chỗ; đèn lóe lấy phần còn lại, cái sáng nhất trước.
		var giu: Array = _giu.values().map(func(d: Array) -> Array: return [d[3], d[0], d[2], d[1]])
		if ds.size() + giu.size() > mini(gioi_han, TOI_DA):
			ds.resize(mini(ds.size(), maxi(1, mini(gioi_han, TOI_DA) - giu.size())))
		ds.append_array(giu)
	var so := mini(ds.size(), mini(gioi_han, TOI_DA))
	var v := PackedVector4Array()
	var m := PackedColorArray()
	v.resize(TOI_DA)
	m.resize(TOI_DA)
	for k in so:
		var d: Array = ds[k]
		var o: Vector2 = d[1] - khung.position
		v[k] = Vector4(o.x, o.y, d[2], d[0])
		m[k] = d[3]
	_vl.set_shader_parameter("toi", toi)
	_vl.set_shader_parameter("so_den", so)
	_vl.set_shader_parameter("den", v)
	_vl.set_shader_parameter("mau_den", m)
	queue_redraw()

func _draw() -> void:
	# UV của hình này là toạ độ pixel trên màn, để shader khỏi phụ thuộc cỡ cửa sổ.
	var a := _khung.position.round()
	var c := _khung.size
	draw_primitive(PackedVector2Array([a, a + Vector2(c.x, 0), a + c, a + Vector2(0, c.y)]), PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE]), PackedVector2Array([Vector2.ZERO, Vector2(c.x, 0), c, Vector2(0, c.y)]))
