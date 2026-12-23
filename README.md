# Thiên Nghịch

Game sinh tồn giữa bầy đông, chủ đề tu tiên, hình pixel, chơi trên máy tính và điện thoại. Làm bằng Godot 4.8.

![Một trận trong Thiên Nghịch](anh/tran.gif)

**Chơi thử ngay trên trình duyệt:** https://claude.ai/artifact/9YdZQrYKajMBLJWwiZrAf6

> **Được dùng tự do, trừ kinh doanh.** Bạn được xem, chạy, sửa, làm tiếp và chia sẻ lại. Bạn không được bán, hay dùng mã, hình, tiếng, chữ của game vào việc kiếm tiền. Đây là mã nguồn công khai có điều kiện, xem mục [Giấy phép](#giấy-phép).

## Game này là gì

Bạn là Thủ Kiếp Nhân, kẻ gác bãi hoang nơi sét trời rơi xuống, hoặc Đan Nương, người giữ lò thuốc ở đó. Bạn chỉ lo chạy và chọn, pháp bảo tự đánh. Hạ yêu tà thì nhặt linh khí, lên cấp thì chọn một thẻ, ghép đúng cặp thì pháp bảo hóa dạng cuối. Mỗi ván khoảng mười phút, cuối ván là trận với Kiếp Linh.

- **Hai nhân vật**, mỗi người một chiêu riêng. Thủ Kiếp Nhân hạ yêu tà cho viên châu nạp đầy rồi bước vào trong, lúc đó không ai chạm được vào người. Đan Nương nhặt linh dược cho lò đủ lửa rồi úp lò xuống, hút cả bầy vào và nổ tung.
- **Chín pháp bảo**, mỗi món hóa được ba dạng cuối, tổng cộng 27 dạng, dạng nào cũng có cách đánh riêng.
- **Tám công pháp** để ghép với pháp bảo.
- **Bốn thần binh**, ghép từ hai pháp bảo đã hóa dạng cuối.
- **Năm hạng tu luyện**: Luyện Khí, Trúc Cơ, Kết Đan, Nguyên Anh, Hóa Thần. Muốn lên hạng thì tự gọi sét xuống và sống qua nó.

| | |
|---|---|
| ![Màn chính](anh/man-chinh.png) | ![Chọn thẻ lúc lên cấp](anh/chon-the.png) |
| ![Giữa bầy đông](anh/tran-dong.png) | ![Cách chơi](anh/cach-choi.png) |
| ![Chọn nhân vật](anh/chon-nhan-vat.png) | ![Đan Nương khai lò](anh/khai-lo.png) |

## Game được làm thế nào

Mã, hình, tiếng và chữ của game được làm cùng AI, theo ý tưởng của tác giả và góp ý qua từng bản chơi thử. Hình và tiếng đều tự dựng, không lấy từ kho có sẵn. Thứ duy nhất mượn ngoài là hai phông chữ.

## Mở và chạy

1. Tải [Godot 4.8](https://godotengine.org/download), bản thường, không cần bản .NET.
2. Tải kho này về: nút **Code**, rồi **Download ZIP**, hoặc dùng `git clone`.
3. Mở Godot, bấm **Import**, chọn tệp `project.godot`. Lần đầu Godot nạp hình và tiếng nên phải đợi một lúc.
4. Bấm **F5** để chơi.

Chạy bằng dòng lệnh:

```
godot --headless --path . --import
godot --path .
```

Xuất bản web (cài Export Templates 4.8 trong Godot trước):

```
mkdir -p out
godot --headless --path . --export-release Web out/index.html
python3 -m http.server 8000 -d out
```

Rồi mở `http://localhost:8000`.

### Phím

| Việc | Bàn phím | Tay cầm | Điện thoại |
|---|---|---|---|
| Chạy | WASD, mũi tên, hoặc giữ chuột | cần trái | kéo ngón tay |
| Chiêu riêng: bước vào châu, hoặc khai lò | Space | A | nút tròn |
| Lên hạng, lúc nút sét sáng | E | X | nút sét |
| Chọn thẻ | 1, 2, 3 hoặc bấm chuột | A | chạm |
| Tạm dừng | Esc hoặc P | Start | nút tạm dừng |

## Thư mục

| Thư mục | Trong đó có gì |
|---|---|
| `ma/` | mã của game. Bắt đầu đọc từ `chinh.gd` (màn và điều khiển), `van.gd` (luật của một ván), `the_gioi.gd` (vẽ trận) |
| `cam_giac/` | khựng, rung, ánh sáng, các cảnh lớn |
| `do-bong/` | shader |
| `so/` | số liệu và chữ. Chỉnh sức mạnh ở `so-lieu.json`, sửa câu chữ ở `chu.json` và `chu-nhan-vat.json`, nhân vật ở `nhan-vat.json` |
| `hinh/`, `hinh-rieng/` | hình |
| `tieng/` | tiếng và nhạc |
| `phong/` | hai phông chữ, kèm giấy phép |
| `thu/` | cảnh thử và máy tự chơi |
| `trang-web/` | trang mở game khi xuất bản web |
| `cong-cu/` | mở hình trong trận ra PNG để sửa, rồi đóng lại |

**Sửa hình trong trận.** Hình ở `hinh/*.px` lưu mỗi pixel một byte cho nhẹ. Mở ra PNG, sửa, rồi đóng lại (cần Python 3, Pillow, numpy):

```
python3 cong-cu/hinh.py mo luyen-khi_chay
python3 cong-cu/hinh.py dong luyen-khi_chay
```

**Cho máy tự chơi hai ván để dò lỗi và cân độ khó:**

```
godot --headless --path . res://thu/may_choi.tscn -- so_van=2 kieu=kha cap=1 hat=611
```

## Giấy phép

| Phần | Giấy phép | Kinh doanh |
|---|---|---|
| Mã (`ma/`, `cam_giac/`, `do-bong/`, `thu/`, `cong-cu/`, `trang-web/`) và số liệu | [PolyForm Noncommercial 1.0.0](LICENSE) | không được |
| Hình, tiếng, nhạc, chữ và cốt truyện (`hinh/`, `hinh-rieng/`, `tieng/`, `anh/`, `so/chu.json`, `so/chu-nhan-vat.json`) | [CC BY-NC 4.0](LICENSE-HINH-TIENG-CHU.txt) | không được |
| Phông Grenze và Be Vietnam Pro (`phong/`) | SIL Open Font License 1.1, theo tác giả của phông | theo giấy phép của phông |

Chia sẻ lại thì giữ các tệp giấy phép và ghi nguồn. Chi tiết ở [GIAY-PHEP.md](GIAY-PHEP.md). Bảng này chỉ tóm tắt, bản tiếng Anh trong các tệp giấy phép mới có hiệu lực.
