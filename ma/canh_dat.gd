class_name CanhDat
extends Node2D
# CẢNH PHỦ MẶT ĐẤT quanh một chiêu (đêm hồn của Bóng phản chủ, trời chiều của Kim nhật quỹ): đất đổi màu quanh chỗ đánh, quái trong vùng trầm theo để hình chính nổi lên.
# v.ev("canh", {"loai": 1 đêm hồn | 2 trời chiều, "x", "y", "r", "vao", "giu", "ra", "dam", "theo"}): giây hiện dần, giữ, tan. Không dùng tấm hình nào.
var tg: TheGioi
var ds: Array = []
var _cu := false
func _init(tg_: TheGioi) -> void:
	tg = tg_; var m := ShaderMaterial.new(); m.shader = load("res://do-bong/canh-dat.gdshader"); material = m
	tg.add_child(self); tg.move_child(self, tg.lop_dat.get_index())
func them(e: Dictionary) -> void:
	if ds.size() >= 3: ds.pop_front()
	ds.append({"loai": e.loai, "x": e.x, "y": e.y, "r": e.r, "vao": e.vao, "giu": e.giu, "ra": e.ra, "dam": e.get("dam", 1.0), "theo": e.get("theo", false), "t": 0.0, "k": 0.0, "so": randf() * 50.0})
func tinh(dt: float) -> void:
	for o: Dictionary in ds:
		o.t += dt; o.k = o.dam * smoothstep(0.0, 1.0, o.t / o.vao) * (1.0 - smoothstep(0.0, 1.0, (o.t - o.vao - o.giu) / o.ra))
		if o.theo: o.x = tg.v.x; o.y = tg.v.y
	ds = ds.filter(func(o: Dictionary) -> bool: return o.t < o.vao + o.giu + o.ra)
	if not ds.is_empty() or _cu: _cu = not ds.is_empty(); queue_redraw()
func _draw() -> void:
	for o: Dictionary in ds:
		var p := Vector2(tg.nmx(), tg.nmy()) if o.theo else Vector2(roundf(o.x), roundf(o.y * tg.D)); var a := Vector2(o.r * 1.25, o.r * 1.25 * tg.D).round(); var m := Color(o.k, o.r, o.loai, o.so)
		draw_primitive(PackedVector2Array([p - a, p + Vector2(a.x, -a.y), p + a, p + Vector2(-a.x, a.y)]), PackedColorArray([m, m, m, m]), PackedVector2Array([-a, Vector2(a.x, -a.y), a, Vector2(-a.x, a.y)]))
func nhuom(x: float, y: float) -> Color:   # quái đứng trong vùng ngả theo màu cảnh
	var m := Color.WHITE
	for o: Dictionary in ds:
		var d2: float = (x - o.x) ** 2 + (y - o.y) ** 2
		if d2 >= o.r * o.r: continue
		var k: float = o.k * (1.0 - smoothstep(0.55, 1.0, sqrt(d2) / o.r))
		if k > 0.02: m *= Color.WHITE.lerp(Color(0.44, 0.42, 0.62) if o.loai == 1 else Color(0.98, 0.84, 0.68), k)
	return m
