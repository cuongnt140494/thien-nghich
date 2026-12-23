extends Node
# THỬ LƯU VÁN DỞ, RƯƠNG, KỶ LỤC, SỔ TAY: res://thu/tiep.tscn (không cần màn hình)
func moi() -> Node: var c = load("res://ma/chinh.tscn").instantiate(); add_child(c); return c
func _ready() -> void:
	for f in ["user://van-do.dat", "user://thien-nghich.cfg"]: if FileAccess.file_exists(f): DirAccess.remove_absolute(f)
	var c = moi(); c.vao_van(1, 7)
	var v = c.v
	c.da_choi = true
	while v.t < 3: await get_tree().process_frame
	v.t = 200.0; v.hen_q = 2; v.canh_gioi = 2; v.them_bao("dan-hon-phuon"); v.bao[0].dang = "kiem-ha"; v.bao[0].cap = 7; v.phap.append({"ma": "kiem-y", "cap": 3, "tong": 3.1}); v.da = 77; v.giet = 555; v.cap = 18; v.can_khi = v.tinh_can(18); v.tinh_chi_so(); v.mau = 61
	# rương thường
	var n: int = v.bao[1].cap + v.bao[0].cap + v.phap[0].cap
	v.cho_ruong.append({"toi": 1, "bau": false, "x": v.x + 40, "y": v.y})
	await get_tree().create_timer(0.3).timeout
	printerr("ruong thuong: trang thai=", v.trang_thai, " tong cap truoc=", n, " sau=", v.bao[1].cap + v.bao[0].cap + v.phap[0].cap, " bay=", not c.gd.bay.is_empty(), " tin=", c.gd.tin.map(func(o): return o.s))
	# rương tà
	v.cho_ruong.append({"toi": 1, "bau": true}); v.hoan_the = 0.7
	await get_tree().create_timer(0.3).timeout; printerr("ruong ta, 0,3 giay: ", v.trang_thai)
	await get_tree().create_timer(1.2).timeout; printerr("ruong ta, 1,5 giay: ", v.trang_thai, " dang quay=", c.gd.dang_quay())
	c.gd.the_t = 0.6; c.bam("the-0"); printerr("bam luc dang quay -> ", v.trang_thai, " the_t=", c.gd.the_t); c.bam("the-0"); printerr("bam lan hai -> ", v.trang_thai)
	c.ghi("dang", "kiem-ha"); c.ghi("quai", "quy")
	var goc = [v.x, v.y, v.cap, v.canh_gioi, v.bao.size(), v.bao[0].dang, v.phap[0].cap, v.da, v.giet, v.hen_q, snappedf(v.mau, 1)]
	c.luu_van(); c.queue_free(); await get_tree().process_frame
	c = moi(); printerr("mo lai: van do=", c.co_van_do, " so tay=", c.so_tay)
	c.gd.man = "menu"; c.bam("van-do"); v = c.v
	var sau = [v.x, v.y, v.cap, v.canh_gioi, v.bao.size(), v.bao[0].dang, v.phap[0].cap, v.da, v.giet, v.hen_q, snappedf(v.mau, 1)]
	printerr("truoc ", goc); printerr("sau   ", sau, " giong nhau=", goc == sau, " t=", v.t)
	await get_tree().create_timer(1.0).timeout; printerr("choi tiep 1 giay: t=", v.t, " quai=", v.quai.size(), " trang thai=", v.trang_thai)
	v.bat_tu = 0; v.mau = 0.1; v.trung_don(99, "tranh")
	await get_tree().create_timer(2.5).timeout
	printerr("thua: ky luc=", c.ky_luc, " moi=", c.ky_luc_moi, " con van do=", FileAccess.file_exists("user://van-do.dat"))
	for f in ["user://van-do.dat", "user://thien-nghich.cfg"]: if FileAccess.file_exists(f): DirAccess.remove_absolute(f)
	get_tree().quit()
