# LeNet-5 HDL

## Cấu trúc

- `rtl/`: 21 module cần thiết và danh sách biên dịch `files.f`.
- `tb/`: testbench toàn mạng `Tb_Lenet5_Top`, kiểm tra ảnh mẫu có nhãn 7.
- `data/`: 5 file trọng số và 1 ảnh mẫu; cần giữ các file này để ROM và testbench nạp dữ liệu.
- `constraints/timing.xdc`: ràng buộc clock 100 MHz và tải đầu ra từ dự án gốc.
- `scripts/`: chạy mô phỏng Icarus Verilog và tạo lại dự án Vivado.
- `SOURCE_MANIFEST.json`: nguồn gốc, SHA-256, các chỉnh sửa và quan hệ phụ thuộc của từng file.

## Chạy mô phỏng

Cần cài `iverilog` và `vvp`. Từ thư mục gốc của repo:

```bash
./scripts/simulate.sh
```

Script biên dịch với `-g2012`, chạy trong `data/` để nạp đúng file `.hex`, và lưu kết quả tại `build/simulation.log`. Script chỉ báo thành công khi testbench hoàn tất và in `[SUCCESS] Match!`; timeout, dự đoán sai, lỗi hoặc cảnh báo nạp dữ liệu làm script trả mã lỗi.

## Tạo dự án Vivado

```bash
vivado -mode batch -source scripts/create_project.tcl
```

Mở `build/vivado/lenet5.xpr`. Top thiết kế là `Lenet5_Top`, top mô phỏng là `Tb_Lenet5_Top`; FPGA giữ nguyên `xc7a200tsbv484-3` theo dự án gốc. Script chỉ tạo dự án, không chạy synthesis/implementation. Các file `.v` được cấu hình đọc theo SystemVerilog vì nguồn có khai báo mảng. Nếu muốn chạy lại script, cần chuyển hoặc xóa thư mục dự án sinh ra trước đó.

Ràng buộc hiện có chưa gán chân I/O cho board cụ thể. Cần bổ sung cấu hình board/chân và ràng buộc I/O thích hợp trước khi tạo bitstream cho phần cứng thực tế.

## Phạm vi tách nguồn

Logic RTL và thuật toán được giữ nguyên. Chỉ thay đường dẫn mô phỏng cũ `../../../../../Golden Model/data_export/` bằng `./` trong hai module ROM và testbench; cách nạp dữ liệu dùng tên file vẫn giữ nguyên.

`Bias_ROM.v` không được khởi tạo trong cây module của `Lenet5_Top`, nên không được đưa vào. Thiết kế hiện tại không đọc các file bias `.hex`; bản tách này không bổ sung chức năng bias. Không kèm testbench từng lớp, tập 1.000 ảnh, dữ liệu golden, mã huấn luyện Python, bài thực hành khác, bản sao import, netlist sinh tự động, cache, log hoặc kết quả build Vivado.

Đây là bộ HDL tối thiểu kèm một mô phỏng toàn mạng. Kiểm tra một ảnh không xác nhận độ chính xác trên toàn bộ MNIST hay khả năng đạt timing trên FPGA.

## Kiểm tra bản tách

Đã biên dịch và chạy mô phỏng toàn mạng bằng Icarus Verilog: ảnh mẫu được dự đoán là 7, testbench báo `[SUCCESS] Match!`, độ trễ đo được 61.166 chu kỳ. Script tạo dự án đã chạy thành công với Vivado 2023.2. Chưa chạy lại synthesis, implementation hoặc mô phỏng sau synthesis.

## Đưa lên GitHub

Dùng chính thư mục này làm thư mục gốc repository; không upload toàn bộ thư mục `HDL` ban đầu. File `.gitignore` loại các kết quả build phát sinh. Chưa thêm giấy phép sử dụng; chủ sở hữu có thể chọn giấy phép phù hợp trước khi công khai.
