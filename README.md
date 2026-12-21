# Khung dự án tuần 2

Cơ sở nhiều sân tại Hà Nội. Loại sân là dữ liệu cấu hình, gồm cầu lông, bóng đá, pickleball và tennis. Mỗi sân có giờ hoạt động và bảng giá riêng. Chưa giả định số sân, tên cơ sở, giờ mở cửa hay giá thuê thực tế.

## Thành phần bàn giao

- frontend/main.jsx khởi tạo ReactJS. Màn hình khởi động chỉ xác nhận giao diện nạp được.
- backend/app.cjs khởi tạo Express và cung cấp GET /api/v1/health. Các API nghiệp vụ đang ở bước thiết kế.
- backend/db.cjs cấu hình kết nối bằng mysql2. Thông tin truy cập đọc từ biến môi trường.
- database/01_schema.sql tạo 12 bảng trên MySQL 8.0.16 trở lên, dùng InnoDB. Tệp không chèn dữ liệu kinh doanh.
- docs/openapi.json mô tả hợp đồng API. Mẫu giao diện nằm trong tài liệu thiết kế tuần 2.
- tests/health.test.cjs rà soát trạng thái máy chủ và phản hồi cho đường dẫn chưa triển khai.

## Chạy từ thư mục chứa package.json

Dùng Node.js 22 trở lên. Trong PowerShell, chạy lần lượt

```powershell
npm.cmd ci
npm.cmd test
npm.cmd start
```

Mở http://127.0.0.1:3000/api/v1/health để kiểm tra trạng thái. Kết quả dự kiến là {"status":"ok","mode":"starter"}. Dừng bằng Ctrl+C. Dùng git log --oneline để xem lịch sử cục bộ.

## Khởi tạo cơ sở dữ liệu

Tạo một cơ sở dữ liệu trống cho dự án với mã hóa utf8mb4. Chọn cơ sở dữ liệu này trong MySQL Workbench rồi chạy database/01_schema.sql một lần. Tạo bản sao .env.example với tên .env và điền đúng thông tin kết nối. Không đưa .env vào Git.

```powershell
node --env-file=.env backend/db.cjs
```

Nếu danh mục sân chưa có dữ liệu, kết quả là bảng trống. Lược đồ và hợp đồng API là tài liệu thiết kế. Chưa triển khai nghiệp vụ, xác thực và đo tải đồng thời. Tuần 3 bắt đầu từ tài khoản, phân quyền, cấu hình sân và tra cứu lịch.
