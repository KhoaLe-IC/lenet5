# LeNet-5 trên FPGA

Mạng nhận từng pixel 8 bit của ảnh 28 × 28. Hai tầng tích chập và pooling tạo ra 400 giá trị cho ba tầng fully connected (120, 84 và 10 neuron). Khi `done` lên mức 1, `prediction` là chỉ số của neuron có đầu ra lớn nhất.

## Mô phỏng với Icarus Verilog

```bash
./scripts/simulate.sh
```

[Testbench](tb/Tb_Lenet5_Top.v) đưa 784 pixel vào ở cạnh xuống để dữ liệu ổn định trước cạnh lên. Bộ đếm tính cả cạnh nhận pixel đầu tiên và cạnh cập nhật `done`. Với [ảnh mẫu](data/input_image_7.hex), Icarus Verilog 13.0 trả về chữ số **7 sau 61.165 chu kỳ**.

Script ghi log vào `build/simulation.log` và trả mã lỗi nếu thiếu dữ liệu, sai nhãn hoặc quá 200.000 chu kỳ. Phép thử này kiểm tra một ảnh duy nhất.

## Tạo project Vivado

```bash
vivado -mode batch -source scripts/create_project.tcl
```

Mở `build/vivado/lenet5.xpr`. Script chọn FPGA `xc7a200tsbv484-3`, top `Lenet5_Top` và simulation top `Tb_Lenet5_Top`. Các file Verilog dùng unpacked array được đọc ở chế độ SystemVerilog.

- [rtl/files.f](rtl/files.f) liệt kê 21 module theo thứ tự biên dịch.
- [data](data) chứa ảnh mẫu và năm bộ trọng số. Các lớp hiện tại không dùng bias.
- [timing.xdc](constraints/timing.xdc) đặt mục tiêu clock 100 MHz. Cần gán chân I/O theo board trước khi tạo bitstream.
- [SOURCE_MANIFEST.json](SOURCE_MANIFEST.json) ghi đường dẫn nguồn và SHA-256 của từng file.
